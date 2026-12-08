complete -c kns -f
complete -c kns -n __fish_is_first_arg \
    -a '(kubectl get namespaces -o name --request-timeout=5s 2>/dev/null | string replace namespace/ "")'
