#!/usr/bin/env bash
# Installs this kitty + fish (+ starship prompt) config into ~/.config,
# plus the packages it uses on CachyOS/Arch.
# Anything it replaces is moved to ~/.config-backup-<date>/ first.
#   curl -fsSL https://raw.githubusercontent.com/Garry04/kitty-fish-config/main/install.sh | bash
set -euo pipefail

REPO=https://github.com/Garry04/kitty-fish-config
CFG=${XDG_CONFIG_HOME:-$HOME/.config}
BACKUP=$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)

# Run from a clone, or download the repo when piped through curl
SRC=$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" 2>/dev/null && pwd || true)
if [[ ! -f "$SRC/kitty/kitty.conf" ]]; then
    SRC=$(mktemp -d)
    trap 'rm -rf "$SRC"' EXIT
    echo "Downloading $REPO ..."
    curl -fsSL "$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$SRC" --strip-components=1
fi

backup() {  # backup <path>
    [[ -e "$1" || -L "$1" ]] || return 0
    mkdir -p "$BACKUP/$(dirname "${1#$CFG/}")"
    mv "$1" "$BACKUP/${1#$CFG/}"
    echo "  backed up $1"
}

echo "Installing kitty config"
backup "$CFG/kitty"
mkdir -p "$CFG/kitty"
cp -r "$SRC/kitty/." "$CFG/kitty/"

echo "Installing fish config (your fish_variables / history are kept)"
mkdir -p "$CFG/fish/conf.d" "$CFG/fish/functions"
backup "$CFG/fish/config.fish"
for f in "$SRC"/fish/conf.d/* "$SRC"/fish/functions/*; do
    rel=${f#$SRC/fish/}
    backup "$CFG/fish/$rel"
done
cp "$SRC/fish/config.fish" "$CFG/fish/"
cp "$SRC"/fish/conf.d/* "$CFG/fish/conf.d/"
cp "$SRC"/fish/functions/* "$CFG/fish/functions/"

echo "Installing starship prompt config"
backup "$CFG/starship.toml"
cp "$SRC/starship/starship.toml" "$CFG/starship.toml"

[[ -d "$BACKUP" ]] && echo "Old files saved in $BACKUP"

PKGS=(kitty fish starship eza bat fzf psmisc ttf-jetbrains-mono-nerd)
if command -v pacman >/dev/null; then
    echo
    echo "Installing packages (CachyOS/Arch): ${PKGS[*]}"
    # pacman's prompts read from the terminal, since stdin is this script under curl | bash
    sudo pacman -S --needed "${PKGS[@]}" </dev/tty
    fc-cache -f >/dev/null 2>&1 || true
else
    echo
    echo "Not on Arch/CachyOS: install these yourself: ${PKGS[*]}"
    echo "  (starship: https://starship.rs, font: JetBrains Mono Nerd Font)"
fi
command -v fish >/dev/null && [[ "$(basename "${SHELL:-}")" != fish ]] && \
    echo "Make fish your login shell:  chsh -s $(command -v fish)"
echo "Done. Open a new kitty window."
