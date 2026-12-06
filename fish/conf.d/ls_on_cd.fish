# List the new directory after every cd (and prevd/nextd/cd -).
# This used to be functions/cd.fish overriding `cd` with `builtin cd`, which
# skips fish's own cd wrapper -- that wrapper is what does `cd -` and keeps
# the dirprev history for prevd/nextd/cdh, so all of those were broken.
status is-interactive; or exit

function __ls_on_cd --on-variable PWD --description "list the new directory"
    status is-command-substitution; and return
    ls
end
