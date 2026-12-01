#!/bin/bash
# shellcheck disable=SC2154  # df_dir: set by config-drift, which sources this file
# User configs installed as links should retain their intended repo targets.
# Root copies, generated files and optional installs have separate rules. Two
# common failures:
#
#   - A branch switch removes a file the other branch has, leaving a dangling
#     link. That happened on 2026-09-03: ~/.ssh/config dangled and ssh quietly
#     fell back to AddKeysToAgent false.
#   - A program rewrites its config by writing a temp file and renaming it over
#     the original, which REPLACES the symlink with a regular file. The config
#     then silently stops being the repo's.
check_symlink_integrity() {
  hdr "Symlink integrity"
  declare -A dangling_seen=()
  local config_home=${XDG_CONFIG_HOME:-$HOME/.config}
  local -a candidates=(
    "$config_home"
    ~/.local/bin
    ~/.local/share/applications
    ~/.ssh
    ~/.claude/skills
    ~/.agents/skills
  )
  roots=()
  for root in "${candidates[@]}"; do
    [[ -d $root ]] && roots+=("$root")
  done
  # One traversal. The old decorative link count required a second traversal
  # and a readlink subprocess for every link, without adding a correctness check.
  if ((${#roots[@]})); then
    if dangling=$(find "${roots[@]}" -maxdepth 4 -xtype l 2>/dev/null); then
      while IFS= read -r link; do
        [[ -z $link ]] && continue
        warn "dangling symlink: ${link/#$HOME/\~}"
        dangling_seen["$link"]=1
      done <<<"$dangling"
    else
      warn "symlink scan incomplete — cannot confirm integrity"
    fi
  else
    skip "no installed config directories to scan"
  fi
  for link in ~/.zshrc ~/.zshenv ~/.duckdbrc ~/.npmrc \
    "${CARGO_HOME:-$HOME/.cargo}/config.toml"; do
    if [[ -L $link && ! -e $link ]]; then
      warn "dangling symlink: ${link/#$HOME/\~}"
      dangling_seen["$link"]=1
    fi
  done

  # Explicit installation mappings, kept in sync with install.sh. An arbitrary
  # tracked file is not necessarily installed. In particular, never treat docs,
  # generated state, root copies, local htop/nvtop/pcmanfm-qt settings or
  # Spotify's local app.toml as expected links.
  # -c core.fsmonitor=false: a read-only audit must not start a background daemon as
  # a side effect. Redundant while fsmonitor is off globally (git/config), and kept
  # so this holds whatever that file says later.
  if tracked=$(git -c core.fsmonitor=false -C "$df_dir" ls-files 2>/dev/null); then
    while IFS= read -r rel; do
      [[ -z $rel ]] && continue
      expected=$df_dir/$rel
      case $rel in
        zsh/.zshrc | zsh/.zshenv) livef=$HOME/${rel##*/} ;;
        duckdb/.duckdbrc) livef=$HOME/.duckdbrc ;;
        npm/.npmrc) livef=$HOME/.npmrc ;;
        cargo/config.toml) livef=${CARGO_HOME:-$HOME/.cargo}/config.toml ;;
        ssh/config) livef=$HOME/.ssh/config ;;
        nvim) livef=$config_home/nvim ;;
        vim/vimrc)
          livef=$config_home/vim
          expected=$df_dir/vim
          ;;
        zsh/functions/sysup/*.zsh)
          # Not individually symlinked: sysup.zsh resolves these itself via
          # ${0:A:h}, straight through its own symlink to the real checkout.
          continue
          ;;
        bash/config-drift.d/*.sh | bash/capture-ocr.d/* | bash/vifm-pick.d/*)
          # Not symlinked at all: config-drift, capture-ocr and vifm-pick find
          # their .d/ through their own realpath, and install.sh links only the
          # scripts in bash/.
          continue
          ;;
        bash/.*)
          # install.sh's bash/* glob skips hidden helper files.
          continue
          ;;
        bash/*) livef=$HOME/.local/bin/${rel#bash/} ;;
        applications/*.desktop) livef=$HOME/.local/share/applications/${rel##*/} ;;
        systemd/user/*) livef=$HOME/.config/$rel ;;
        pcmanfm-qt/bookmarks.xml)
          livef=$config_home/pcmanfm-qt/default/${rel##*/}
          ;;
        containers/*.container | containers/*.network)
          livef=$config_home/containers/systemd/${rel##*/}
          ;;
        xdg/user-dirs.dirs) livef=$config_home/user-dirs.dirs ;;
        skills/*/SKILL.md)
          # Linked into both agent trees during Codex coexistence (see
          # docs/codex-migration.md). Only the Claude side is asserted here --
          # checking one target per repo file is what this loop is shaped for,
          # and the ~/.agents/skills root above still catches a dangling link
          # there. Installing only one half is the failure this pair guards.
          expected=${expected%/SKILL.md}
          livef=$HOME/.claude/skills/${expected##*/}
          ;;
        firefox/userChrome.css)
          # Optional: same profile selection as install.sh; do not require Firefox
          # to have been launched. Ambiguous profiles cannot establish one target.
          profiles=$HOME/.mozilla/firefox/profiles.ini
          [[ -e $profiles ]] || continue
          if ! profile=$(awk -F= '/^\[Install/{in_install=1} in_install && /^Default=/{print $2; in_install=0}' "$profiles" 2>/dev/null); then
            warn "cannot read Firefox profile mapping — link not checked"
            continue
          fi
          [[ -n $profile ]] || continue
          if [[ $profile == *$'\n'* ]]; then
            warn "multiple Firefox default profiles — link mapping needs review"
            continue
          fi
          livef=$HOME/.mozilla/firefox/$profile/chrome/userChrome.css
          ;;
        zsh/aliases | zsh/helpers.zsh | zsh/update-plugins.sh | \
          zsh/functions/*.zsh | tmux/tmux.conf | tmux/layouts/*.sh | tmux/themes/*.conf | niri/config.kdl | \
          environment.d/defaults.conf | environment.d/wayland.conf | paru/paru.conf | swaylock/config | \
          glow/glow.yml | mpv/mpv.conf | yt-dlp/config | cmus/rc | direnv/direnvrc | uv/uv.toml | gh/config.yml | \
          mako/config | vifm/vifmrc | vifm/colors/catppuccin-mocha.vifm | \
          vifm/colors/zenburn-rich.vifm | tridactyl/tridactylrc | fuzzel/fuzzel.ini | bat/config | \
          starship.toml | foot/foot.ini | git/config | git/ignore | lazygit/config.yml | \
          shpool/config.toml | \
          sioyek/prefs_user.config | sioyek/keys_user.config | \
          clangd/config.yaml | spotify-player/theme.toml | ccache/ccache.conf | wob/wob.ini | wob/playback.ini | \
          latexmk/latexmkrc | mimeapps.list | papis/config | containers/containers.conf | \
          containers/storage.conf | wireplumber/wireplumber.conf.d/51-mic-suspend.conf | \
          ptpython/config.py | ipython/profile_default/ipython_config.py | \
          ipython/profile_default/startup/*.py)
          livef=$config_home/$rel
          ;;
        *) continue ;;
      esac
      if [[ ! -e $expected ]]; then
        warn "expected repo source unavailable: $rel"
      elif [[ -L $livef ]]; then
        if [[ ! -e $livef ]]; then
          [[ -n ${dangling_seen[$livef]:-} ]] || warn "dangling symlink: ${livef/#$HOME/\~}"
        elif [[ ! $livef -ef $expected ]]; then
          warn "wrong symlink target: ${livef/#$HOME/\~} (expected $rel)"
        fi
      elif [[ -e $livef ]]; then
        warn "detached (not a symlink): ${livef/#$HOME/\~}"
      else
        warn "missing expected symlink: ${livef/#$HOME/\~}"
      fi
    done <<<"$tracked"
  else
    warn "cannot list tracked files — expected links not checked"
  fi

  pass "expected config links match; no dangling links found in scanned paths"
}
