#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    echo "refusing to overwrite (not a symlink): $dst" >&2
    exit 1
  fi
  ln -sfn "$src" "$dst"
  echo "linked: $dst -> $src"
}

link "$ROOT/.gitconfig" "$HOME/.gitconfig"
link "$ROOT/.gitignore_global" "$HOME/.gitignore_global"
link "$ROOT/.iex.exs" "$HOME/.iex.exs"
link "$ROOT/.zshrc" "$HOME/.zshrc"

link "$ROOT/aerospace/aerospace.toml" "$HOME/.config/aerospace/aerospace.toml"

link "$ROOT/btop/btop.conf" "$HOME/.config/btop/btop.conf"
link "$ROOT/btop/themes/rose-pine.theme" "$HOME/.config/btop/themes/rose-pine.theme"
link "$ROOT/btop/themes/rose-pine-moon.theme" "$HOME/.config/btop/themes/rose-pine-moon.theme"
link "$ROOT/btop/themes/rose-pine-dawn.theme" "$HOME/.config/btop/themes/rose-pine-dawn.theme"

link "$ROOT/ghostty/config.ghostty" "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config.ghostty"

link "$ROOT/hunk/config.toml" "$HOME/.config/hunk/config.toml"

link "$ROOT/nvim" "$HOME/.config/nvim"

link "$ROOT/pi/agent/extensions" "$HOME/.pi/agent/extensions"

link "$ROOT/rex/init.lua" "${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua"

link "$ROOT/starship/starship.toml" "$HOME/.config/starship.toml"

# Stream Deck: the app saves its files on quit, so it must be closed while a
# link changes. Skip (with a warning) if it's open and the link isn't already
# in place.
STREAM_DECK="$HOME/Library/Application Support/com.elgato.StreamDeck"
stream_deck_link() {
  local src="$1" dst="$2"
  if [[ "$(readlink "$dst" 2>/dev/null)" == "$src" ]]; then
    echo "linked: $dst -> $src"
  elif pgrep -x "Stream Deck" >/dev/null; then
    echo "skipped: $dst (quit the Stream Deck app, then run this again)" >&2
  else
    link "$src" "$dst"
  fi
}

stream_deck_link "$ROOT/stream-deck/profiles" "$STREAM_DECK/ProfilesV3"
stream_deck_link "$ROOT/stream-deck/plugins/td-controls/com.tonydang.td-controls.sdPlugin" "$STREAM_DECK/Plugins/com.tonydang.td-controls.sdPlugin"
