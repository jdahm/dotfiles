# Switch the kubectl namespace for this shell only. The namespace is set in
# kctx's kubeconfig file, so if kctx hasn't run in this shell, kns first runs it
# with the current context. With no argument, pick one in fzf.
function kns --description "Switch the kubectl namespace in this shell only"
    if not set -q __kctx_file; or test "$KUBECONFIG" != "$__kctx_file"
        kctx (kubectl config current-context); or return
    end

    set -l ns $argv[1]
    if test -z "$ns"
        set ns (kubectl get namespaces -o name | string replace namespace/ '' | fzf --height 40% --reverse)
        or return
    end
    kubectl config set-context --current --namespace $ns >/dev/null
end
