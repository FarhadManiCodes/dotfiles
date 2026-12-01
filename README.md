# Dotfiles

Personal dotfiles for **Arch Linux + Niri (Wayland)** — data engineering / scientific computing setup.

Most user configs are symlinked from this repo via `install.sh` so changes here
immediately take effect. htop and nvtop are copied once because they save
interactive preferences. System-level files are installed via `install-root.sh`.

Agent guidance: [AGENTS.md](AGENTS.md), with scoped instructions for
[Niri](niri/AGENTS.md) and [Neovim](nvim/AGENTS.md). Detailed references live in
[architecture](docs/architecture.md) and [system notes](docs/system-notes.md).
The [Codex migration notes](docs/codex-migration.md) explain coexistence with the
retained Claude configuration and the separate user-wide skill setup.

## Stack

| Category | Tools |
|---|---|
| Shell | Zsh + Starship + Zoxide + Direnv |
| Editor | Neovim (primary) · Vim (lightweight editing) |
| Terminal | Foot |
| Compositor | Niri |
| Multiplexer | Tmux |
| Browser | Firefox (userChrome) + Tridactyl |
| File Manager | vifm (TUI) · pcmanfm-qt (GUI) |
| Launcher | Fuzzel |
| Notifications | Mako |
| Lock screen | Swaylock |
| Status / OSD | wob |
| Git TUI | Lazygit |
| Python REPL | ptpython |
| Data | Polars · DuckDB (CLI + Python) · psql · sqlite3 |
| PDF / Reading | Sioyek · Papis |
| Video | mpv |
| Images | phototonic |
| Music | spotify-player · cmus |
| AUR Helper | paru |

## Installation

```bash
git clone --recurse-submodules git@github.com:FarhadManiCodes/dotfiles.git ~/dotfiles
cd ~/dotfiles
bash install.sh           # user-level: symlinks into ~/.config (no sudo)
sudo bash install-root.sh # system-level: root-owned files under /etc
```

User services are enabled individually. If an enable fails, `install.sh` preserves the diagnostic, continues the remaining setup, lists the failed units, and exits with status 1 instead of reporting success. Correct the reported issue and rerun the installer to retry.

`install.sh` also installs stable Herdr through Cargo using a temporary compatible
Zig compiler and the local fat-LTO recipe. A Herdr failure is reported after the
remaining setup and makes the installer fail. Inspect first with
`bash bash/herdr-cargo --check`; see [Herdr](docs/architecture/herdr.md).

> `--recurse-submodules` is required to pull the Neovim config.

The optional [isolated Niri session](niri/isolated-session.md) has a separate Ly entry
and a two-file installation procedure; startup and environment isolation are verified.

### After install

```bash
# Zsh plugins (cloned locally, not tracked)
~/.config/zsh/update-plugins.sh

# Restart shell
source ~/.zshrc

# Vim plugins
vim +PlugInstall +qall

# Tmux plugins — inside a tmux session:
# Prefix + I
```

### Fresh machine: Git identity

`install.sh` creates `~/.config/git/config.local` with a placeholder if it does not exist. Fill it in:

```ini
[user]
    name = Your Name
    email = you@example.com
```

## Architecture & Structure

