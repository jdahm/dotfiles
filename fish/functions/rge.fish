# Search text with ripgrep as you type, pick matches in fzf, and open them in
# Helix at the match. An argument is the starting query, e.g. rge TODO
function rge --description "Live ripgrep search that opens the matches you pick in Helix"
    # fzf runs rg again on each keystroke. With an empty query, rg would list every line.
    set -l rg 'test -n {q} && rg --column --line-number --no-heading --color=always -- {q} || true'
    set -l picked (fzf --disabled --ansi --multi --query "$argv" --with-shell 'sh -c' \
        --bind "start:reload:$rg" \
        --bind "change:reload:sleep 0.1; $rg" \
        --delimiter : \
        --preview 'bat --color=always --highlight-line {2} {1}' \
        --preview-window '+{2}/2')
    or return

    # Each line is file:line:column:text, and Helix opens file:line:column
    set -l places
    for line in $picked
        set -l fields (string split -m 3 : -- $line)
        set -a places $fields[1]:$fields[2]:$fields[3]
    end
    hx $places
end
