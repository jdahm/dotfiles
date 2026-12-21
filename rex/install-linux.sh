#!/bin/sh
# Install the Linux Rex server for this account, without sudo. The upstream
# installer handles architecture, libc, checksums, helpers and systemd setup.
set -eu

if [ -x "$HOME/.local/bin/rex" ]; then
    rex_bin="$HOME/.local/bin/rex"
elif command -v rex >/dev/null 2>&1; then
    rex_bin=$(command -v rex)
else
    installer=$(mktemp)
    trap 'rm -f "$installer"' EXIT HUP INT TERM
    curl -fsSL https://pkgs.superlogical.com/rex/install.sh -o "$installer"
    sh "$installer" --user
    exit 0
fi

# Reapply the service setup if it is missing; an existing server is preserved.
if [ -d /run/systemd/system ]; then
    "$rex_bin" server install
else
    printf '%s\n' "Rex is installed. Without systemd, start it with: $rex_bin server start"
fi
