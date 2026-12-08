# List local branches as Git Town stacks: each branch indented under its
# parent, newest first by author date, with the age, author and subject of
# the last commit. Green branches have an upstream, yellow ones don't.
function lsbr --description "List local branches as Git Town stacks"
    set -l rows (git for-each-ref --sort=-authordate --color=always refs/heads/ \
        --format='%(refname:short)|%(HEAD) %(if)%(upstream)%(then)%(color:green)%(else)%(color:yellow)%(end)%(refname:short)%(color:reset)|%(color:green)%(authordate:relative)%(color:reset)|%(color:blue)%(authorname)%(color:reset)|%(contents:subject)')
    or return
    set -l names (string split -f1 '|' -- $rows)
    set -l parents
    for name in $names
        set -l parent (git config git-town-branch.$name.parent)
        set -a parents "$parent"
    end

    # Walk the stacks depth first. Start from the branches whose parent isn't
    # a local branch, like main. The stack holds "index depth" pairs, with the
    # newest branch on top so it prints first.
    set -l stack
    for i in (seq (count $names) -1 1)
        contains -- "$parents[$i]" $names; or set -a stack "$i 0"
    end
    while set -q stack[1]
        set -l i (string split -f1 ' ' $stack[-1])
        set -l depth (string split -f2 ' ' $stack[-1])
        set -e stack[-1]
        set -l row (string split -m1 '|' -- $rows[$i])[2]
        set -l indent (string repeat -n (math 2 x $depth) ' ')
        echo (string sub -l 2 -- $row)"$indent"(string sub -s 3 -- $row)
        for j in (seq (count $names) -1 1)
            test "$parents[$j]" = $names[$i]; and set -a stack "$j "(math $depth + 1)
        end
    end | column -t -s '|'
end
