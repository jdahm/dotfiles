# Notes for agents

My dotfiles for macOS and Linux. `mise/config.toml` is the source of truth: the
files to link (`[dotfiles]`), the tools (`[tools]`) and the installs mise can't
do itself (the `bootstrap` task). What only one OS needs goes in
`mise/config.macos.toml` or `mise/config.linux.toml`, without `os` filters:
`auto_env` in `mise/miserc.toml` loads the file for the current OS.

## This repo is public

Don't commit anything about my work: company or repo names, internal hosts, work
emails, model or provider setup. Work-only config lives in files on the machine
(see "Work machines" in the README). `mise/config.work.toml` is fine because it
only lists public tools.

## Where a new tool goes

Check in this order:

1. If it updates itself in the background, without being asked (Claude Code),
   use its own installer in the `bootstrap` task. A second manager would fight
   it. An update command you have to run, like `uv self update`, doesn't count:
   under mise it refuses or can be pointed at mise (`PI_SELF_UPDATE_COMMAND`).
2. If the official install needs root, use mise when there's a build that runs
   from the home folder (fish, in `config.linux.toml`).
   Otherwise it's a prerequisite in the README.
3. Everything else goes in `[tools]`. mise's `rust` runs rustup, so it counts.
4. macOS apps go in `[bootstrap.packages]` in `config.macos.toml`, as `brew-cask:`.
5. Only needed at work: `mise/config.work.toml`.

Use `"latest"`, never a pinned version. Projects pin in their own mise.toml.

## mise gotchas

- `mise bootstrap` runs packages, then dotfiles, then tools, then the `bootstrap`
  task. Something in `[tools]` can't need what the task installs. Within
  `[tools]`, mise installs uv before the `pypi:` tools that need it.
- `{{config_root}}` in this global config is `~`, not this folder. Use
  `~/dotfiles/...` in tasks.
- Casks from third-party taps need Ruby 3 for mise to read them, so they go in
  the `bootstrap` task instead (rexdiff).

## Checking a change

`mise install --dry-run`, `mise dot diff` and `mise bootstrap plan` show what
would change without changing it.

## Commit messages

Use Conventional Commits for commit subjects, such as
`chore(mise): lock tools for Linux and Apple Silicon`.

For signed commits or pushes from a Rex terminal, see
[Forward an SSH agent through Rex](docs/rex-ssh-agent.md).
