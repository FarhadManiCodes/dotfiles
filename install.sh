#!/bin/bash
# Updated install.sh for XDG-compliant zsh setup
# provide default values for environment variable if not defined
: "${XDG_CONFIG_HOME:=${HOME}/.config}"
: "${DOTFILES:=${HOME}/dotfiles}"
: "${XDG_DATA_HOME:=${HOME}/.local/share}"

# Symlink every file matching one or more globs into a directory (created if
# missing). The destination is the last argument. A glob with no matches
# stays literal, hence the existence check.
link_glob() {
  local dest=${*: -1}
  mkdir -p "$dest"
  for file in "${@:1:$#-1}"; do
    [ -e "$file" ] || continue
    ln -sf "$file" "$dest/"
  done
}

echo "🚀 Installing dotfiles..."

# =========== vim ===============
echo "Setting up Vim..."

# Bootstrap ~/.vimrc to redirect vim to the XDG config location
cat >"${HOME}/.vimrc" <<'VIMRC'
" XDG Base Directory Specification compliance
" This file sources the actual vimrc from ~/.config/vim/vimrc
let $MYVIMRC = expand('~/.config/vim/vimrc')
if filereadable($MYVIMRC)
    source $MYVIMRC
else
    echoerr "Could not find vimrc at ~/.config/vim/vimrc"
endif
VIMRC

# Symlink entire vim config directory. This is the first section to write into
# XDG_CONFIG_HOME, so create it here — on a genuinely fresh machine ~/.config
# does not exist yet and this symlink silently failed.
mkdir -p "${XDG_CONFIG_HOME}"
ln -snf "${DOTFILES}/vim" "${XDG_CONFIG_HOME}/vim"
echo "Vim configured"

# ============ zsh ==============================
echo "🐚 Setting up Zsh..."
mkdir -p "${HOME}/.config/zsh"
ln -sf "${DOTFILES}/zsh/.zshenv" "${HOME}/.zshenv"
ln -sf "${DOTFILES}/zsh/.zshrc" "${HOME}/.zshrc"

mkdir -p "${XDG_CONFIG_HOME}/zsh/functions"
ln -sf "${DOTFILES}/zsh/aliases" "${XDG_CONFIG_HOME}/zsh/aliases"
ln -sf "${DOTFILES}/zsh/helpers.zsh" "${XDG_CONFIG_HOME}/zsh/helpers.zsh"
ln -sf "${DOTFILES}/zsh/update-plugins.sh" "${XDG_CONFIG_HOME}/zsh/update-plugins.sh"

link_glob "${DOTFILES}/zsh/functions/"*.zsh "${XDG_CONFIG_HOME}/zsh/functions"

echo "Zsh configured"

# ============ tmux ==============================
echo "🖥️  Setting up Tmux..."
mkdir -p "$XDG_CONFIG_HOME/tmux"
ln -sf "${DOTFILES}/tmux/tmux.conf" "${XDG_CONFIG_HOME}/tmux/tmux.conf"
link_glob "${DOTFILES}/tmux/layouts/"*.sh "${XDG_CONFIG_HOME}/tmux/layouts"
link_glob "${DOTFILES}/tmux/themes/"*.conf "${XDG_CONFIG_HOME}/tmux/themes"
echo "✅ Tmux configured"

# ============ nvim ==============================
echo "Setting up Neovim..."
git submodule update --init --recursive
rm -rf "${XDG_CONFIG_HOME}/nvim"
ln -snf "${DOTFILES}/nvim" "${XDG_CONFIG_HOME}/nvim"
echo "Neovim configured"

# ============ ipython ==============================
# IPYTHONDIR is set to ~/.config/ipython in zsh/.zshenv, so the profile lives
# here rather than in ~/.ipython. history.sqlite is deliberately not tracked --
# it is state, and it is the only other thing in the profile.
echo "🐍 Setting up ipython..."
mkdir -p "${XDG_CONFIG_HOME}/ipython/profile_default/startup"
ln -sf "${DOTFILES}/ipython/profile_default/ipython_config.py" \
  "${XDG_CONFIG_HOME}/ipython/profile_default/ipython_config.py"
