# kitty + fish config

My terminal setup: kitty, fish and a minimal black-and-white starship prompt.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/Garry04/kitty-fish-config/main/install.sh | bash
```

Or clone it and run `./install.sh`. Anything it replaces is moved to
`~/.config-backup-<date>/` first, and your `fish_variables` and history are left alone.

It needs these (the installer tells you which ones are missing):
`kitty fish starship eza bat fzf` and the **JetBrains Mono Nerd Font**.

```bash
# Arch
sudo pacman -S kitty fish starship eza bat fzf ttf-jetbrains-mono-nerd
```

Then make fish your shell with `chsh -s $(which fish)` and open a new kitty window.

## What's in it

| | |
|---|---|
| `kitty/kitty.conf` | font, beam cursor with trail, padding, Ctrl+C copies when text is selected, Ctrl+F search, Ctrl+± zoom |
| `kitty/theme.conf` | grey palette |
| `kitty/search.py` | the Ctrl+F search kitten |
| `fish/config.fish` | starship with transient prompt, `eza` for `ls`, `bat` for `cat`; aliases are skipped if a tool isn't installed |
| `fish/conf.d/activspot_theme.fish` | grey syntax colours, red for errors |
| `fish/conf.d/select_keys.fish` | Ctrl+Shift+arrows select text on the command line |
| `fish/conf.d/ls_on_cd.fish` | lists the folder after every `cd` |
| `fish/functions/lss.fish` | `lss`: sizes of everything in the folder, biggest last |
| `fish/functions/psp.fish` | `psp`: fuzzy-pick processes to kill |
| `starship/starship.toml` | folder + arrow on the left; git, duration, time on the right |
