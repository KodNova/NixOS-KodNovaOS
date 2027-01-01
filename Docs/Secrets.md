# Secrets (sops-nix)

Secrets live encrypted in `secrets/`. Only the keys listed in `.sops.yaml` can
decrypt them, so the files are safe to commit. At boot each machine decrypts
what it needs into `/run/secrets` (RAM only). The Nix config only ever sees the
file path, never the secret, so nothing secret reaches `/nix/store`.

| File                 | Who can read it | Holds               |
| -------------------- | --------------- | ------------------- |
| `secrets/common.yaml` | you, sol, luna, zpm | `user-password` hash, `github-token`, `t3-key` (SSH key) |

## Keys

- **Your key** is for editing. It is kept only in Bitwarden (secure note
  `sops-age-key`), never on disk, so someone who gets into a machine can't
  use it to read other machines' secrets. Lose it and you can only edit as
  root on a machine (see below).
- **Host keys** belong to each machine: its `/etc/ssh/ssh_host_ed25519_key`,
  converted to an age key. A machine can only read files that list its key.

## Editing

Run these from the repo root:

    nix develop
    edit-secrets                     # or: edit-secrets secrets/<file>.yaml

`edit-secrets` asks for your key: paste the `AGE-SECRET-KEY-1…` line from
Bitwarden. It stays hidden, out of your shell history, and is gone when the
editor closes. Then the file opens decrypted, and it is re-encrypted when you
save. Always edit through it (or `sops`); opening the file directly only shows
`ENC[...]`. Never paste the key directly into a command.

To change your login password:

    nix develop
    mkpasswd -m yescrypt             # type the new password, copy the hash
    edit-secrets                     # replace the user-password value

Then rebuild, and test the new password with `su - kodnova` while still
logged in.

To set or replace the GitHub token (one token for every machine, used by `gh`,
T3 Code and the agents; `modules/features/github.nix`):

1. On GitHub: Settings > Developer settings > Fine-grained tokens. Choose all
   repositories, with read and write access to Contents, Pull requests, Issues
   and Workflows, and read access to Actions and Commit statuses.
2. Run `edit-secrets` and set `github-token: <the token>`.
3. Commit, then pull and rebuild on each machine.

Don't also save a token in T3 Code's settings or run `gh auth login`. Either one
overrides this token on that machine.

`t3-key` is the private SSH key T3 Code uses for git. It spans several lines, so
it needs a `|` and every line indented:

    t3-key: |
        -----BEGIN OPENSSH PRIVATE KEY-----
        ...
        -----END OPENSSH PRIVATE KEY-----

If your own key is lost, a machine's host key also works (as root):

    sudo SOPS_AGE_SSH_PRIVATE_KEY_FILE=/persist/etc/ssh/ssh_host_ed25519_key \
      nix develop --command sops secrets/common.yaml

## Adding a machine

1. The machine needs a persisted SSH host key (`/etc/ssh` in
   `modules/persist.nix`). One is created when `services.openssh.enable =
   true`. With SSH off (like luna), create it without a passphrase:

       sudo ssh-keygen -t ed25519 -N "" -f /persist/etc/ssh/ssh_host_ed25519_key

2. Print its public key, `cat /persist/etc/ssh/ssh_host_ed25519_key.pub`, and
   convert it to an age key on any machine with the repo:

       echo '<the ssh-ed25519 line>' | nix develop --command ssh-to-age

3. On a machine that can already decrypt, add the key to `.sops.yaml`
   (under `keys:` and in each file's list it should read), then run
   `rekey-secrets` inside `nix develop`. It asks for your key and
   re-encrypts every file in `secrets/` for the new lists.

4. In that machine's module, declare the secret and use it, as the
   workstations do in `modules/features/secrets.nix` and `modules/users.nix`.
5. Commit, pull, rebuild.

## Lockout warning

`users.mutableUsers = false`, so if the password secret fails to decrypt at
boot, the user has no password. Switch one machine at a time, keep a logged-in
session open while testing, and remember the previous generation in the boot
menu still has the old password.
