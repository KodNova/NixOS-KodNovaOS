# NixOS-KodNovaOS

Personal NixOS flake for four machines: `luna` (laptop), `sol` (desktop), `zpm`
(server) and `kino` (home theater PC). Read `README.md` first for the structure and roadmap, and
`Docs/Installation.md` before touching disks or installs.

## This repo is public

Anything committed here can be read by anyone, permanently, including through
git history. This covers code, comments, docs and commit messages.

- Never add passwords, password hashes, private keys, tokens or API keys in
  plain text. Secrets go through sops-nix (see Secrets below). The hashes
  still in `modules/users.nix` for `zpm` are placeholders waiting
  to move to sops, not a pattern to copy.
- Ask before adding personal details: real names, private emails, locations,
  public IPs, private hostnames, or details of internal services.
- Nix copies source files and evaluated strings into the world-readable
  `/nix/store`. Secrets don't belong there even in a private repo.

## Layout

- Every `.nix` file under `modules/` is imported automatically (import-tree).
  Files add to shared modules through `flake.nixosModules.<name>`.
- `modules/fleet.nix` decides which modules each machine gets. `base` goes to
  all of them, `workstation` to `luna` and `sol`, `server` to `zpm`,
  `htpc` to `kino`.
- `<host>Module` holds settings for one machine.
- `modules/users/<name>.nix` holds everything specific to one person. A machine
  can have several. `kino` has only `tv`, which has no password or sudo.
- Home-manager settings for every user go through `my.home`, for one user through
  `my.users.<name>.home`.
- `modules/features/ai/instructions.md` is the source of the user's global agent
  instructions, installed on every machine with the `kodnova` module. It is not about this repo; edit it
  only when asked.

## Secrets

sops-nix with age keys. Read `Docs/Secrets.md` before touching any of it.

- Encrypted files live in `secrets/`, and `.sops.yaml` lists which keys can
  read each one. Machines decrypt at boot with their SSH host key into
  `/run/secrets` (RAM). `sol` and `luna` use sops; `zpm` and `kino` do not yet.
- You can't read or change secret values. The editing key is only in the
  user's Bitwarden, never on disk. Don't ask the user to paste a secret or
  the key into chat: hand them the `sops` steps from `Docs/Secrets.md`.
- You can declare secrets in Nix (`sops.secrets.<name>`) and reference them
  by `config.sops.secrets.<name>.path`. Never read a secret into a Nix value
  (`builtins.readFile`, string interpolation), because that puts it in
  `/nix/store`.
- Never write decrypted output into the repo or anywhere persistent.
- `sops.age.sshKeyPaths` points at `/persist/etc/ssh/...` on purpose.
  `neededForUsers` secrets are decrypted before impermanence's bind mounts
  exist, so don't change it to `/etc/ssh`.
- `users.mutableUsers = false`: if the password secret fails to decrypt, the
  user can't log in. Treat changes to the password wiring as risky, build
  first, and tell the user to keep a session open when they switch.
- A new machine has to be added to `.sops.yaml` and the file re-encrypted
  with `rekey-secrets` (in `nix develop`). That needs the editing key, so
  the user does it.

## Gotchas

- Nix ignores untracked files. Run `git add -N <file>` on new ones before
  evaluating.
- The root filesystem, including most of the home directory, is wiped on boot.
  An app that must keep state needs its paths in `modules/persist.nix`.

## Making changes

- Work happens on `Dev` and reaches `main` by pull request. Committing on `Dev`
  is fine when the user asks for a commit.
- Commit subjects follow `add:`, `update:`, `fix:` or `remove:` plus a short
  description.
- Build the affected machine without activating it, and evaluate the others if
  you changed something shared:

      nix build --no-link .#nixosConfigurations.luna.config.system.build.toplevel
      nix eval --raw .#nixosConfigurations.sol.config.system.build.toplevel.drvPath

- Don't run `nixos-rebuild switch`, `boot` or `test`, or anything from `disko/`.
  The user activates changes.
