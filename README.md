# dotfiles

My config for fish, git, Helix, Neovim, Zed, Ghostty and friends, on macOS and Linux.
[mise](https://mise.jdx.dev) links the files into place and installs everything.

## Setup

First install Homebrew on macOS, or `sudo apt install git curl build-essential`
on Debian/Ubuntu Linux.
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

### Optional WireGuard on Linux

If this machine needs a WireGuard tunnel, run `sudo apt install wireguard` on
Debian/Ubuntu. For other distributions, follow the
[WireGuard installation instructions](https://www.wireguard.com/install/).
Keep tunnel configurations and keys outside this repo.

### Neovim

Neovim is the default editor. Press `Space` and pause to see shortcuts in which-key.
Diagnostic messages appear on the current line after a pause. Press `Space D` to
read the full messages for the current line in a floating window.

- Run `mise bootstrap` to install Neovim and link its config. The first launch
  installs plugins at the locked revisions.
- Install Tree-sitter parsers with `:TSInstall go rust python javascript typescript tsx`.
- Review plugin updates with `:PackUpdateAged` (seven-day minimum by default).
  Save the review buffer, restart Neovim, and run `:packupdate ++lockfile` to
  apply the new revisions. Run the same command after pulling lockfile changes.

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

After pulling, run `mise dot apply` to apply config changes and `mise install --locked`
to sync tools to the committed versions on Linux ARM64, Linux x64, or Apple Silicon.
Use `mise bootstrap` for work machines with additional tools.

Run `mise lock --global --bump` to advance the tool versions. Review and commit
the public lockfiles and their dependency files in `mise/locks/`.
Use `mise self-update` for mise itself, `mise bootstrap packages upgrade` for the
macOS apps, and `claude update` for Claude Code. Helix builds a pinned commit. To
update it, change the commit in `helix/install.sh` and run `mise run install-helix`.
To update the Linux Rex server, run `curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh -s -- --user`.
New releases managed by mise wait 3 days before installation.

Tools I might want again are in `extra-tools.md`. Per-machine fish config goes in `~/.config/fish/local.fish`.
