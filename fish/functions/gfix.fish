# Commit the staged changes as a fixup of an earlier commit on this branch,
# picked in fzf, and squash it in. The branches stacked on this one still have
# the old commit, so run git town sync --stack afterwards.
function gfix --description "Fix up an earlier commit on this branch with the staged changes"
    if git diff --cached --quiet
        echo "gfix: nothing staged" >&2
        return 1
    end
    set -l branch (git branch --show-current)
    set -l parent (git config git-town-branch.$branch.parent)
    or begin
        echo "gfix: $branch has no Git Town parent" >&2
        return 1
    end

    # Only this branch's own commits, newest first
    set -l commit (git log --oneline --color=always $parent..HEAD \
        | fzf --ansi --no-sort --with-shell 'sh -c' \
            --preview 'git show --color=always {1} | delta --width=$FZF_PREVIEW_COLUMNS' \
        | string split -f 1 ' ')
    test -n "$commit"; or return

    # Rebase from just before that commit, so nothing else on the branch moves.
    # --autostash sets aside changes that aren't staged.
    git commit --fixup=$commit
    and git rebase --autosquash --autostash $commit~
end
