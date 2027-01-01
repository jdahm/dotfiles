# dotfiles

My config for fish, git, Helix, Neovim, Zed, Ghostty and friends, on macOS and Linux.
[mise](https://mise.jdx.dev) links the files into place and installs everything.

## Setup

First install Homebrew on macOS, or `sudo apt install git curl build-essential`
on Debian/Ubuntu Linux.

These commands set up a personal machine with the committed tool versions.

```sh
curl -fsSL https://mise.run | sh
MISE_AUTO_ENV=true ~/.local/bin/mise bootstrap --locked --from https://github.com/jdahm/dotfiles.git --from-dir ~/dotfiles --config-dir mise --prompt-vars
```

It asks for your git name, email and signing key. Answer `agent` to
[sign with an SSH agent forwarded through Rex](docs/rex-ssh-agent.md), or
`none` to skip signing for now. To set a signing key later, run
`mise vars git_signing_key=~/.ssh/id_ed25519.pub` and `mise dot apply ~/.config/git/identity`.
Run `mise bootstrap --locked` again to reapply the full personal setup.
For the additional work tools, see [Work machines](#work-machines).

On macOS, the WireGuard app installs from the Mac App Store through `mas`; sign in
to the App Store first. Tunnel configurations and keys stay outside this repo.

On Linux, bootstrap installs [Rex Server](https://www.superlogical.com/rex/docs/linux/installation)
for your account and enables it at boot on systemd hosts. Connect from the Mac
with `ssh://user@host`. Run `mise run install-rex` to reapply its service setup.

Bootstrap links the Helix config files. To install Helix, run
`mise run install-helix` to build it from source.

### Optional WireGuard on Linux

If this machine needs a WireGuard tunnel, run `sudo apt install wireguard` on
Debian/Ubuntu. For other distributions, follow the
[WireGuard installation instructions](https://www.wireguard.com/install/).
Keep tunnel configurations and keys outside this repo.

### Neovim

Neovim is the default editor. Press `Space` and pause to see shortcuts in which-key.
Diagnostic messages appear on the current line after a pause. Press `Space D` to
read the full messages for the current line in a floating window.

- Bootstrap installs Neovim and links its config. The first launch installs
  plugins at the locked revisions.
- Install Tree-sitter parsers with `:TSInstall go rust python javascript typescript tsx`.
- Review plugin updates with `:PackUpdateAged` (seven-day minimum by default).
  Save the review buffer, restart Neovim, and run `:packupdate ++lockfile` to
  apply the new revisions. Run the same command after pulling lockfile changes.

### Pi

`mise bootstrap --locked` installs the Pi extensions from
`pi/package-lock.json` and installs the Claude Code and Codex ACP adapters.
Sign in locally with `claude auth login` and `codex login`, then start
`mise exec -- pi` and choose `/model acp/claude` or `/model acp/codex`.

Use `/spawn` for Interactive Shell, `/handoff <goal>` to prepare a prompt for a
fresh session, and `/btw <question>` for a side question in the terminal UI.

Run `mise run update-pi-extensions` to refresh the npm lockfile with a seven-day
minimum release age. Review the diff, then run
`mise exec -- npm --prefix ~/dotfiles/pi ci` to install the reviewed versions and
restart Pi.

### Home Macs

To install Calibre with the optional `home` profile, set `env = ["home"]` in
`~/.config/mise/miserc.local.toml` and run `mise bootstrap packages apply`.

### Work machines

1. Turn on the work tools in `mise/config.work.toml`:
   ```sh
   echo 'env = ["work"]' > ~/.config/mise/miserc.local.toml
   mise bootstrap
   ```
   The work tools have no committed lockfile, so use plain `mise bootstrap` with
   the work environment enabled.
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

After pulling on Linux ARM64, Linux x64, or Apple Silicon, choose the command for what you want to apply.

- Run `mise dot apply` for dotfiles only.
- Run `mise install --locked` to sync tools to the committed versions on a personal machine.
- Run `mise bootstrap --locked` to reapply the full personal setup, including host packages.
- Run `mise bootstrap` to reapply the full setup with the work environment enabled.

Run `mise lock --global --bump` to advance the tool versions. Review and commit
the public lockfiles and their dependency files in `mise/locks/`.
Use `mise self-update` for mise itself, `mise bootstrap packages upgrade` for the
macOS apps, and `claude update` for Claude Code. Helix builds a pinned commit. To
update it, change the commit in `helix/install.sh` and run `mise run install-helix`.
To update the Linux Rex server, run `curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh -s -- --user`.
New releases managed by mise wait 3 days before installation.

Tools I might want again are in `extra-tools.md`. Per-machine fish config goes in `~/.config/fish/local.fish`.
