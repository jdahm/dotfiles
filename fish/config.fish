# Homebrew is only used on macOS
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
end

# PATH is set outside the interactive block so scripts and fish -c get it too.
# --path changes PATH for this session only, instead of saving to the universal
# fish_user_paths, so removing a line here removes the folder from PATH.
# fish_add_path skips folders that don't exist.
fish_add_path --path $HOME/.local/bin $HOME/.cargo/bin $HOME/go/bin /usr/local/bin
if set -q HOMEBREW_PREFIX
    # libpq is keg-only, so its psql and pg_dump aren't linked into the brew prefix
    fish_add_path --path $HOMEBREW_PREFIX/opt/libpq/bin
end
if test (uname) = Darwin
    fish_add_path --path $HOME/Library/Application\ Support/JetBrains/Toolbox/scripts
end
# Tools from ~/.config/mise/config.toml. This goes last so mise's tools come first in PATH.
# Interactive shells put the real install folders on PATH and update them at each
# prompt, which skips the ~20 ms a shim adds to every call. Scripts and fish -c have
# no prompt, so they use the shims.
if command -qs mise
    if status is-interactive
        mise activate fish | source
    else
        mise activate fish --shims | source
    end
end

if command -qs hx
    set -gx EDITOR hx
    set -gx VISUAL hx
end

# ripgrep only reads a config file when this points to one
set -gx RIPGREP_CONFIG_PATH ~/.config/ripgrep/config

if status is-interactive
    set -g fish_color_command blue

    set -g fish_greeting

    if command -qs starship
        starship init fish | source
        # Collapse earlier prompts to a bare ❯ so scrollback stays readable
        function starship_transient_prompt_func
            set_color magenta
            echo -n '❯ '
            set_color normal
        end
        # Earlier prompts drop the right side
        function starship_transient_rprompt_func
        end
        enable_transience
    end

    if command -qs brew
        abbr --add brew-update mise bootstrap packages upgrade
    end

    if command -qs hx
        abbr --add --position command e hx
    end

    # Rust replacements: type the classic name, get the new tool
    if command -qs bat
        abbr --add cat bat --paging=never
        # Colored man pages
        set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
    end
    command -qs fd; and abbr --add f fd
    command -qs dust; and abbr --add du dust
    command -qs btm; and abbr --add top btm

    abbr --add k kubectl
    abbr --add kg kubectl get
    abbr --add kgp kubectl get pods
    abbr --add kd kubectl describe
    abbr --add kl kubectl logs -f
    abbr --add kctx kubie ctx
    abbr --add kns kubie ns

    abbr --add g git
    abbr --add gs git status -s
    abbr --add gd git diff
    abbr --add gc git commit
    abbr --add gsw git switch

    abbr --add uvr uv run

    if command -qs eza
        abbr --add l eza
        abbr --add ll eza -l --header --icons
        abbr --add la eza -la --header --icons
        abbr --add tree eza --tree
        abbr --add lsize eza -lah --sort=size --reverse
    end

    # cd works as usual, and jumps to a frequently used folder when the path doesn't exist
    if command -qs zoxide
        zoxide init fish --cmd cd | source
    end

    if command -qs direnv
        direnv hook fish | source
    end

    # Ctrl-T inserts files and Alt-C jumps to a folder, both picked in fzf. fd lists
    # them, so files in .gitignore are skipped like in rg. fzf also binds Ctrl-R,
    # but atuin below takes it back.
    if command -qs fzf
        set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
        set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
        set -gx FZF_CTRL_T_OPTS "--preview 'bat --color=always --style=numbers {}'"
        set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --exclude .git'
        fzf --fish | source
    end

    # Ctrl-R searches history with atuin. Up arrow stays fish's own prefix search.
    if command -qs atuin
        atuin init fish --disable-up-arrow | source
    end

    if test -f ~/.config/fish/local.fish
        source ~/.config/fish/local.fish
    end
end
