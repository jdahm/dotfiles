# dotfiles

My config for fish, git, Helix, Neovim, Zed, Ghostty and friends, on macOS and Linux.
[mise](https://mise.jdx.dev) links the files into place and installs everything.

## Setup

First install Homebrew on macOS, or `sudo apt install git curl build-essential wireguard`
on Debian/Ubuntu Linux. WireGuard needs a system package and kernel support on
Linux. On other distributions, install the package from [WireGuard’s instructions](https://www.wireguard.com/install/).
Then:

```sh
curl -fsSL https://mise.run | sh
MISE_AUTO_ENV=true ~/.local/bin/mise bootstrap --from https://github.com/jdahm/dotfiles.git --from-dir ~/dotfiles --config-dir mise --prompt-vars
```

It asks for your git name, email and signing key. Answer `agent` on a remote host to sign with the key in a forwarded SSH agent (start one from the Mac with `ragent HOST`), or `none` to skip signing for now and turn it on later with `mise vars git_signing_key=~/.ssh/id_ed25519.pub`.
Run `mise bootstrap` again any time; it only does what's missing.

On macOS, the WireGuard app installs from the Mac App Store through `mas`; sign in
to the App Store first. Tunnel configurations and keys stay outside this repo.

On Linux, bootstrap installs [Rex Server](https://www.superlogical.com/rex/docs/linux/installation)
for your account and enables it at boot on systemd hosts. Connect from the Mac
with `ssh://user@host`. Run `mise run install-rex` to reapply its service setup.

Helix is optional. Run `mise run install-helix` to build it from source and
link its config.

### Neovim

Neovim is the default editor. In fish, `rge` and `sge` open selected matches in
Neovim. Use `:cnext` and `:cprev` to jump between the matches.

On an existing setup, run `mise install neovim tree-sitter` and
`mise dot apply ~/.config/nvim/init.lua ~/.config/nvim/lua/pack-update-aged.lua ~/.config/nvim/nvim-pack-lock.json`.
Open `nvim` from the project directory in a shell with mise active. Neovim
installs plugins at the locked revisions on first launch.

If Neovim already generated a local lockfile before it was tracked here,
back it up first, then rerun `mise dot apply --force ~/.config/nvim/nvim-pack-lock.json`
and run `:packupdate ++lockfile` to sync the installed plugins.

Run `:PackUpdateAged` to fetch updates and review the newest commit on each
plugin's branch whose Git committer date is at least seven days old.
Use `:PackUpdateAged 14` to set a different minimum age in days.
Write the review buffer to record the reviewed revisions in the lockfile.
Restart Neovim and run `:packupdate ++lockfile` to apply them. Test the updates
and commit `nvim/nvim-pack-lock.json`. On another machine, pull, restart Neovim,
and run `:packupdate ++lockfile` to sync the installed plugins.

Use `Space f` for files, `Space /` to search their contents, `Space b` for open
buffers, and `Space e` for the Oil file browser. In code, use `gd` for definitions,
`grr` for references, `K` for hover, `grn` for rename, `gra` for code actions,
`Space s` for document symbols, and `Space d` for diagnostics. Use `Ctrl-Space`
in insert mode to request completion and `Space =` to format the buffer.

Open a directory with `nvim .` or `Space e`. In Oil, press `Enter` to open an
entry and `-` to go up a directory. Edit filenames in the buffer and use `:w`
to apply your changes.

Pause after pressing `Space` to see the available shortcuts. Use `ys`, `cs`,
and `ds` to add, change, and delete surrounding quotes or brackets.
Press `gS` inside an argument list to split it across lines or join it back
into one line. Use `Space u` to browse undo history.

For Tree-sitter highlighting, run `:TSInstall go rust python javascript typescript tsx`
once from Neovim. Run `:TSUpdate` after updating the Tree-sitter plugin.
With the parsers installed, use `af` and `if` for a whole function or its body,
and `ac` and `ic` for a whole class or its body where supported. Use them in
Visual mode or after an operator, as in `yaf` to copy a function. Jump between
functions with `[m` and `]m`, and between classes with `[[` and `]]`.

Save your changes before running tests. Use `Space t n` for the test under the
cursor, `Space t f` for the current test file, and `Space t l` to repeat the last
test command. The output opens in a terminal split. Close it with `:close`.
For Go, the nearest test uses a `-run` filter within its package. File scope
runs the root package for a root-level test file, or the containing package
and its subpackages for a test file in a subdirectory.

Mise config files get key and task completion, diagnostics, and task
navigation from `mise lsp`.

Press `Space g r` to review the working tree or `Space g B` to pick a branch to
review. Use `Space g s`, then enter a SHA or Git ref to review a specific commit.
In the diff, use `i` to comment on a line or visual selection, `r` to mark a file
reviewed, and `C` to preview and copy feedback as Markdown. Paste it into the
agent's Rex pane.

### Work machines

1. Turn on the work tools in `mise/config.work.toml`:
   ```sh
   echo 'env = ["work"]' > ~/.config/mise/miserc.local.toml
   mise bootstrap
   ```
2. Make git use your work email in repos from your company's GitHub org. Create `~/.config/git/local`, with your org in place of `your-org`:
   ```ini
   [includeIf "hasconfig:remote.*.url:git@github.com:your-org/**"]
   	path = ~/.config/git/work
   ```
   Then create `~/.config/git/work` with your work email:
   ```ini
   [user]
   	email = you@work.example
   ```
3. Do the same for jj. It can't check remotes, so it goes by folder instead. Create `~/.config/jj/conf.d/work.toml` with your work repo folders and email, and add each new worktree folder to the list:
   ```toml
   --when.repositories = ["~/work-repo", "~/work-repo-review"]
   [user]
   email = "you@work.example"
   ```

These files stay on the machine and aren't part of this repo.

## Updating

`mise self-update` first, since `mise upgrade` doesn't update mise itself. Then `mise upgrade` for the tools, `mise bootstrap packages upgrade` for the macOS apps, and `claude update` for Claude Code. Helix builds a pinned commit; change it in `helix/install.sh` and run `mise run install-helix` again.
To update the Linux Rex server, run `curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh -s -- --user`.
New releases managed by mise wait 3 days before installation.

Tools I might want again are in `extra-tools.md`. Per-machine fish config goes in `~/.config/fish/local.fish`.
