# Forward my SSH agent to the terminals of a session on a Rex host, so git
# there can push and sign with the keys on this machine. It runs until you
# stop it. Leave out the session to use the host's default session, e.g.
# ragent devbox or ragent devbox main
function ragent --description "Forward my SSH agent to a session on a Rex host"
    if test (count $argv) -lt 1
        echo "usage: ragent HOST [SESSION]" >&2
        return 1
    end
    ssh-add -l >/dev/null
    or begin
        echo "ragent: the SSH agent here has no keys" >&2
        return 1
    end
    set -l session
    test -n "$argv[2]"; and set session -s $argv[2]
    rex -S $argv[1] forward ssh-agent $session
end
