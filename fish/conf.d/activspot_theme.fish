# Fish syntax colours matched to the ActivSpot desktop (ShellTheme.qml):
# greys for everything, warnRed only for errors. Replaces fish 4.3's
# auto-generated fish_frozen_theme.fish (fish_config would rewrite that).
#   text #cccccc  bright #e6e6e6  subtext #a3a3a3  overlay #707070/#595959
#   surface #262626/#333333  red #e8555c

set -g fish_color_normal cccccc
set -g fish_color_command e6e6e6 --bold
set -g fish_color_keyword e6e6e6 --bold
set -g fish_color_param a3a3a3
set -g fish_color_option c2c2c2
set -g fish_color_quote 8a8a8a
set -g fish_color_escape c2c2c2
set -g fish_color_redirection 707070
set -g fish_color_operator 707070
set -g fish_color_end 707070
set -g fish_color_comment 595959 --italics
set -g fish_color_autosuggestion 4a4a4a
set -g fish_color_error e8555c
set -g fish_color_valid_path --underline
set -g fish_color_cancel 595959
set -g fish_color_history_current --bold
set -g fish_color_search_match --background=333333
set -g fish_color_selection --background=333333
set -g fish_color_status e8555c
set -g fish_color_cwd cccccc
set -g fish_color_cwd_root e8555c
set -g fish_color_user cccccc
set -g fish_color_host cccccc
set -g fish_color_host_remote ff9f43

set -g fish_pager_color_prefix e6e6e6 --bold
set -g fish_pager_color_completion a3a3a3
set -g fish_pager_color_description 595959
set -g fish_pager_color_progress 707070
set -g fish_pager_color_selected_background --background=262626
set -g fish_pager_color_selected_prefix e6e6e6 --bold
set -g fish_pager_color_selected_completion cccccc
