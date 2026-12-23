# Global agent instructions

These apply to every project. If a project's own `AGENTS.md` or `CLAUDE.md`
says something different, the project's file wins.

This file is managed by Nix and is read-only where it is installed. Its source
is `modules/features/ai/instructions.md` in `/repos/NixOS-KodNovaOS`.

## Start here

- If the project root has a `plan.md`, read it first. It belongs to the user.
  Without explicit permission edit only its `ADD NOTES & CHANGES` section. If
  that section is absent, put notes in your summary.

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
- Deleting branches or removing worktrees.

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
