#!/bin/sh
# Install rexdiff on macOS. mise can't do it from [bootstrap.packages], because
# reading a cask from a third-party tap needs Ruby 3.
# mise bootstrap runs this every time, so it stops early when rexdiff is there.
set -eu

[ "$(uname)" = Darwin ] || exit 0
brew list --cask rexdiff >/dev/null 2>&1 && exit 0

brew tap rednafi/rexdiff https://github.com/rednafi/rexdiff
# Homebrew won't load casks from a third-party tap until you trust them
brew trust --cask rednafi/rexdiff/rexdiff
brew install --cask rexdiff
rexdiff install
