work() {
  cd "$HOME/src/lambda" "$@"
}

next() {
  cd "$HOME/src/next" "$@"
}

optixsync() {
  cd "$HOME/src/optixsync/" "$@"
}

notes() {
  cd "$HOME/src/my/notes" "$@"
}

boombox() {
  cd "$HOME/src/boombox" "$@"
}

[ -f "$HOME/.config/shell/lambda.sh" ] && source "$HOME/.config/shell/lambda.sh"

deepseek() {
  command ollama run deepseek-coder:6.7b "$@"
}

qwen3() {
  command ollama run qwen3:8b "$@"
}
