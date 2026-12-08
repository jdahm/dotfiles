# Contexts come from the kubeconfig kctx reads, not this shell's one-context copy
function __kctx_contexts
    set -q KCTX_SOURCE; and set -lx KUBECONFIG $KCTX_SOURCE
    kubectl config get-contexts -o name 2>/dev/null
end

complete -c kctx -f
complete -c kctx -n __fish_is_first_arg -a '(__kctx_contexts)'
