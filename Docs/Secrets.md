# Secrets (sops-nix)

Secrets live encrypted in `secrets/`. Only the keys listed in `.sops.yaml` can
decrypt them, so the files are safe to commit. At boot each machine decrypts
what it needs into `/run/secrets` (RAM only). The Nix config only ever sees the
file path, never the secret, so nothing secret reaches `/nix/store`.

| File                 | Who can read it | Holds               |
| -------------------- | --------------- | ------------------- |
| `secrets/common.yaml` | you, sol        | `user-password` hash |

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

If your own key is lost, a machine's host key also works (as root):

    sudo SOPS_AGE_SSH_PRIVATE_KEY_FILE=/persist/etc/ssh/ssh_host_ed25519_key \
      nix develop --command sops secrets/common.yaml

## Adding a machine

1. The machine needs an SSH host key. One is created when
   `services.openssh.enable = true`, and it must be persisted (`/etc/ssh` in
   `modules/persist.nix`).
2. On that machine, print its age key:

       nix develop --command sh -c 'ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub'

3. On a machine that can already decrypt, add the key to `.sops.yaml`
   (under `keys:` and in each file's list it should read), then run:

       nix develop --command sops updatekeys secrets/common.yaml

4. In that machine's module, declare the secret and use it, as sol does in
   `modules/features/secrets.nix` and `modules/users.nix`.
5. Commit, pull, rebuild.

## Lockout warning

`users.mutableUsers = false`, so if the password secret fails to decrypt at
boot, the user has no password. Switch one machine at a time, keep a logged-in
session open while testing, and remember the previous generation in the boot
menu still has the old password.
