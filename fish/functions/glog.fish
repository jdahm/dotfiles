# Browse commits in fzf with each one's diff in the preview. Enter shows the
# whole commit, Ctrl-Y copies its hash. Arguments go to git log, e.g. glog main..
function glog --description "Browse git commits with a diff preview"
    git log --oneline --color=always $argv \
        | fzf --ansi --no-sort --with-shell 'sh -c' \
            --preview 'git show --color=always {1} | delta --width=$FZF_PREVIEW_COLUMNS' \
            --bind 'enter:execute(git show {1})' \
            --bind 'ctrl-y:execute-silent(printf %s {1} | (pbcopy || wl-copy || xclip -selection clipboard) 2>/dev/null)+abort'
end
