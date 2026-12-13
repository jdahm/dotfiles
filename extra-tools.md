# Extra tools

Tools I've used or wanted at some point but don't install by default.
Install one with the command next to it. `mise use -g` adds the tool to
`[tools]` in `mise/config.toml`, because `~/.config/mise` is this repo's `mise`
folder. The `brew install` ones aren't in mise's registry.

## Terminal tools

| Tool | What it does | Install |
|---|---|---|
| procs | Modern replacement for `ps` | `brew install procs` |
| viddy | Modern `watch` | `mise use -g viddy` |
| trash | Move files to the macOS Trash instead of deleting them | `brew install trash` |
| align | Line up text in columns | `brew install align` |
| grc | Colorize log files and command output | `brew install grc` |
| gron | Make JSON greppable | `mise use -g gron` |
| urlview | Pick a URL out of text and open it | `brew install urlview` |
| ansifilter | Strip ANSI codes or convert them to HTML, LaTeX, RTF | `brew install ansifilter` |
| numbat | Calculator language with units | `mise use -g numbat` |
| pwgen | Password generator | `brew install pwgen` |
| wget | Download files | `brew install wget` |
| coreutils | GNU `ls`, `date`, `sort` and friends, as `gls`, `gdate`, … | `brew install coreutils` |
| gnu-sed | GNU `sed`, as `gsed` | `brew install gnu-sed` |

## Charm tools

| Tool | What it does | Install |
|---|---|---|
| gum | Prompts, spinners and menus for shell scripts | `mise use -g gum` |
| vhs | Record terminal sessions as GIFs from a script | `mise use -g vhs` |
| wishlist | One menu for all your SSH hosts | `brew install wishlist` |

## Shells and prompts

| Tool | What it does | Install |
|---|---|---|
| nushell | Shell built around structured data | `mise use -g nushell` |

## HTTP

| Tool | What it does | Install |
|---|---|---|
| httpie | Friendlier `curl` (`http`, `https`) | `brew install httpie` |
| hey | HTTP load generator, `ab` replacement | `brew install hey` |

## Development

| Tool | What it does | Install |
|---|---|---|
| llvm | Clang, clangd, clang-format, LLDB | `brew install llvm` |
| lld | LLVM's fast linker | `brew install lld` |
| buf | Lint, format and generate code from Protocol Buffers | `mise use -g buf` |
| protobuf | `protoc` compiler | `mise use -g protoc` |
| dockerfmt | Dockerfile formatter | `brew install dockerfmt` |
| git-crypt | Transparently encrypt files in a git repo | `brew install git-crypt` |
| sem-cli | Semantic diffs and blame at the function level | `brew install sem-cli` |
| jsonnet | Templating language for JSON | `brew install jsonnet` |
| graphviz | Render graphs from `.dot` files | `brew install graphviz` |
| imagemagick | Convert and edit images from the command line | `brew install imagemagick` |
| hugo | Static site generator | `mise use -g hugo` |
| supabase | Supabase CLI | `mise use -g supabase` |
| ollama | Run LLMs locally | `mise use -g ollama` |

## Kubernetes

| Tool | What it does | Install |
|---|---|---|
| minikube | Local Kubernetes cluster in a VM | `mise use -g minikube` |
| kind | Local Kubernetes cluster in Docker | `mise use -g kind` |

## Fun

| Tool | What it does | Install |
|---|---|---|
| circumflex | Hacker News in the terminal (`clx`) | `brew install circumflex` |
| ddgr | DuckDuckGo from the terminal | `brew install ddgr` |
| chafa | Show images in the terminal | `brew install chafa` |

## Apps

| App | Install |
|---|---|
| Monaspace fonts (Argon, Neon, Xenon, Radon, Krypton) | `brew install --cask font-monaspace` |
| ChatGPT | `brew install --cask chatgpt` |
| Tailscale | `brew install --cask tailscale-app` |
| Colemak-DH keyboard layout | `brew install --cask colemak-dh` |
| QMK Toolbox | `brew install --cask qmk-toolbox` |
| Raspberry Pi Imager | `brew install --cask raspberry-pi-imager` |
| Steam | `brew install --cask steam` |
