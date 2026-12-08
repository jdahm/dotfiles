# dotfiles

My config for fish, git, Helix, Zed, Ghostty and friends, on macOS and Linux.
[mise](https://mise.jdx.dev) links the files into place and installs everything.

## Setup

First install Homebrew on macOS, or `apt install git curl build-essential` on Linux. Then:

```sh
curl -fsSL https://mise.run | sh
~/.local/bin/mise bootstrap --from https://github.com/jdahm/dotfiles.git --from-dir ~/dotfiles --config-dir mise --prompt-vars
```

It asks for your git name, email and signing key. Answer `none` for the key to skip signing for now, and turn it on later with `mise vars git_signing_key=~/.ssh/id_ed25519.pub`.
Run `mise bootstrap` again any time; it only does what's missing.
To build Helix, which takes a while, run `mise run install-helix`.

### Fish on Linux

Bash stays the login shell on Linux, since changing it needs root. Where you have sudo, make mise's fish the login shell. Run this in `fish`:

```fish
set fish (mise which fish | string replace -r '/github-fish-shell-fish-shell/[^/]+/' '/github-fish-shell-fish-shell/latest/')
echo $fish | sudo tee -a /etc/shells
sudo chsh -s $fish $USER
```

The path goes through mise's `latest` link, so it still works after `mise upgrade`. Without sudo, type `fish` after logging in.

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

`mise upgrade` for the tools, `mise bootstrap packages upgrade` for the macOS apps, and `claude update` for Claude Code. Helix builds a pinned commit; change it in `helix/install.sh` and run `mise run install-helix` again.
New releases wait 3 days before mise installs them.

Tools I might want again are in `extra-tools.md`. Per-machine fish config goes in `~/.config/fish/local.fish`.
