# Switch the kubectl context for this shell only. The context is copied into a
# kubeconfig file of this shell's own and KUBECONFIG points there, so other
# shells and ~/.kube/config keep their context. With no argument, pick one in fzf.
function kctx --description "Switch the kubectl context in this shell only"
    # The kubeconfig the first shell started with, which lists every context.
    # Empty means kubectl's default, ~/.kube/config. It's exported so a shell
    # started from this one reads the same contexts, not this shell's copy.
    set -q KCTX_SOURCE; or set -gx KCTX_SOURCE "$KUBECONFIG"

    set -l ctx $argv[1]
    if test -z "$ctx"
        set ctx (KUBECONFIG=$KCTX_SOURCE kubectl config get-contexts -o name | fzf --height 40% --reverse)
        or return
    end

    # Read the whole context before touching the file, so a typo in the name
    # leaves the current one in place
    set -l config (KUBECONFIG=$KCTX_SOURCE kubectl config view --minify --flatten --context $ctx | string collect)
    or return
    # mktemp makes the file readable by me only, which matters because
    # --flatten copies the credentials in
    set -q __kctx_file; or set -g __kctx_file (mktemp -t kctx)
    printf '%s\n' $config >$__kctx_file
    set -gx KUBECONFIG $__kctx_file
end

function __kctx_cleanup --on-event fish_exit
    set -q __kctx_file; and rm -f $__kctx_file
end
