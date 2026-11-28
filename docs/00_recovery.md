# Recover a machine from scratch

Follow top to bottom. Ubuntu first; macOS differences are marked **macOS:**.
Each step: run the commands, verify the **Check:** line, move on.

---

## 0. Have these ready (they are NOT in git)

- [ ] SSH key with GitHub access (or a browser to add a new one)
- [ ] Contents of `secrets.sh` (password manager)
- [ ] Work VPN / work git access (for work repos and `rustmeter`)

> description: Everything else is rebuilt from `~/dotfiles`. These three are the only things you can't regenerate.

---

## 1. Base packages

```sh
sudo apt update
sudo apt install -y git curl zsh build-essential pkg-config libudev-dev \
  silversearcher-ag wl-clipboard unzip
```

**macOS:** Install brew (<https://brew.sh>), then: `brew install git zsh the_silver_searcher zsh-syntax-highlighting`

**Check:** `git --version && zsh --version`

> description: Compilers and headers that `cargo install` and mise need. `ag` is not available via mise, so it comes from apt/brew. `libudev-dev` is needed to build probe-rs.

---

## 2. SSH key → GitHub

```sh
ssh-keygen -t ed25519            # no passphrase
cat ~/.ssh/id_ed25519.pub        # paste into GitHub → Settings → SSH keys
chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_ed25519
ssh -T git@github.com
```

**Check:** `Hi Snake-Sanders! You've successfully authenticated`

> description: The dotfiles remote is SSH. If you restored an old key instead, just fix permissions. Multi-account setup: see `00_git.md`.

---

## 3. Clone dotfiles

```sh
git clone git@github.com:Snake-Sanders/dotfiles.git ~/dotfiles
```

**Check:** `ls ~/dotfiles/mise/config.toml`

> description: Must be exactly `~/dotfiles` because every symlink in `[dotfiles]` points there.

---

## 4. Install mise

```sh
curl https://mise.run | sh
~/.local/bin/mise --version
```

**macOS:** `brew install mise`

**Check:** prints a version

> description: Installs the single `mise` binary into `~/.local/bin`. Don't activate it in any shell file; the dotfiles already do that.

---

## 5. Create the symlinks

```sh
cd ~/dotfiles
~/.local/bin/mise trust
~/.local/bin/mise bootstrap dotfiles apply -y
~/.local/bin/mise bootstrap dotfiles status
```

If it complains a target already exists (e.g. a default `~/.zshenv`): rename that file to `*.bak` and re-run. Use `--force` only when you are sure.

**Check:** every line in `status` says `applied`

> description: mise can't see the `[dotfiles]` table yet (`~/.config/mise` doesn't exist), so you run it from inside `~/dotfiles`, where it reads `mise/config.toml` as a project config. That needs `mise trust` once. It links `~/.zshenv`, `~/.config/zsh`, `~/.config/mise`, nvim, tmux, … to the repo.

---

## 6. zsh + oh-my-zsh + plugins

```sh
chsh -s "$(which zsh)"
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
ZC=~/.oh-my-zsh/custom/plugins
git clone https://github.com/zsh-users/zsh-autosuggestions     $ZC/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting $ZC/zsh-syntax-highlighting
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.zsh/zsh-syntax-highlighting
```

**macOS:** skip the last clone (the mac `.zshrc` loads syntax highlighting from brew)

**Check:** `ls ~/.oh-my-zsh/oh-my-zsh.sh`

> description: `.zshrc` sources oh-my-zsh and these plugins; without them a new shell prints errors. `--keep-zshrc` stops the installer from writing a `~/.zshrc` (yours lives in `~/.config/zsh/<os>/`).

---

## 7. Install all mise tools

```sh
~/.local/bin/mise install
```

