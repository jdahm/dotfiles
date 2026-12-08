# Pick your processes in fzf and kill them. Arguments go to kill, e.g. fkill -9
function fkill --description "Pick processes with fzf and kill them"
    set -l pids (ps -u $USER -o pid,pcpu,pmem,command \
        | fzf --multi --header-lines 1 \
        | string trim | string split -f 1 ' ')
    test -n "$pids"; and kill $argv $pids
end
