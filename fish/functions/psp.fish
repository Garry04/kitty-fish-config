function psp --description 'fuzzy-pick processes and kill them (psp [SIGNAL], default TERM)'
    set -l sig TERM
    set -q argv[1]; and set sig (string upper -- $argv[1])

    set -l pids (ps -eo pid,user,%cpu,%mem,etime,args --sort=-%cpu \
        | fzf --multi --exact --header-lines=1 --reverse \
            --prompt "kill -$sig > " \
            --header 'tab: select multiple   enter: kill' \
            --preview 'ps -o pid,ppid,user,stat,lstart,rss -p {1}; echo; pstree -aps {1} 2>/dev/null | head -40' \
            --preview-window=down,45%,wrap \
        | awk '{print $1}')
    test -n "$pids"; or return 0

    kill -s $sig $pids; or return 1

    # a plain TERM can be ignored -- report anything that survived and offer KILL
    test $sig = TERM; or return 0
    sleep 0.5
    set -l alive
    for pid in $pids
        kill -0 $pid 2>/dev/null; and set -a alive $pid
    end
    test -n "$alive"; or return 0

    ps -o pid,args -p (string join , $alive)
    read -l -P 'still running, force kill? [y/N] ' reply
    string match -qi y -- $reply; and kill -s KILL $alive
end
