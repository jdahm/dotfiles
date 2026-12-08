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

### Work machines

Turn on the work tools in `mise/config.work.toml`:

```sh
echo 'env = ["work"]' > ~/.config/mise/miserc.local.toml
mise bootstrap
```

For the work email in work repos, git needs two files:

```ini
# ~/.config/git/local
[includeIf "hasconfig:remote.*.url:git@github.com:your-org/**"]
	path = ~/.config/git/work
```

```ini
# ~/.config/git/work
[user]
	email = you@work.example
```

jj matches folders instead of remotes, so list each work repo and worktree:

```toml
# ~/.config/jj/conf.d/work.toml
--when.repositories = ["~/work-repo", "~/work-repo-review"]
[user]
email = "you@work.example"
```

## Where things come from

Everything is in `mise/config.toml`: the files to link, the tools, the macOS apps and the installs mise can't do itself. My rules for where a tool comes from:

1. If it updates itself (Claude Code, uv), use its own installer.
2. If the official install needs root, use mise when there's a build for the home folder (fish on Linux).
3. Everything else goes in mise. Its `rust` runs rustup, so `rustup update` still works.

Update with `mise upgrade`, `mise bootstrap packages upgrade` for the macOS apps, and `claude update`, `uv self update` and `uv tool upgrade --all` for the rest. Helix builds a pinned commit; change it in `helix/install.sh` and run `mise run install-helix` again.
New releases wait 3 days before mise installs them.

Tools I might want again are in `extra-tools.md`. Per-machine fish config goes in `~/.config/fish/local.fish`.