link_glob "${DOTFILES}"/ipython/profile_default/startup/*.py "${XDG_CONFIG_HOME}/ipython/profile_default/startup"
echo "✅ ipython configured"

# ============ single-file app configs ==============================
# Everything below has one file (or a small fixed set) at the same relative
# path in the repo and under XDG_CONFIG_HOME — nothing here needs anything
# beyond mkdir + ln, so it is a data list instead of one stanza per app.
# Apps that need extra logic (a template, a glob, a non-default target) keep
# their own section below this loop.
echo "Setting up single-file app configs..."
simple_configs=(
  ptpython/config.py
  niri/config.kdl
  environment.d/defaults.conf
  environment.d/wayland.conf
  paru/paru.conf
  # NOTE: /etc/pam.d/swaylock (fingerprint + password unlock) is root-owned
  # and installed separately by install-root.sh.
  swaylock/config
  glow/glow.yml
  mpv/mpv.conf
  yt-dlp/config
  cmus/rc
  direnv/direnvrc
  uv/uv.toml
  gh/config.yml
  mako/config
  wireplumber/wireplumber.conf.d/51-mic-suspend.conf
  vifm/vifmrc
  vifm/colors/catppuccin-mocha.vifm
  vifm/colors/zenburn-rich.vifm
  tridactyl/tridactylrc
  fuzzel/fuzzel.ini
  bat/config
  starship.toml
  foot/foot.ini
  shpool/config.toml
  git/config
  git/ignore
  lazygit/config.yml
  sioyek/prefs_user.config
  sioyek/keys_user.config
  clangd/config.yaml
  spotify-player/theme.toml
  ccache/ccache.conf
  # GTK appearance is not configured here: the xdg-desktop-portal Settings
  # interface overrides gtk-{3,4}.0/settings.ini for every key it serves
  # (font-name, gtk-theme, icon-theme, cursor-theme). Use dconf instead.
  wob/wob.ini
  wob/playback.ini
  latexmk/latexmkrc
  mimeapps.list
  papis/config
)
for rel in "${simple_configs[@]}"; do
  mkdir -p "${XDG_CONFIG_HOME}/$(dirname "$rel")"
  ln -sf "${DOTFILES}/${rel}" "${XDG_CONFIG_HOME}/${rel}"
  echo "  $rel"
done
echo "Single-file app configs installed"

# htop saves interactive choices, including sort order, to htoprc. Seed a
# private live copy once so routine changes do not modify the tracked template.
# Migrate only links to this template; preserve their current contents and
# leave independent live configs (including links elsewhere) alone.
htop_dest="${XDG_CONFIG_HOME}/htop/htoprc"
if [[ ! -e "$htop_dest" && ! -L "$htop_dest" ]]; then
  mkdir -p "${XDG_CONFIG_HOME}/htop"
  install -m 600 "${DOTFILES}/htop/htoprc" "$htop_dest"
  echo "Created htop/htoprc from template"
elif [[ -L "$htop_dest" && "$htop_dest" -ef "${DOTFILES}/htop/htoprc" ]]; then
  htop_tmp=$(mktemp "${XDG_CONFIG_HOME}/htop/.htoprc.XXXXXX") || exit 1
  if install -m 600 "$htop_dest" "$htop_tmp" && mv -fT "$htop_tmp" "$htop_dest"; then
    echo "Migrated htop/htoprc to a private copy"
  else
    rm -f -- "$htop_tmp"
    exit 1
  fi
fi

# nvtop saves setup changes back to interface.ini. Seed a private copy once;
# keep any existing live preferences, including links to other targets.
nvtop_dest="${XDG_CONFIG_HOME}/nvtop/interface.ini"
if [[ ! -e "$nvtop_dest" && ! -L "$nvtop_dest" ]]; then
  mkdir -p "${XDG_CONFIG_HOME}/nvtop"
  install -m 600 "${DOTFILES}/nvtop/interface.ini" "$nvtop_dest"
  echo "Created nvtop/interface.ini from template"
fi

# git/config.local is per-machine identity, never overwritten once created.
if [[ ! -f "${XDG_CONFIG_HOME}/git/config.local" ]]; then
  cat >"${XDG_CONFIG_HOME}/git/config.local" <<'GITLOCAL'
[user]
    name = Your Name
    email = you@example.com
GITLOCAL
  echo "Created git/config.local template -- fill in your name and email"
fi

# spotify-player/app.toml holds a per-machine client_id, never overwritten
# once created (unlike theme.toml above, which is a plain symlink).
if [[ ! -f "${XDG_CONFIG_HOME}/spotify-player/app.toml" ]]; then
  cp "${DOTFILES}/spotify-player/app.toml" "${XDG_CONFIG_HOME}/spotify-player/app.toml"
  echo "Created spotify-player/app.toml template -- fill in your client_id"
fi

# ============ pcmanfm-qt ==============================
echo "Setting up pcmanfm-qt..."
mkdir -p "${XDG_CONFIG_HOME}/pcmanfm-qt/default"
# pcmanfm-qt rewrites settings.conf when its options change, so it gets a
# private copy seeded once. An existing file or link is left alone.
pcmanfm_settings="${XDG_CONFIG_HOME}/pcmanfm-qt/default/settings.conf"
if [[ ! -e "$pcmanfm_settings" && ! -L "$pcmanfm_settings" ]]; then
  cp "${DOTFILES}/pcmanfm-qt/settings.conf" "$pcmanfm_settings"
  echo "Created pcmanfm-qt/settings.conf from template"
fi
ln -sf "${DOTFILES}/pcmanfm-qt/bookmarks.xml" "${XDG_CONFIG_HOME}/pcmanfm-qt/default/bookmarks.xml"
echo "pcmanfm-qt configured"

# ============ xdg user dirs ==============================
echo "Setting up XDG user dirs..."
ln -sf "${DOTFILES}/xdg/user-dirs.dirs" "${XDG_CONFIG_HOME}/user-dirs.dirs"

# Create the folders from our tracked definitions. xdg-user-dirs-update would
# replace the symlink above with a plain file when a listed folder is missing.
(
  # shellcheck source=xdg/user-dirs.dirs
  . "${DOTFILES}/xdg/user-dirs.dirs"
  for var in "${!XDG_@}"; do
    [[ $var == *_DIR ]] || continue
    mkdir -p "${!var}"
  done
)
echo "XDG user dirs configured"

# ============ desktop files ==============================
echo "Setting up desktop files..."
link_glob "${DOTFILES}/applications/"*.desktop "${HOME}/.local/share/applications"
update-desktop-database "${HOME}/.local/share/applications/"
echo "Desktop files configured"

# ============ firefox ==============================
echo "Setting up Firefox userChrome..."
FIREFOX_PROFILE=$(awk -F= '/^\[Install/{in_install=1} in_install && /^Default=/{print $2; in_install=0}' "${HOME}/.mozilla/firefox/profiles.ini" 2>/dev/null)
if [[ -n "$FIREFOX_PROFILE" ]]; then
  CHROME_DIR="${HOME}/.mozilla/firefox/${FIREFOX_PROFILE}/chrome"
  mkdir -p "$CHROME_DIR"
  ln -sf "${DOTFILES}/firefox/userChrome.css" "${CHROME_DIR}/userChrome.css"
  echo "Firefox userChrome configured (profile: ${FIREFOX_PROFILE})"
else
  echo "Firefox default profile not found, skipping (install Firefox and run install.sh again)"
fi

# =========== duckdb ===============
echo "Setting up DuckDB..."
ln -sf "${DOTFILES}/duckdb/.duckdbrc" "${HOME}/.duckdbrc"
echo "DuckDB configured"

# =========== npm ===============
# Global installs go to ~/.local, not /usr (which pacman owns).
ln -sf "${DOTFILES}/npm/.npmrc" "${HOME}/.npmrc"
echo "npm configured"

# =========== cargo ===============
echo "Setting up Cargo..."
mkdir -p "${CARGO_HOME:-${HOME}/.cargo}"
ln -sf "${DOTFILES}/cargo/config.toml" "${CARGO_HOME:-${HOME}/.cargo}/config.toml"
# sysup's `cargo install-update --all` rebuilds prek against its own Cargo.lock
# rather than newer dependencies. cargo-update keeps this in
# .install_config.toml, which Cargo's config.toml cannot hold.
if command -v cargo-install-update-config >/dev/null 2>&1; then
  cargo install-update-config --enforce-lock prek >/dev/null
fi
echo "Cargo configured"

# No font step: the fonts in use (FiraCode Nerd Font, JetBrains Mono) come from
# packages. This used to copy 15MB of unreferenced Inconsolata/MesloLGS without
# running fc-cache, so fontconfig never saw them anyway.

# ============ audio directory ==============================
mkdir -p "${HOME}/Audio/Recordings"

# ============ helper scripts ==============================
echo "🛠️  Installing helper scripts..."
# Scripts only: config-drift.d/, capture-ocr.d/ and vifm-pick.d/ are found by
# their scripts through their own realpath.
for f in "${DOTFILES}/bash/"*; do [ -f "$f" ] && link_glob "$f" "${HOME}/.local/bin"; done
# The custom sioyek build lives off PATH (sioyek/README.md). It finds its shaders
# and prefs.config through QCoreApplication::applicationDirPath(), which since
# Qt 6.12 does not resolve a symlink: a link in ~/.local/bin made it look there
# and render every page blank. So exec it through a wrapper; skipped if unbuilt.
# rm first: writing through an old symlink would overwrite the binary itself.
if [ -x "${XDG_DATA_HOME}/sioyek/sioyek" ]; then
  rm -f "${HOME}/.local/bin/sioyek"
  printf '#!/bin/sh\nexec "%s" "$@"\n' "${XDG_DATA_HOME}/sioyek/sioyek" >"${HOME}/.local/bin/sioyek"
  chmod +x "${HOME}/.local/bin/sioyek"
fi
# mic-notify, net-notify and power-notify are small C programs in one submodule,
# notifiers, like nvim (fetched by the `git submodule update` above); their
# services run the installed binaries. make builds all three before installing
# any, so a failed build installs none; a failed install can leave one missing.
notifiers_failed=0
if ! make -s -C "${DOTFILES}/notifiers" install; then
  notifiers_failed=1
  echo "⚠️  notifiers: build or install failed (see above); their services may fail" >&2
fi
echo "✅ Helper scripts installed"

# ============ ssh client config ===================================
# ~/.ssh must stay 0700 or ssh refuses to use it.
echo "🔑 Installing ssh config..."
mkdir -p "${HOME}/.ssh"
chmod 700 "${HOME}/.ssh"
ln -sf "${DOTFILES}/ssh/config" "${HOME}/.ssh/config"

# ============ podman (rootless containers) ========================
# Quadlet .container/.network files generate systemd user units at daemon-reload.
# No sudo anywhere: rootless podman is entirely user-scoped, which is the point.
echo "📦 Installing podman configs..."
mkdir -p "${XDG_CONFIG_HOME}/containers/systemd"
for conf in containers.conf storage.conf; do
  ln -sf "${DOTFILES}/containers/${conf}" "${XDG_CONFIG_HOME}/containers/${conf}"
done
link_glob "${DOTFILES}/containers/"*.container "${DOTFILES}/containers/"*.network "${XDG_CONFIG_HOME}/containers/systemd"

# ============ systemd user services ==============================
echo "⚙️  Installing systemd user services..."
# claude-burn-archive.service is linked but not enabled: a Claude Code
# SessionEnd hook starts it (see the unit's header).
link_glob "${DOTFILES}/systemd/user/"*.service "${DOTFILES}/systemd/user/"*.timer "${DOTFILES}/systemd/user/"*.socket "${HOME}/.config/systemd/user"
for d in "${DOTFILES}/systemd/user/"*.d; do link_glob "$d"/*.conf "${HOME}/.config/systemd/user/${d##*/}"; done
systemctl --user daemon-reload

