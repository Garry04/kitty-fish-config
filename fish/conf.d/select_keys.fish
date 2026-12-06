# Ctrl+Shift+arrows select on the command line (kitty.conf unmaps them
# so they reach fish): left/right a word at a time, up/down to the start /
# end of the command. Backspace/Delete remove the selection, Ctrl+C copies
# it, plain left/right drop it.
status is-interactive; or return

function __sel_extend --argument-names motion
    # keep extending a selection that's already going
    commandline --selection-start >/dev/null; or commandline -f begin-selection
    commandline -f $motion
end

function __sel_drop --argument-names motion
    commandline -f end-selection $motion
end

function __sel_delete --argument-names fallback
    if commandline --selection-start >/dev/null
        commandline -f kill-selection end-selection
    else if functions -q $fallback
        $fallback   # a plugin's function (autopair), not an input function
    else
        commandline -f $fallback
    end
end

function __sel_copy
    if commandline --selection-start >/dev/null
        fish_clipboard_copy
        commandline -f end-selection
    else
        commandline -f cancel-commandline
    end
end

# Bound at the first prompt, after every plugin: autopair.fish rebinds
# backspace/ctrl-h when fish_key_bindings is set, which overrode a plain
# bind here. Its _autopair_backspace stays the no-selection fallback.
function __sel_bind_keys --on-event fish_prompt
    functions -e __sel_bind_keys
    set -l bs backward-delete-char
    functions -q _autopair_backspace; and set bs _autopair_backspace
    bind ctrl-shift-left '__sel_extend backward-word'
    bind ctrl-shift-right '__sel_extend forward-word'
    bind ctrl-shift-up '__sel_extend beginning-of-buffer'
    bind ctrl-shift-down '__sel_extend end-of-buffer'
    bind left '__sel_drop backward-char'
    bind right '__sel_drop forward-char'
    bind backspace "__sel_delete $bs"
    bind ctrl-h "__sel_delete $bs"
    bind delete '__sel_delete delete-char'
    bind ctrl-c __sel_copy
end
