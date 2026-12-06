# Same PATH additions CachyOS's default fish config makes (this file replaces it)
fish_add_path -g ~/.local/bin ~/.cargo/bin
test -f ~/.fish_profile; and source ~/.fish_profile

if status is-interactive
    # No greeting
    set fish_greeting

    # Starship prompt (only if installed); past prompts collapse to the arrow + time
    if type -q starship; and test "$TERM" != "linux"
        function starship_transient_prompt_func
            starship module character
        end
        function starship_transient_rprompt_func
            starship module time
        end
        starship init fish | source
        enable_transience
    end

    # kitty doesn't clear the scrollback with plain `clear`
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar clear
    alias claer clear

    type -q bat; and alias cat "bat --theme=base16"
    type -q magick; and alias convert magick
    if type -q pacman
        alias pamcan pacman
        alias pac "sudo pacman -S"
        alias paci "pacman -Qi"
    end
    alias journal "journalctl -p 3 -xb"

    if type -q eza; and test "$TERM" != "linux"
        alias ls 'eza --icons'
        alias ll 'eza -l --icons --git'
        alias la 'eza -la --icons'
        alias lt 'eza --tree --level=2 --icons'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end
end
