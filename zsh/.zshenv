# Linked to ~/.zshenv by mise [dotfiles].
# Runs for EVERY zsh (interactive, scripts, cron, ssh): keep it fast and silent.

case "$OSTYPE" in
  darwin*) export ZDOTDIR="$HOME/.config/zsh/macos" ;;
  *)       export ZDOTDIR="$HOME/.config/zsh/ubuntu" ;;
esac

typeset -U path                       # no duplicate PATH entries
# ~/.local/bin: mise itself; ~/.cargo/bin: cargo-installed tools (probe-rs, defmt-print, ...)
path=("$HOME/.local/bin" "$HOME/.cargo/bin" $path)

export MISE_AUTO_ENV=1

# Non-interactive shells use mise shims, so cargo/rustc come from mise
# instead of the old rustup in ~/.cargo/bin. Interactive shells get full `mise activate` in .zshrc.
[[ -o interactive ]] || path=("$HOME/.local/share/mise/shims" $path)