```
dotfiles/
├── install.sh              # Symlinks user-level configs (no sudo)
├── install-root.sh         # Copies system-level configs to /etc
├── .gitignore
├── .claudeignore
├── .editorconfig           # shfmt's style; any shfmt parser or printer flag ignores it
├── .shellcheckrc           # ShellCheck settings: editors, manual runs, commit checks
├── ruff.toml               # ruff settings: editors, manual runs, commit checks
├── .pre-commit-config.yaml # prek's list of checks, run only through git-hooks/bootstrap
├── .git-blame-ignore-revs  # Layout-only commits git blame skips where blame.ignoreRevsFile is set
├── git-hooks/              # Commit checks, run by Git's hooks where installed or by hand
├── AGENTS.md               # Agent guardrails (CLAUDE.md imports this)
├── CLAUDE.md               # Thin Claude entry point → AGENTS.md
├── docs/                   # architecture.md, system-notes.md — detailed reference
│
├── nvim/                   # Neovim config (git submodule → FarhadManiCodes/nvim-config)
├── notifiers/              # mic-, net- and power-notify in C (git submodule → FarhadManiCodes/notifiers)
├── vim/                    # Vim config (lightweight editing)
│   ├── vimrc
│   └── config/             # basic, plugins, mappings, autocmds, languages
│
├── zsh/
│   ├── .zshrc / .zshenv
│   ├── aliases
│   ├── helpers.zsh
│   ├── functions/          # auto-loaded functions (fzf, cpp, pdf, search, etc.)
│   └── update-plugins.sh
│
├── tmux/
│   ├── tmux.conf
│   └── layouts/            # cpp_layout.sh
│
├── git/
│   ├── config              # aliases, delta, diff/merge settings (no user info)
│   └── ignore              # global gitignore
│
├── firefox/                # Firefox userChrome.css
├── tridactyl/              # Firefox vim bindings config
├── uv/                     # uv configuration
├── cargo/                  # CPU targeting for local Rust builds, installs and updates
├── pam/                    # PAM config for Swaylock (root-owned)
├── system-sleep/           # systemd sleep hooks (root-owned)
├── systemd/user/           # User systemd services
│
├── niri/config.kdl         # Window manager
├── foot/foot.ini
├── shpool/config.toml      # Desktop variables forwarded into new shell sessions
├── swaylock/config
├── mako/config
├── wireplumber/            # Audio session rules (idle mic closes after 1 s)
├── wob/wob.ini             # overlay bar (volume/brightness)
├── fuzzel/fuzzel.ini
├── environment.d/          # User-service environment: paths, locale, apps, Wayland
├── paru/paru.conf          # AUR helper config
├── lazygit/config.yml
├── ptpython/config.py
├── starship.toml
├── bat/config
├── htop/htoprc             # template copied once; live choices stay local
├── nvtop/interface.ini     # template copied once; live choices stay local
├── sioyek/                 # Sioyek PDF/EPUB reader config
├── papis/                  # Bibliography manager config
├── mpv/mpv.conf
├── yt-dlp/config
├── spotify-player/         # CLI Spotify client
├── cmus/rc                 # CLI music player
├── glow/glow.yml
├── gh/config.yml           # hosts.yml not tracked — contains auth tokens
├── direnv/direnvrc
├── clangd/config.yaml
├── ccache/ccache.conf
├── latexmk/latexmkrc
├── vifm/                   # vifm file manager config & colors
├── pcmanfm-qt/default/     # settings & bookmarks
├── mimeapps.list
├── xdg/user-dirs.dirs
├── bash/                   # Helper scripts linked to ~/.local/bin/
├── applications/           # Custom .desktop files linked to ~/.local/share/applications/
├── duckdb/.duckdbrc
└── npm/.npmrc              # global installs to ~/.local, not /usr
```

## What is not tracked

Everything here has to be recreated by hand on a rebuild. `docs/system-notes.md` carries the
same list with fuller reasoning; keep the two in step.

| Path | Reason |
|---|---|
| `~/.config/git/config.local` | Name + email |
| `~/.config/gh/hosts.yml` | Auth tokens |
| `~/.local/share/keyrings/` | Encrypted GNOME keyrings; preserve the password independently. See [keyring policy](docs/architecture/keyring.md). |
| `~/.config/rclone/rclone.conf` | OAuth tokens for the `gdrive` and `Dropbox` remotes |
| `pg_password` podman secret | Under podman's graphroot, `/var/lib/docker/secrets` — recreate with `podman secret create pg_password -`; `pg.service` will not start without it |
| `~/.cargo/bin/shpool` | Detachable shell-session daemon used by `keep`, `lg`, and Mod+A — recreate with `cargo install shpool` |
| `~/.cargo/bin/prek`, `~/.cargo/bin/jscpd` | Tools the commit checks need ([Git hooks](docs/architecture/git-hooks.md)) — recreate with `cargo install --locked prek jscpd`; `sysup` updates them once installed |
| `~/.cargo/bin/git-graph` | Draws `glol` — recreate with `cargo install git-graph`; `sysup` updates it once installed |
| `~/.cargo/bin/herdr` | Stable Cargo build — recreate with `herdr-cargo --install` (also called by `install.sh`); `sysup` updates it once installed |
| `gh` agent skill | User-scope skill from `cli/cli` — recreate with `gh skill install cli/cli gh --scope user` per agent (`--agent claude-code`, `codex`, `opencode`); `sysup` updates it once installed, and warns on every run until then |
| global `ctx7` npm package and its rule | Recreate with `npm install -g ctx7`, `ctx7 login`, then `ctx7 setup --cli --claude`, `--opencode` and `--codex` (`sysup` runs the same, then deletes the `find-docs` skill copies setup also writes, each once the rules it repeats are on disk); `sysup` updates them once installed |
| `~/.local/share/bgutil-pot` | Node token helper for yt-dlp — recreate with the matching plugin release; `sysup` maintains it once installed |
| `~/.local/share/backgrounds/` | Wallpaper image and the `current` link swaybg and swaylock read — copy the image back and recreate the link (`niri/README.md`) |
| `~/.config/zsh/plugins/` | Plugin repos — cloned by `update-plugins.sh` |
| `gtk-3.0/bookmarks` | Personal folder paths |


## Neovim submodule

The Neovim config lives at [FarhadManiCodes/nvim-config](https://github.com/FarhadManiCodes/nvim-config) and is included as a submodule at `nvim/`.

To update the nvim config pointer:

```bash
cd ~/dotfiles/nvim && git pull origin main
cd ~/dotfiles && git add nvim && git commit -m "chore(nvim): update submodule"
```

## TODOs

Open items that need a person — a browser, a decision, or root — are in
[`TODO.md`](TODO.md). Issues investigated and **accepted** (nothing to fix) are in
[`revisit.md`](revisit.md).
