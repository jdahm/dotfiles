# Sync the current branch with Git Town, then open a PR against its parent
# branch. Arguments go to gh pr create, e.g. gpr --draft
function gpr --description "git town sync, then open a PR against the parent branch"
    set -l branch (git branch --show-current)
    set -l parent (git config git-town-branch.$branch.parent)
    or begin
        echo "gpr: $branch has no Git Town parent" >&2
        return 1
    end
    git town sync; and gh pr create --base $parent $argv
end
