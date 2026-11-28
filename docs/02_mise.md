# Mise

<https://mise.jdx.dev/>. Setting up a new machine: see `00_recovery.md`.

## Install

```sh
curl https://mise.run | sh      # Linux → ~/.local/bin/mise
brew install mise               # macOS
```

> description: Activation is already in the dotfiles: `mise activate zsh` in `.zshrc` (interactive shells), shims on PATH in `.zshenv` (scripts, cron, ssh). Don't add it anywhere else.

## Where the config lives

| File | Loaded | Contains |
|---|---|---|
| `~/.config/mise/config.toml` | always | global tools, `[dotfiles]`, shell aliases, tasks |
| `~/.config/mise/config.linux.toml` | Linux only (`MISE_AUTO_ENV=1` in `.zshenv`) | Linux env vars, `qa` / `flash_*` tasks |
| `<repo>/mise.toml` or `.mise.toml` | inside that repo | per-project tools and tasks |

`~/.config/mise` is a symlink to `~/dotfiles/mise`, so edits go straight into git.

> description: Keep a tool in **one** global file only. When two global files set the same tool, one silently wins (this happened with `rust` in `config.toml` vs `mise.toml`).

## Daily commands

```sh
mise ls                        # installed tools + where each version comes from
mise install                   # install everything in the config
mise use -g --pin bat          # add a tool globally, pinned to the current version
mise use -g --pin cargo:bookokrat
mise outdated                  # what has newer versions
mise upgrade <tool>            # upgrade within the pinned range
mise uninstall <tool>@<ver>    # remove an install (does NOT edit the config)
mise prune                     # remove installs no config references
mise self-update
mise doctor                    # when something is weird
```

> description: `mise uninstall` only removes files. If the config still requests that version you get `mise WARN missing: <tool>@<ver>` in every new shell; fix the config line.

## Dotfiles (symlinks)

```sh
mise bootstrap dotfiles status         # what is linked
mise bootstrap dotfiles apply          # create missing links
mise bootstrap dotfiles apply '~/.zshenv'   # just one
```

Add a link: add `"~/target" = "~/dotfiles/source"` under `[dotfiles]`, then `apply`.
Remove a link: delete the entry, then `rm ~/target` (mise won't remove it).

> description: `mise dotfiles …` is deprecated; use `mise bootstrap dotfiles …`. If the target already exists as a real file, rename it first or use `--force`.

## Tasks

```sh
mise tasks                     # list
mise run qa                    # fmt + clippy + test (Rust project, Linux)
mise run flash_debug -- --help
mise run bootstrap             # new machine one-offs
```

> description: Global tasks are defined in `config.toml` / `config.linux.toml`; scripts live in `~/dotfiles/mise/scripts/`.

## Rust with mise

Rules:

1. **One** global rust in mise: `rust = "stable"`. Don't add more global Rust versions.
2. Projects pin their version with `rust-toolchain.toml`, not a mise `rust = …` line.
3. Check what a project uses: `cd <repo> && rustc -V`.

> description: Each mise Rust version gets its own `RUSTUP_HOME` **and** `CARGO_HOME` (`~/.local/share/mise/installs/rust/<ver>/`). `rust-toolchain.toml` installs into whichever is active, so several mise Rust versions mean the same toolchain downloaded several times, and separate `cargo install` bin folders. With one mise Rust, everything lands in one place. `~/.rustup` is no longer used.

Where things end up:

| What | Path |
|---|---|
| toolchains (1.89.0, stable, …) | `~/.local/share/mise/installs/rust/stable/toolchains/` |
| crates.io cache | `~/.local/share/mise/installs/rust/stable/registry/` |
| cargo tools declared as `cargo:<crate>` (probe-rs, defmt-print, …) | `~/.local/share/mise/installs/cargo-<crate>/<ver>/bin/` |
| ad-hoc `cargo install` (avoid; add a `cargo:` entry instead) | `~/.local/share/mise/installs/rust/stable/bin/` |

## Cargo packages

Install cargo tools through mise, not `cargo install`.

| Kind of tool | File | Example |
|---|---|---|
| general (all machines) | `config.toml` | csvlens, hexyl, cargo-sweep |
| work / embedded (Linux only) | `config.linux.toml` | probe-rs-tools, defmt-print, cargo-binutils |

```sh
# general tool -> config.toml
mise use -g --pin cargo:cargo-expand

# work/embedded tool -> config.linux.toml
mise use -p ~/.config/mise/config.linux.toml --pin cargo:probe-rs-tools

# specific version
mise use -g cargo:cargo-expand@1.0.95

# from a git repo (tag, branch or rev)
mise use -g "cargo:https://github.com/user/repo@tag:v1.0.0"

# try once without adding it to any config
mise x cargo:cargo-expand -- cargo expand

# remove: delete the line from the config, then
mise prune
```

> description: `-g` and `-p` write the entry into the dotfiles, so `mise install` restores it on a new machine. mise uses `cargo-binstall` (prebuilt binary) when available, else compiles. Each tool gets its own folder, so it survives a Rust version change. Plain `cargo install` is untracked, lands in the Rust install's `bin/`, and disappears from PATH when the global Rust changes.

> description: Don't put work-internal tools from the work git server (e.g. `rustmeter`) in the dotfiles: the repo is personal, so work URLs and credentials don't belong there. Install those manually.

## OS-specific tools

```toml
cliamp = { version = "2.2.0", os = ["macos"] }   # skipped on Linux
```

> description: Official mise tool option (`linux`, `macos`, `windows`; list several if needed). On other OSes the tool is ignored: no install, no `missing` warning. Use it for single tools; a whole group (like the work tools) gets its own file such as `config.linux.toml`.

## Per-project `.mise.toml` without touching `.gitignore`

```sh
cd /path/to/repo
echo ".mise.toml" >> .git/info/exclude     # repo-local ignore
mise use node@22                            # example: not rust, see rules above
```

## Tools not managed by mise

| Tool | Install | Why |
|---|---|---|
| `ag` (silver searcher) | `apt install silversearcher-ag` / `brew install the_silver_searcher` | not available in mise; used by `FZF_DEFAULT_COMMAND` |

## Tool notes

- **fzf**: `FZF_DEFAULT_COMMAND` uses `ag`, ignore list in `~/.config/ag/.ignore`.
- **starship**: config in `~/.config/starship.toml` (linked from dotfiles); `eval "$(starship init zsh)"` must stay last in `.zshrc`.
- **atuin**: first time on a machine run `atuin import zsh`.
- **nvim** needs `fd` and `ripgrep`; both come from mise.
