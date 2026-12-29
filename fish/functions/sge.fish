# Search code with ast-grep, pick matches in fzf, and open them in Neovim.
# Takes the same arguments as `ast-grep run`, e.g. sge -p '$X.unwrap()' -l rust
function sge --description "Search code with ast-grep and open the matches you pick in Neovim"
    # One line per match: file, line, column and the match's first line, split by tabs.
    # ast-grep counts lines and columns from 0, Neovim quickfix entries from 1.
    set -l picked (ast-grep run --json=stream $argv \
        | jq -r '[.file, .range.start.line + 1, .range.start.column + 1, (.lines | split("\n")[0])] | @tsv' \
        | fzf --multi --delimiter \t --with-nth '{1}:{2}  {4}' \
            --preview 'bat --color=always --highlight-line {2} {1}' \
            --preview-window '+{2}/2')
    or return

    set -l places
    for line in $picked
        set -l fields (string split \t -- $line)
        set -a places "$fields[1]:$fields[2]:$fields[3]: $fields[4]"
    end
    nvim --cmd 'set errorformat=%f:%l:%c:%m' -q (printf '%s\n' $places | psub)
end
