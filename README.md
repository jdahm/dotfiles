# dotfiles

My config for fish, git, Helix, Zed, Ghostty and friends, on macOS and Linux.
[mise](https://mise.jdx.dev) links the files into place and installs the tools.

## Setup

On macOS, install [Homebrew](https://brew.sh) first.
On Linux, install git, curl and a C compiler (`apt install git curl build-essential`). After that nothing needs sudo; everything goes in your home folder.

```sh
curl -fsSL https://mise.run | sh
~/.local/bin/mise bootstrap --from https://github.com/jdahm/dotfiles.git --from-dir ~/dotfiles --config-dir mise --prompt-vars
```

This clones the repo to `~/dotfiles`, links `~/.config/mise` to `~/dotfiles/mise`, and then:

- on macOS, installs the Homebrew formulae and apps in `[bootstrap.packages]` and sets Rex's font and themes
- links the files in `[dotfiles]`, and on Linux adds a line to `~/.bashrc` that starts fish
- installs the tools in `[tools]`
- runs the `bootstrap` task, which installs Claude Code, uv and Harlequin

`--prompt-vars` asks for your git name, email and signing key. Answer `none` for the key to skip commit signing until you have one.
Run `mise bootstrap` again whenever the config changes. It's safe to repeat.

Then, by hand:

1. Build Helix with `helix/install.sh`.
2. Set up signing. If you skipped it, turn it on with `mise vars git_signing_key=~/.ssh/id_ed25519.pub` and `mise dot apply`. Then add the key to `~/.config/git/allowed_signers`:
   ```
   you@example.com namespaces="git" ssh-ed25519 AAAA…
   ```
3. On macOS, install rexdiff, which shows a coding agent's diff in a Rex pane. It's not in `[bootstrap.packages]` because mise needs Ruby 3 to read its tap.
   ```sh
   brew tap rednafi/rexdiff https://github.com/rednafi/rexdiff
   brew install --cask rexdiff && rexdiff install
   ```

### Work machines

Use the work email in work repos. `git/config` includes `~/.config/git/local` if it exists:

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

Add the work email to `~/.config/git/allowed_signers` too.

jj can't match on remotes, so list the work folders, worktrees included, in `~/.config/jj/conf.d/work.toml`:

```toml
--when.repositories = ["~/work-repo", "~/work-repo-review"]

[user]
email = "you@work.example"
```

For the work tools in `mise/config.work.toml`, put this in `~/.config/mise/miserc.local.toml` (git ignores it) and run `mise install`. Do it after the first bootstrap, since Ansible needs uv.

```toml
env = ["work"]
```

## Where tools come from

My rules, in order:

1. If a tool updates itself, use its own installer, so only one thing updates it.
2. If the official install needs root, use mise when there's a build that runs from your home folder, like fish on Linux. Otherwise it's a prerequisite.
3. If mise just drives the official installer, use mise. Its `rust` runs rustup.
4. Everything else goes in mise.

| Source | What | Update with |
|---|---|---|
| `mise/config.toml` | most tools, rust, and fish on Linux | `mise upgrade` |
| `mise/config.work.toml` | work tools, when turned on | `mise upgrade` |
| `bootstrap` task | Claude Code, uv | `claude update`, `uv self update` |
| uv, from the `bootstrap` task | Harlequin (mise would need uv before it exists) | `uv tool upgrade --all` |
| mise's installer | mise | `mise self-update` |
| `[bootstrap.packages]` in `mise/config.toml` | macOS apps and fonts, and Homebrew formulae like git, fish and libpq | `mise bootstrap packages upgrade` |
| `helix/install.sh` | Helix at a pinned commit | edit the commit, rerun |

New releases wait 3 days before mise installs them (`minimum_release_age`).
Tools I don't install but might want again are in `extra-tools.md`.

## Files

Each app has its own folder, and files keep the name they're linked as.

| Folder | Linked to |
|---|---|
| `fish/` | `~/.config/fish/` |
| `zsh/` | `~/.zprofile` |
| `git/` | `~/.config/git/` |
| `helix/` | `~/.config/helix/` |
| `mise/` | `~/.config/mise/` |
| `starship/` | `~/.config/starship.toml` |
| `atuin/` | `~/.config/atuin/config.toml` |
| `jj/` | `~/.config/jj/config.toml` (from a template) |
| `vim/`, `ideavim/` | `~/.vimrc`, `~/.ideavimrc` |
| `ghostty/` | `~/.config/ghostty/config` (macOS) |
| `zed/` | `~/.config/zed/` (macOS) |
| `gnupg/` | `~/.gnupg/gpg-agent.conf` (macOS) |
| `rex/` | `~/.config/rex/` (macOS) |

Per-machine fish config goes in `~/.config/fish/local.fish`.
