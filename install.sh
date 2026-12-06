#!/usr/bin/env bash
# Installs this kitty + fish (+ starship prompt) config and a PipeWire
# resampling tweak into ~/.config,
# plus the packages it uses on CachyOS/Arch.
# Anything it replaces is moved to ~/.config-backup-<date>/ first.
#   curl -fsSL https://raw.githubusercontent.com/Garry04/kitty-fish-config/main/install.sh | bash
set -euo pipefail

REPO=https://github.com/Garry04/kitty-fish-config
PKGS=(kitty fish starship eza bat fzf psmisc wl-clipboard ttf-jetbrains-mono-nerd)

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root/sudo (it asks for sudo itself)." >&2
    exit 1
fi

CFG=${XDG_CONFIG_HOME:-$HOME/.config}
BACKUP=$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)

# Run from a clone: use the files next to this script. Piped through curl
# (no script file): always download, never pick up files from the current folder.
SRC=
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
    [[ -f "$SRC/kitty/kitty.conf" && -f "$SRC/fish/config.fish" ]] || SRC=
fi
if [[ -z "$SRC" ]]; then
    SRC=$(mktemp -d)
    trap 'rm -rf "$SRC"' EXIT
    echo "Downloading $REPO ..."
    curl -fsSL "$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$SRC" --strip-components=1
    [[ -f "$SRC/kitty/kitty.conf" ]] || { echo "Download failed." >&2; exit 1; }
fi

# --- packages ---------------------------------------------------------------
if command -v pacman >/dev/null; then
    echo "Installing packages (CachyOS/Arch): ${PKGS[*]}"
    # pacman's prompts must read the terminal: under curl | bash, stdin is this script
    if { : </dev/tty; } 2>/dev/null && sudo pacman -S --needed "${PKGS[@]}" </dev/tty; then
        fc-cache -f >/dev/null 2>&1 || true
    else
        echo "Packages not installed. Install them later with:"
        echo "  sudo pacman -S --needed ${PKGS[*]}"
        echo "(if pacman says a package wasn't found, run 'sudo pacman -Syu' first)"
    fi
else
    echo "Not on Arch/CachyOS, install these yourself: ${PKGS[*]}"
    echo "  (starship: https://starship.rs, font: JetBrains Mono Nerd Font)"
fi
echo

# --- config -----------------------------------------------------------------
backup() {  # backup <path> [new]: move it under $BACKUP, keeping its path relative to ~/.config
    [[ -e "$1" || -L "$1" ]] || return 0
    # already the same as what we're about to install (a re-run): nothing to save
    [[ -n "${2:-}" ]] && diff -rq "$1" "$2" >/dev/null 2>&1 && return 0
    local rel=${1#"$CFG"/}
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$1" "$BACKUP/$rel"
    echo "  backed up $1"
}

echo "Installing kitty config"
backup "$CFG/kitty" "$SRC/kitty"
mkdir -p "$CFG/kitty"
cp -r "$SRC/kitty/." "$CFG/kitty/"

echo "Installing fish config (fish_variables, history and other functions are kept)"
backup "$CFG/fish/config.fish" "$SRC/fish/config.fish"
for f in "$SRC"/fish/conf.d/* "$SRC"/fish/functions/*; do
    backup "$CFG/fish/${f#"$SRC"/fish/}" "$f"
done
mkdir -p "$CFG/fish/conf.d" "$CFG/fish/functions"
cp "$SRC/fish/config.fish" "$CFG/fish/"
cp "$SRC"/fish/conf.d/* "$CFG/fish/conf.d/"
cp "$SRC"/fish/functions/* "$CFG/fish/functions/"

echo "Installing starship prompt config"
backup "$CFG/starship.toml" "$SRC/starship/starship.toml"
cp "$SRC/starship/starship.toml" "$CFG/starship.toml"

echo "Installing PipeWire resample-quality tweak"
for d in client.conf.d pipewire-pulse.conf.d; do
    backup "$CFG/pipewire/$d/10-resample-quality.conf" "$SRC/pipewire/$d/10-resample-quality.conf"
    mkdir -p "$CFG/pipewire/$d"
    cp "$SRC/pipewire/$d/10-resample-quality.conf" "$CFG/pipewire/$d/"
done

# --- KDE: make kitty the default terminal ----------------------------------
if [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]] && command -v kwriteconfig6 >/dev/null \
    && command -v kitty >/dev/null && { : </dev/tty; } 2>/dev/null \
    && [[ "$(kreadconfig6 --file kdeglobals --group General --key TerminalService)" != kitty.desktop ]]; then
    echo
    read -r -p "Make kitty your default terminal (Ctrl+Alt+T, \"Open terminal here\")? [Y/n] " answer </dev/tty || answer=n
    if [[ -z "$answer" || "$answer" =~ ^[Yy] ]]; then
        for f in kdeglobals kglobalshortcutsrc; do   # copies: KDE keeps using the originals
            if [[ -f "$CFG/$f" ]]; then
                mkdir -p "$BACKUP"; cp "$CFG/$f" "$BACKUP/$f"; echo "  backed up $CFG/$f"
            fi
        done
        # what System Settings > Default Applications > Terminal Emulator writes
        kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
        kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
        # Ctrl+Alt+T is Konsole's own shortcut, so move it to kitty
        kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.konsole.desktop --key _launch none
        kwriteconfig6 --file kglobalshortcutsrc --group services --group kitty.desktop --key _launch "Ctrl+Alt+T"
        echo "kitty is now the default terminal (Ctrl+Alt+T works after logging out and back in)."
    fi
fi

if [[ -d "$BACKUP" ]]; then echo "Your old files are in $BACKUP"; fi

if command -v fish >/dev/null && [[ "$(basename "${SHELL:-}")" != fish ]]; then
    echo "Make fish your login shell:  chsh -s $(command -v fish)"
fi
echo "Done. Open a new kitty window. The audio tweak applies after logging out and back in."
