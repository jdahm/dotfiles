# Forward an SSH agent through Rex

On the machine that holds your keys, run `ssh-add -l` and check that the
fingerprint of the key you want appears. Then start `ragent HOST` for the default
Rex session, or `ragent HOST SESSION` for a named session. Leave that command
running while you work. The forward lets programs in that Rex session use the
agent without copying private keys to the server.

## Make signed commits and push

In a terminal in the same Rex session, run `ssh-add -l` and confirm that it
lists the expected fingerprint. Git hosts need the public key registered on
your account for SSH pushes. If you chose `agent` during dotfiles setup, Git
signs with the first key the agent lists. These commands select that mode
after setup.

```sh
mise vars git_signing_key=agent
mise dot apply ~/.config/git/identity
```

From the checkout, commit and push to the SSH remote you want to update.

```sh
git commit -m "docs(readme): clarify setup instructions"
git push origin main
```

Use `git remote -v` to check which host and port a remote uses. If Git reports
`Permission denied (publickey)` while the agent is working, check that the
account on that Git host has the public key for the fingerprint you saw.

## Recover a stale socket

If `ssh-add -l` cannot connect, confirm the forward is still running and try a
fresh terminal in the same Rex session. An older shell or an automation can
hold a socket path for a terminal that has already closed.

These fish commands find sockets owned by your user on a Linux Rex host and
test a candidate.

```fish
find /run/user/(id -u)/rex/agent -type s -user (id -u) -print
env SSH_AUTH_SOCK=/path/to/socket ssh-add -l
```

Once the candidate shows the expected fingerprint, set
`set -gx SSH_AUTH_SOCK /path/to/socket` in fish or
`export SSH_AUTH_SOCK=/path/to/socket` in Bash, then retry Git. Keep this
override in the current shell so new Rex terminals can use their own sockets.
