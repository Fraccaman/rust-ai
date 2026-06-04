# AI Workspace

My personal boilerplate for Rust projects: a scaffold tuned for AI-agent workflows: strict lints, a `just`-driven
task runner, a reproducible dev container (DevPod + mise), and CI that mirrors local
checks. Agent guidance lives in [AGENTS.md](AGENTS.md) (linked from
[CLAUDE.md](CLAUDE.md)); the rest of this file covers how to build, test, and run.

## Quick Start

```sh
just hooks       # install pre-commit hook (fmt check + clippy)
just ci          # lint + test + audit (mirrors CI)
just run         # cargo run --locked
```

Tools (Rust + clippy/rustfmt, `just`, `taplo`, `cargo-nextest`, `cargo-audit`) are
declared in [mise.toml](mise.toml). Inside the dev container they install automatically;
outside it, run `mise install` first (or install them yourself).

## Build & Dev

The [justfile](justfile) is the entry point for every task — run `just` to list recipes.

| Recipe | What it does |
|--------|--------------|
| `just build` | `cargo build --locked` |
| `just run *ARGS` | `cargo run --locked -- ARGS` |
| `just test` | `cargo nextest run` |
| `just lint` | `cargo fmt --check`, `taplo fmt --check`, `clippy -D warnings` |
| `just fmt` | auto-format Rust + TOML |
| `just audit` | `cargo audit` for security advisories |
| `just hooks` | install `.githooks` pre-commit hook |
| `just ci` | `lint` + `test` + `audit` |

Layout:
- [src/main.rs](src/main.rs) — binary entry point (`app`).
- [Cargo.toml](Cargo.toml) — package + strict lints (`unsafe_code = "forbid"`,
  clippy `all`/`pedantic` warn) and a size-optimized release profile (LTO, strip,
  `panic = "abort"`).
- [rust-toolchain.toml](rust-toolchain.toml) — pinned toolchain.
- CI: [.github/workflows/](.github/workflows/) — `ci.yml` runs the `just` checks on
  push/PR; `docker.yml` builds the image.

## Tooling

Two helpers for AI agents worth considering to install, specifically to improve coding on a Rust codebase.

### Caveman

Token-compression mode — agents respond terse (drop articles, filler, pleasantries) while keeping all technical substance. Cuts output tokens ~75%.

- Toggle: `/caveman lite|full|ultra` (default: full).
- Off: say "stop caveman" or "normal mode".
- Code, commits, PRs, and security warnings stay written normally.
- Help: `/caveman-help`.
- Install: [github.com/JuliusBrussee/caveman/blob/main/INSTALL.md](https://github.com/JuliusBrussee/caveman/blob/main/INSTALL.md)

### RTK (Rust Token Killer)

Token-optimizing CLI proxy. Cuts 60-90% tokens on dev operations by filtering command output.

- Auto-applied via Claude Code hook — `git status` → `rtk git status` transparently.
- Meta commands run directly:
  - `rtk gain` — token savings analytics.
  - `rtk gain --history` — usage history with savings.
  - `rtk discover` — find missed savings opportunities.
  - `rtk proxy <cmd>` — run raw command, no filtering (debug).
- Verify install: `rtk --version`, `which rtk`.
- Install: [rtk-ai.app/#install](https://www.rtk-ai.app/#install)
- ⚠️ Name collision: if `rtk gain` fails, you may have a different `rtk` (Rust Type Kit) on PATH.

## Dev Environment (DevPod + Dev Container + mise + chezmoi)

Portable, reproducible dev box. The container ships only the OS + the `mise` binary;
all tooling (Rust stable + clippy/rustfmt, `just`, `cargo-nextest`, `cargo-audit`,
`chezmoi`) is installed at runtime by `mise` from [mise.toml](mise.toml). This mirrors CI,
so "works in the container" == "passes CI", and tool versions can change by editing
`mise.toml` with no image rebuild.

Layout:
- [.devcontainer/Dockerfile](.devcontainer/Dockerfile) — thin base + `mise` binary, shell activation.
- [.devcontainer/devcontainer.json](.devcontainer/devcontainer.json) — runs `scripts/setup` on create.
- [scripts/setup](scripts/setup) — `mise trust && mise install`, then applies starter dotfiles.
- [mise.toml](mise.toml) — project tool versions (committed).
- [dotfiles/](dotfiles/) — starter chezmoi source; move to your own repo, then DevPod's `--dotfiles` takes over.

Usage:

```sh
devpod up . --ide vscode                                   # build + open
devpod up . --dotfiles git@github.com:<you>/dotfiles.git   # once you have a dotfiles repo
```

Tradeoff: first `devpod up` is slower (mise installs the toolchain); later version
swaps need no image rebuild. VS Code "Reopen in Container" also works (standard
devcontainer underneath).

Verify inside the container: `mise current`, then `just ci` (lint + test + audit) and `cargo run`.