Then **close the terminal and open a new one** (log out/in if `chsh` doesn't apply).

**Check:** new terminal opens without errors; `which nvim starship cargo probe-rs defmt-print` all point into `~/.local/share/mise/`

> description: Installs every tool listed in `~/.config/mise/config.toml` (nvim, rust, fzf, atuin, starship, …) plus, on Linux, `config.linux.toml` (work/embedded `cargo:` tools: probe-rs, defmt-print, cargo-binutils, …). Rust `stable` comes with its own rustup. On a fresh machine `cargo-binstall` isn't there yet, so the cargo tools compile from source: expect several minutes.

---

## 8. mise tasks

```sh
mise run bootstrap     # mermaid-cli, cargo-binstall, herdr plugins
```

**Check:** `which cargo-binstall`

> description: One-off installers defined as tasks in `mise/config.toml`.

---

## 9. Work-only tools

`rustmeter`: internal work tool, so install it following the team's instructions.

**Check:** `rustmeter --help`

> description: Every other cargo tool is declared in `mise/config.toml` and was installed in step 7. `rustmeter` comes from the work git server, so it stays out of the personal dotfiles.

---

## 10. Secrets

```sh
$EDITOR ~/dotfiles/shell/secrets.sh     # paste from password manager
chmod 600 ~/dotfiles/shell/secrets.sh
```

**Check:** `git -C ~/dotfiles status` does **not** list `secrets.sh`

> description: Sourced by `.zshrc`. It's in `.gitignore`, so never commit it. If a key was on the lost machine, rotate it.

---

## 11. Git identity

Create `~/.gitconfig` (work) and `~/.gitconfig-personal` → follow `00_git.md`.

**Check:** `cd ~/dotfiles && git config user.email` shows the personal address

> description: Not in dotfiles. `includeIf` switches identity per folder.

---

## 12. Things outside dotfiles (Ubuntu)

| What | How |
|---|---|
| ARM GNU toolchain | Download `arm-gnu-toolchain-14.3.rel1-x86_64-arm-none-eabi` from Arm, extract to `/opt/` (path is hardcoded in `.zshrc`) |
| J-Link / probe access | Install SEGGER J-Link (adds `99-jlink.rules`), then `sudo usermod -aG plugdev,dialout $USER` and log out/in |
| Ghostty | `snap install ghostty --classic` |
| Sway + launcher | `sudo apt install sway fuzzel waybar mako-notifier slurp jq xdg-desktop-portal-wlr brightnessctl` (configs come from `[dotfiles]`; pick "Sway" at the login screen) |
| Build deps for `wiremix` / `bluetui` / `satty` (mise cargo tools) | `sudo apt install pkg-config libclang-dev libpipewire-0.3-dev libdbus-1-dev libgtk-4-dev libadwaita-1-dev libepoxy-dev` (libclang is for bindgen in wiremix's pipewire bindings), then `mise install` |
| Nerd Font | FiraMono Nerd Font → `~/.fonts/` → `fc-cache -fv` |
| tmux plugins | `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`, then in tmux `<prefix> I` |
| GNOME shortcuts | `dconf load /org/gnome/desktop/wm/keybindings/ < ~/dotfiles/ubuntu/settings/keybindings.bkp` (same for `peripherals.bkp` → `/org/gnome/desktop/peripherals/`) |
| Atuin history | `atuin import zsh` (or `atuin login` if you sync) |
| VPN, Goose | see `ubuntu/ubuntu_install.md` |

> description: Things installed system-wide or by GUI that the dotfiles only reference.

---

## 13. Final check

```sh
env -i HOME=$HOME PATH=/usr/bin:/bin zsh -c 'echo $ZDOTDIR; command -v cargo'
cd ~/src/lambda && rustc -V      # after cloning the repo
mise doctor
```

**Check:** `ZDOTDIR` = `~/.config/zsh/ubuntu`, cargo = `…/mise/shims/cargo`, Lambda rustc = `1.89.0`

> description: The first line simulates a script/cron shell; it must find mise's cargo, not an old rustup. First `cargo` run in a project downloads the toolchain from its `rust-toolchain.toml`.

---

## How the pieces find each other

```text
zsh starts
 └─ ~/.zshenv ──symlink──▶ dotfiles/zsh/.zshenv          (every shell)
     ├─ $OSTYPE → ZDOTDIR = ~/.config/zsh/ubuntu | macos
     ├─ PATH += ~/.local/bin (mise), ~/.cargo/bin
     ├─ MISE_AUTO_ENV=1     → mise also loads config.linux.toml on Linux
     └─ non-interactive?    → PATH += mise shims
 └─ $ZDOTDIR/.zshrc                                       (interactive only)
     ├─ oh-my-zsh + plugins
     ├─ eval "$(mise activate zsh)"  → tools from ~/.config/mise/config.toml
     └─ source ~/.config/shell/{secrets,linux}.sh

~/.config/zsh  ──symlink──▶ dotfiles/zsh
~/.config/mise ──symlink──▶ dotfiles/mise      ([dotfiles] table creates all links)
dotfiles/zsh/<os>/.zshenv ──▶ ../.zshenv       (used when ZDOTDIR is inherited, e.g. new herdr/tmux pane)

Rust:  mise rust "stable" = rustup + RUSTUP_HOME/CARGO_HOME
       project rust-toolchain.toml picks the version (Lambda: 1.89.0)
```
