# sysclean - smart system and cache cleanup
#
# Usage:
#   sysclean        # Safe routine cleanup (keeps rollback packages & active caches)
#   sysclean --all  # Deep aggressive cleanup (wipes uv/ccache/web caches & old rollbacks)
#   sysclean -a     # Same as --all
#
#   sysclean -h     # Print usage
#
# Step 3 removes packages and is not gated by --all, so pacman is left to prompt.

sysclean() {
  # Checked before the shpool handoff: a typo must not start a cleanup, and
  # --all with something after it must not start a deep one.
  local all=false
  if (($# == 1)) && [[ $1 == (-h|--help) ]]; then
    print 'Usage: sysclean [-a|--all]'
    print '  no option  safe routine cleanup; keeps rollback packages and active caches'
    print '  -a, --all  deep cleanup; also wipes the uv, npm, ccache and browser caches and old rollbacks'
    return 0
  fi
  if (($# == 1)) && [[ $1 == (-a|--all) ]]; then
    all=true
  elif (($# != 0)); then
    # -r: an argument is shown as typed, not with its backslashes read as escapes.
    print -ru2 -- "sysclean: unknown option: $*"
    print -u2 'Usage: sysclean [-a|--all]'
    return 2
  fi

  [[ -n ${SHPOOL_SESSION_NAME:-} ]] || {
    _keep_self sysclean "$@"
    return
  }

  if [[ $all == true ]]; then
    echo "==> Running DEEP AGGRESSIVE system cleanup (--all)"
  else
    echo "==> Running SAFE routine system cleanup (use 'sysclean -a' for deep wipe)"
  fi

  # 1. Claude CLI old versions
  echo "==> 1. Claude CLI versions"
  if type _sysup_prune_claude_versions >/dev/null 2>&1; then
    _sysup_prune_claude_versions
  elif [[ -f ~/.config/zsh/functions/sysup.zsh ]]; then
    source ~/.config/zsh/functions/sysup.zsh && _sysup_prune_claude_versions
  fi
  # 2. Pacman / Paru download cache & partials
  echo "==> 2. Pacman / Paru download cache"
  # Clean partial downloads first so paccache/pacman don't fail on fd errors.
  #
  # (N) on each pattern, and an array rather than two words on an `rm` line:
  # zsh's NOMATCH aborts the whole command when *either* pattern has no match,
  # and the error escapes 2>/dev/null because globbing happens before the
  # redirection is applied. With 9 download-* files and no *.part -- the state
  # of this machine -- the bare form removed none of the nine. The directory is
  # 0755 root:root, so the glob itself needs no root; only the removal does.
  local -a partials=(/var/cache/pacman/pkg/download-*(N) /var/cache/pacman/pkg/*.part(N))
  if [[ -e /var/lib/pacman/db.lck || -L /var/lib/pacman/db.lck ]]; then
    echo "   Pacman lock exists — partial download cleanup skipped."
  elif ((${#partials})); then
    # Pacman also leaves private download-* staging directories on interruption.
    # Take the same exclusive lock as libalpm: a precheck alone races a new
    # transaction starting while sudo waits for authentication. Only remove our
    # own lock, after rm finishes (including errors and catchable signals).
    local partial_status=0
    sudo sh -c '
      lock=$1
      shift
      if ! (umask 077; set -C; : > "$lock") 2>/dev/null; then
        exit 75
      fi
      trap "rm -f -- \"\$lock\"" EXIT
      trap "exit 130" INT
      trap "exit 143" TERM
      rm -rf -- "$@"
    ' sysclean /var/lib/pacman/db.lck "${partials[@]}" || partial_status=$?
    case $partial_status in
      0) echo "   Removed ${#partials} partial download(s)." ;;
      75) echo "   Could not acquire pacman lock — partial download cleanup skipped." ;;
      *) echo "   !! Failed to remove partial downloads — check removal/sudo errors." ;;
    esac
  else
    echo "   No partial downloads to remove."
  fi

  if command -v paccache >/dev/null 2>&1; then
    if [[ "$all" == true ]]; then
      echo "   Keeping only 1 latest installed version of each package..."
      sudo paccache -rk1
      echo "   Removing all uninstalled package archives..."
      sudo paccache -ruk0
    else
      echo "   Keeping 2 latest versions of installed packages (for rollback safety)..."
      sudo paccache -rk2
      echo "   Keeping 1 version of uninstalled packages..."
      sudo paccache -ruk1
    fi
  else
    # Fallback if pacman-contrib is ever removed; paccache can keep N versions.
    if [[ "$all" == true ]]; then
      sudo pacman -Scc
    else
      sudo pacman -Sc
    fi
  fi

  # 3. Orphaned dependencies
  #
  # `pacman -Qtdq` means "installed as a dependency, no longer required" -- not
  # "unwanted". Removing the postgresql server put postgresql-libs, which owns
  # psql, on this list. Hence the prompt, and -Rs rather than -Rns (-n is
  # --nosave: it deletes config files instead of leaving .pacsave).
  echo "==> 3. Orphaned system packages"
  local -a orphans
  orphans=($(pacman -Qtdq 2>/dev/null))
  if ((${#orphans[@]})); then
    echo "   ${#orphans[@]} orphaned package(s): ${orphans[*]}"
    sudo pacman -Rs "${orphans[@]}"
  elif ! pacman -Qq >/dev/null 2>&1; then
    echo "   !! Unable to query installed packages; orphan check skipped."
  else
    echo "   No orphaned packages found."
  fi

  # 4. Python uv cache
  echo "==> 4. Python uv cache"
  if command -v uv >/dev/null 2>&1; then
    if [[ "$all" == true ]]; then
      echo "   Clearing entire uv wheel/download cache..."
      uv cache clean
    else
      echo "   Pruning dangling/unreferenced uv cache entries..."
      uv cache prune
    fi
  fi

  # 5. Node npm cache
  #
  # Only on --all. npm has no prune equivalent, so the one thing available here
  # is a full wipe -- which is a deep-clean action, not a routine one, and the
  # step above draws exactly that line for uv (prune vs clean) and ccache
  # (-c vs -C). Wiping it on every run also undoes itself: the bgutil helper
  # rebuild in `sysup` runs `npm ci`, which then re-downloads the lot.
  echo "==> 5. Node npm cache"
  if ! command -v npm >/dev/null 2>&1; then
    :
  elif [[ "$all" == true ]]; then
    if npm cache clean --force 2>/dev/null; then
      echo "   npm cache cleaned."
    else
      echo "   !! npm cache clean failed — cache left as it was."
    fi
  else
    echo "   Kept (full wipe only on --all; npm has no prune)."
  fi

  # 6. C/C++ compiler cache (ccache)
  echo "==> 6. C/C++ compiler cache (ccache)"
  if command -v ccache >/dev/null 2>&1; then
    if [[ "$all" == true ]]; then
      ccache -C && echo "   ccache completely cleared."
    else
      ccache -c && echo "   ccache trimmed to configured max size."
    fi
  fi

  # 7. Systemd Core Dumps & Journal Logs
  echo "==> 7. System logs & crash dumps"
  # (N) and an array for the same reason as step 2: bare /…/coredump/* aborts
  # on an empty directory, which is its normal state, and the old unconditional
  # echo then claimed the dumps had been cleared.
  local -a dumps=(/var/lib/systemd/coredump/*(N))
  if ((${#dumps})); then
    sudo rm -rf -- "${dumps[@]}"
    echo "   Removed ${#dumps} coredump(s)."
  else
    echo "   No coredumps to clear."
  fi
  # 2 months, not 2 weeks: the journal is ~24 MB and journald already caps
  # itself, so short retention destroys diagnostic history to reclaim nothing.
  if command -v journalctl >/dev/null 2>&1; then
    local vac
    if vac=$(sudo journalctl --vacuum-time=2months 2>&1); then
      echo "   Systemd journal logs older than 2 months cleaned."
    else
      echo "   !! journal vacuum failed: ${vac##*$'\n'}"
    fi
  fi

  # 8. Claude Code orphaned file-history (undo snapshots for deleted sessions)
  echo "==> 8. Claude Code orphaned file-history"
  local claude_hist="$HOME/.claude/file-history"
  local claude_proj="$HOME/.claude/projects"
  if [[ -d "$claude_hist" && -d "$claude_proj" ]]; then
    local -A _live
    local f
    for f in "$claude_proj"/**/*.jsonl(N); do
      _live[${f:t:r}]=1
    done
    # No sessions found means the probe failed, not that every snapshot is
    # orphaned. Without this the loop below deletes the whole undo history in
    # one go -- and the layout it depends on (one <session-uuid>.jsonl per
    # file-history/<session-uuid>/) belongs to Claude Code, which is free to
    # change it. Refusing to act on an empty answer is the same rule the rest
    # of this repo's probes follow.
    if ((${#_live} == 0)); then
      echo "   !! no sessions found under ${claude_proj/#$HOME/~} — not pruning"
    else
      local d removed=0
      for d in "$claude_hist"/*(N/); do
        [[ -z ${_live[${d:t}]} ]] && rm -rf -- "$d" && ((removed++))
      done
      echo "   Removed $removed orphaned file-history dir(s)."
    fi
  else
    echo "   No Claude file-history to check."
  fi

  # 9. Browser web caches (only on --all)
  if [[ "$all" == true ]]; then
    echo "==> 9. Browser web content cache"
    # (N) again: this one works today only because both profiles happen to have
    # a cache2/, and would abort the removal for both if either did not.
    local -a ffcache=(~/.cache/mozilla/firefox/*/cache2/*(N))
    if ((${#ffcache})); then
      rm -rf -- "${ffcache[@]}"
      echo "   Firefox web asset cache cleared (${#ffcache} entries)."
    else
      echo "   No Firefox web asset cache to clear."
    fi
  fi

  # 10. NVMe health -- the only step here that frees nothing
  echo "==> 10. NVMe health"
  _sysclean_nvme_health

  echo "==> sysclean done"
}

# Disk health, deliberately hosted by the cleanup function.
#
# It needs root: smartctl cannot open an NVMe controller as a normal user
# (verified -- "Smartctl open device: /dev/nvme0 failed: Permission denied"), so
# the plain user timer that TODO §1 first proposed could never have worked.
# sysclean already holds a sudo credential from step 2, and sysup does not
# reliably -- its only sudo is the fwupd refresh, which runs at most quarterly.
# smartd was rejected in August for the same reason it still is: it is built for
# polling several ATA disks, not one NVMe, and would be a daemon where a command
# will do.
#
# Not gated to an interval, unlike the fwupd and mirrorlist checks. Those cost a
# network fetch or a root write, so skipping most runs is worth machinery; this
# costs milliseconds under a credential already granted, and a disk can go from
# healthy to failing well inside a quarter.
#
# `-H` alone is not enough, which is the one place this departs from TODO §1.
# It reports the drive's own pass/fail flag, and that flag is derived from
# critical_warning -- by the time it trips, the drive is already in trouble. The
# fields that move first come from the same log for free: wear, spare capacity
# against the vendor's own threshold, and media errors.
_sysclean_nvme_health() {
  command -v smartctl >/dev/null 2>&1 || {
    echo "   smartmontools not installed — skipping"
    return 0
  }
  command -v jq >/dev/null 2>&1 || {
    echo "   jq not installed — skipping"
    return 0
  }

  # Controller devices, not namespaces: /dev/nvme0, not /dev/nvme0n1. (N) so an
  # absent device skips rather than passing the glob through literally.
  local -a devs=(/dev/nvme[0-9](N))
  ((${#devs})) || {
    echo "   no NVMe controller found — skipping"
    return 0
  }

  local dev json k v rc failing f bad
  local -A h
  local -a problems
  for dev in $devs; do
    # smartctl's exit status is a bitmask (man smartctl, EXIT STATUS). Bits 0-2
    # mean it could not ask the drive (as does sudo's own 1) or a SMART read or
    # checksum failed; the higher bits report findings, DISK FAILING among them,
    # with the JSON still printed. 126-127 (sudo could not run) and 128+N (a
    # signal) come from the shell, not smartctl's bitmask.
    rc=0
    json=$(sudo smartctl -j -H -A "$dev" 2>/dev/null) || rc=$?
    failing=0
    ((rc < 126 && rc & 8)) && failing=1
    if ((rc >= 126 || rc & 7)) || [[ -z $json ]]; then
      _sysclean_nvme_unchecked "$dev" "$failing" "smartctl gave no usable report (exit $rc)"
      continue
    fi

    h=()
    while IFS='=' read -r k v; do h[$k]=$v; done < <(print -r -- "$json" | jq -r '
      .nvme_smart_health_information_log as $l | {
        passed:    .smart_status.passed,
        crit:      $l.critical_warning,
        spare:     $l.available_spare,
        spare_min: $l.available_spare_threshold,
        used:      $l.percentage_used,
        media:     $l.media_errors,
        temp:      $l.temperature,
        hours:     $l.power_on_hours
      } | to_entries[] | "\(.key)=\(.value)"')

    # Never let a missing or non-numeric field read as good news: an empty
    # answer here means the check did not run, not that the disk is fine.
    bad=0
    for f in crit spare spare_min used media temp hours; do
      [[ ${h[$f]} == <-> ]] || bad=1
    done
    [[ ${h[passed]} == (true|false) ]] || bad=1
    if ((bad)); then
      _sysclean_nvme_unchecked "$dev" "$failing" "smartctl output missing expected fields"
      continue
    fi

    problems=()
    [[ ${h[passed]} == true ]] || problems+=("SMART overall health self-assessment FAILED")
    # The JSON field is a decimal, so "0x${h[crit]}" mislabelled it: a
    # critical_warning of 16 printed as 0x16 when the flags are 0x10.
    ((h[crit])) && problems+=("critical warning flags set ($(printf '0x%02x' ${h[crit]}))")
    ((h[spare] < h[spare_min])) && problems+=("available spare ${h[spare]}% is below its ${h[spare_min]}% threshold")
    ((h[used] >= 80)) && problems+=("${h[used]}% of rated write endurance used")
    ((h[media])) && problems+=("${h[media]} media/data-integrity error(s)")

    if ((${#problems})); then
      echo "   ⚠ $dev needs attention:"
      printf '        %s\n' "${problems[@]}"
      echo "        full report: sudo smartctl -x $dev"
      echo "        a warning is only actionable with somewhere to restore from — see TODO §10 D"
    else
      echo "   $dev healthy — ${h[used]}% endurance used, ${h[spare]}% spare, ${h[temp]}°C, ${h[hours]} h powered on"
    fi
  done
  return 0
}

# _sysclean_nvme_unchecked DEV FAILING WHY: health was not read. When FAILING
# is 1, smartctl's own DISK FAILING verdict (exit bit 3) is still passed on.
_sysclean_nvme_unchecked() {
  echo "   ⚠ $1: $3 — health NOT checked"
  if (($2)); then
    echo "        smartctl's exit status says DISK FAILING; see sudo smartctl -x $1"
  fi
}