# Enable explicitly rather than globbing (idempotent). A glob gets this wrong in
# two ways: `enable rclone@.service` fails because a template cannot be enabled,
# and the instances we actually mount are never enabled.
units_to_enable=(
  mic-notify.service
  net-notify.service
  power-notify.service
  swayidle.service
  # GNOME Keyring starts on demand; unlocking remains manual (no PAM hooks).
  gnome-keyring-daemon.socket
  # The package's wob units plus our overrides create wobpipe for this session
  # and start one persistent renderer on the first OSD update.
  wob.socket
  wob-playback.socket
  rclone@gdrive.service
  rclone@Dropbox.service
  # shpool is socket-activated: enabling the socket is enough, and avoids
  # keeping the daemon running until a client actually needs it.
  shpool.socket
  # The *user* podman socket, which docker-compose reaches via DOCKER_HOST
  # (see environment.d/defaults.conf). Without this a fresh install has
  # DOCKER_HOST pointing at a socket nothing ever creates, and compose fails
  # with no obvious cause. Never enable the system-wide podman.socket
  # instead — that one is root-owned.
  podman.socket
  # ssh-agent, so a passphrase-protected key is typed once an hour rather
  # than every push. Socket-activated: enabling the socket is enough, the
  # service starts on first use.
  ssh-agent.socket
)
failed_user_units=()
for unit in "${units_to_enable[@]}"; do
  if ! systemctl --user enable "$unit"; then
    failed_user_units+=("$unit")
    printf 'Could not enable user unit: %s\n' "$unit" >&2
  fi
