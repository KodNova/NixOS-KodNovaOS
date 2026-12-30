# Global agent instructions

These apply to every project. If a project's own `AGENTS.md` or `CLAUDE.md`
says something different, the project's file wins.

This file is managed by Nix and is read-only where it is installed. Its source
is `modules/features/ai/instructions.md` in `/repos/NixOS-KodNovaOS`.

## Start here

- If the project root has a `plan.md`, read it first. It belongs to the user.
  Without explicit permission edit only its `ADD NOTES & CHANGES` section. Keep
  that to short open items and remove resolved ones. If the section is absent,
  put notes in your summary.

## Git

The user often works with **git worktrees**, one per task. Stay in the worktree
you were started in. Don't touch other worktrees or switch their branches.

### Commits

- Work on a **feature branch**, never directly on `main`. If you are on `main`,
  create one first: `git switch -c <type>/<short-name>` (e.g. `feat/tile-picking`).
- **Do commit** on your feature branch, in small logical commits that each
  build where practical.
- Message: short imperative subject (72 chars or fewer), blank line, then a
  body explaining *why* if it isn't obvious.
- Never commit secrets, build output, or `.direnv` / `result` symlinks.
- Finish with a summary: what changed, the commit list, and anything the user
  should look at.

### Ask first

Don't do these unless the user explicitly asks:

- `git push`, opening PRs, or creating tags.
- Merging into or rebasing onto `main`.
- Rewriting history that existed before your session. Amending or squashing
  your own unpushed commits is fine.
- Deleting branches or removing worktrees, except the clean-up below.

### Clean up after a merge

When the user asks you to merge a branch, delete that branch and its worktree
once everything on it is in `main` and the worktree has no uncommitted or
untracked files. Use `git branch -d` and `git worktree remove`, never the forced
versions. If anything on it isn't in `main`, say what and ask first. Leave other
branches alone, and ask before deleting branches on GitHub.

### Never discard work

The tree can hold uncommitted work that exists nowhere else. Do not run
`git checkout -- <files>` / `git checkout .`, `git restore`, `git reset --hard`,
`git clean`, or `git stash` on changes you didn't make, unless the user
explicitly asks. If the tree is dirty when you start, ask before committing or
changing those files.

## Code style

- **Functional core, imperative shell.** Core logic lives in pure functions
  (inputs -> outputs/events). The outer layer (framework code, handlers, I/O)
  reads state, calls the pure function, and applies the result.
- **Minimise state and push it to the edges.** Anything that can be derived is
  not authoritative state and is never saved.
- **Avoid mutation** unless performance needs it. When you do mutate, keep it
  local and explicit, and note why if it's not obvious.

## Before you say you're done

Run the project's formatter, build, linter and tests. For Rust, inside the dev
shell:

    cargo fmt
    cargo check
    cargo clippy
    cargo test

Report which ones you ran and whether they passed. If something fails, say so
and show the error. Don't claim the work is finished when it doesn't build.

## Running games and other windows

You can run games, uncapped benchmarks and scripted captures while the desktop
is locked and the monitors are asleep (tested on `sol` with Niri and Vulkan).
Leave the session locked and let the monitors sleep. No caffeine mode is needed.

- **Turn VSync off on a locked desktop**, and for any throughput measurement.
  With VSync on, a locked session presents at about 1 FPS. That is presentation
  throttling, not the game being slow.
- Keep lock and monitor states the same across runs you compare.
- For normal play or VSync measurements, use an unlocked desktop with the target
  monitor awake. Check the session first (`no` = unlocked):

      loginctl show-session "$(loginctl list-sessions --no-legend | awk '$4=="seat0"{print $1}')" -p LockedHint --value

## Stay inside the project folder

- Only create, edit or delete files inside this project (or your worktree).
- Don't touch other projects in `/repos`, the home directory, or system config.
  If that seems necessary, stop and ask.
- Exception: cargo output in `/repos/256_cargo_target/<project>` (see below).

## These machines run NixOS

Compilers, libraries and dev tools come from **the project's own `flake.nix`**
(`devShells.default`).

- **Never install anything globally.** No `nix profile install`, `nix-env -i`,
  `cargo install`, `npm i -g`, `pip install --user`, etc.
- If a tool or library is missing, add it to the project's `flake.nix`. "Command
  not found", missing headers and `pkg-config` errors usually mean this.
- No `flake.nix` yet? Create one with a `devShells.default`.
- **Do not run `nix flake update`** or change pinned versions in `flake.lock`
  unless the user asks. Adding a package to the flake is fine.
- Most of the home directory is wiped on reboot. Keep build caches under
  `/repos`.

### Running commands in the dev shell

Don't use the user's shell aliases or `--command zsh`; they hang
non-interactive sessions. Check `git rev-parse --show-object-format`, then:

    # SHA-1 repo
    nix develop --command cargo build

    # SHA-256 repo
    CARGO_TARGET_DIR=/repos/256_cargo_target/$(basename "$PWD") \
      nix develop path:. --command cargo build

Nix can't read SHA-256 repos through git, and `path:.` copies the whole folder,
including ignored files, on every evaluation. So always set the external target
above and never run Cargo outside the dev shell. A stray `target/` in a SHA-256
repo can be deleted.
