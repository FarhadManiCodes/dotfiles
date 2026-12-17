# Runs before the update — see docs/architecture/mirrorlist.md for why, and
# for the age/validity/threshold reasoning. Reports only; re-ranking is
# bash/mirrorlist-rank.
#
#   $1  days that count as stale   (default 90)
#   $2  mirrorlist to inspect      (default /etc/pacman.d/mirrorlist)
#
# `_sysup_mirrorlist_check 1` rehearses the whole warning against the real
# file without waiting a season. sysup passes neither.
_sysup_mirrorlist_check() {
  local max_age=${1:-90} ml=${2:-/etc/pacman.d/mirrorlist}
  if [[ ! -r $ml ]]; then
    echo "   $ml unreadable — not checked"
    return 0
  fi

  local age servers
  age=$((($(date +%s) - $(stat -Lc %Y "$ml")) / 86400))
  servers=$(grep -c '^[[:space:]]*Server[[:space:]]*=' "$ml")

  if ((servers == 0)); then
    echo "   ⚠ no active Server line — pacman has no mirror to use"
    return 0
  fi
  local stale=0
  if ((age > max_age)); then
    echo "   ⚠ last re-ranked ${age} days ago (${servers} servers)"
    stale=1
  else
    echo "   ${servers} servers, last re-ranked ${age} days ago"
  fi

  # Validity is mirrorlist-rank's check: one line per unhealthy mirror, nothing
  # when all are healthy. When it cannot check (offline, jq missing) it fails,
  # usually saying why on stderr; the line here holds even when it does not. No
  # re-rank is offered then: ranking needs the network too.
  local problems=""
  if ! command -v mirrorlist-rank >/dev/null 2>&1; then
    echo "   mirrorlist-rank not on PATH — mirror validity NOT checked"
  elif ! problems=$(mirrorlist-rank --check "$ml"); then
    echo "   mirror validity NOT checked"
    return 0
  elif [[ -n $problems ]]; then
    local -a bad=(${(f)problems})
    # Not "of ${servers}": that counts Server lines, while the check works on
    # distinct mirror urls. The Server count is in the line above.
    echo "   ⚠ ${#bad} of the listed mirrors need attention:"
    printf '        %s\n' "${bad[@]}"
  else
    echo "   all still listed, active and in sync"
  fi

  # Offer the fix rather than printing it (docs/architecture/mirrorlist.md).
  # Real measurement (downloads from every candidate), so never automatic.
  ((stale)) || [[ -n $problems ]] || return 0
  if [[ $ml != /etc/pacman.d/mirrorlist ]]; then
    echo "        fix: mirrorlist-rank --install   (not offered — this was a copy, not the live list)"
    return 0
  fi
  if ! command -v mirrorlist-rank >/dev/null 2>&1; then
    echo "        fix: mirrorlist-rank --install   (not on PATH — see bash/mirrorlist-rank)"
    return 0
  fi
  if [[ ! -t 0 ]]; then
    echo "        fix: mirrorlist-rank --install"
    return 0
  fi
  local reply=""
  read -q "reply?   re-rank now? it times every candidate mirror, about 20 s [y/N] " || true
  echo
  if [[ $reply == y ]]; then
    mirrorlist-rank --install
  else
    echo "        left alone — 'mirrorlist-rank' ranks and reports what would change"
    echo "        without writing anything; add --install to apply it"
  fi
  return 0
}