done
if ((${#failed_user_units[@]} == 0)); then
  echo "✅ Systemd user services installed and enabled"
else
  echo "⚠️  Some user services could not be enabled; continuing installation" >&2
fi

# ---------------------------------------------------------------- agent skills ----
# User-scoped rather than project-scoped on purpose. These are machine procedures --
# wanted when the laptop misbehaved, or while working in some other repository, from
# whatever directory you happen to be in. Project scope would silently fail to load
# anywhere outside ~/dotfiles, with nothing to say it had not loaded.
#
# The symlink is what makes a branch switch visible: on a branch without the skill this
# dangles, and config-drift reports it. Project scope would leave no trace at all.
#
# Linked into BOTH trees during the Codex coexistence period. docs/codex-migration.md
# names ~/.agents/skills as the Codex-side discovery path and says to keep the Claude
# links while both are in use; installing only one half is how a skill ends up working
# in one agent and silently missing in the other.
for agent_dir in "${HOME}/.claude/skills" "${HOME}/.agents/skills"; do
  mkdir -p "$agent_dir"
  for skill in "${DOTFILES}"/skills/*/; do
    [ -d "$skill" ] || continue
    ln -sfn "${skill%/}" "${agent_dir}/$(basename "$skill")"
  done
done
echo "✅ Agent skills linked into ~/.claude/skills and ~/.agents/skills"

# Herdr goes last: it needs the network and a build of several minutes, and the rest of the
# setup must not wait for it or depend on it. The helper provisions the Zig version pinned by
# its release temporarily, verifies a staged Cargo build, then installs only the executable.
echo "🐑 Installing Herdr through Cargo..."
herdr_install_failed=0
herdr_interrupted=0
herdr_status=0
bash "${DOTFILES}/bash/herdr-cargo" --install || herdr_status=$?
if ((herdr_status == 130 || herdr_status == 143)); then # Ctrl-C or TERM: not a failure
  herdr_interrupted=1
  echo "⚠️  Herdr installation interrupted; see the summary below" >&2
elif ((herdr_status)); then
  herdr_install_failed=1
  echo "⚠️  Herdr installation failed; see the summary below" >&2
fi

echo ""
if ((${#failed_user_units[@]} == 0 && herdr_install_failed == 0 && notifiers_failed == 0)); then
  if ((herdr_interrupted)); then
    echo "⚠️  Dotfiles installation interrupted" >&2
  else
    echo "🎉 Dotfiles installation complete!"
  fi
else
  echo "⚠️  Dotfiles installation finished with failures" >&2
fi
echo ""
echo "Next steps:"
echo "  1. Install zsh plugins: ~/.config/zsh/update-plugins.sh"
echo "  2. Restart your terminal or run: source ~/.zshrc"
echo "  3. Install Vim plugins: vim +PlugInstall +qall"
echo "  4. Install tmux plugins: Prefix + I (inside a tmux session)"
# pg.service cannot start without this secret, and the only symptom is a failed unit.
# Only prompt when it is actually missing, so a re-run of install.sh stays quiet.
if command -v podman >/dev/null 2>&1 && ! podman secret exists pg_password 2>/dev/null; then
  echo "  5. Create the Postgres password (pg.service will not start without it):"
  echo "       podman secret create pg_password -      # type it, then Ctrl-D"
fi
echo ""
echo "🔐 System (root) configs are installed separately:"
echo "  sudo bash install-root.sh   - e.g. /etc/pam.d/swaylock (lock-screen auth)"

# Finish the remaining setup and guidance before returning the combined result.
if ((herdr_interrupted)); then
  echo 'Herdr installation interrupted; retry: herdr-cargo --install' >&2
elif ((herdr_install_failed)); then
  echo 'Herdr installation/update failed; retry: herdr-cargo --install' >&2
fi
if ((notifiers_failed)); then
  echo 'notifiers build/install failed; retry: make -C ~/dotfiles/notifiers install' >&2
fi
if ((${#failed_user_units[@]})); then
  printf 'User units not enabled:\n' >&2
  printf '  %s\n' "${failed_user_units[@]}" >&2
fi
if ((herdr_interrupted)); then
  exit "$herdr_status"
elif ((${#failed_user_units[@]} || herdr_install_failed || notifiers_failed)); then
  exit 1
fi
exit 0
