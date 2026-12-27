# sysclean (`zsh/functions/sysclean.zsh`)

`sysclean` automatically starts in shpool through `keep`, or runs in the current
shpool session. Closing the terminal leaves cleanup running; `attach` or Mod+A
reconnects. `--all`/`-a` still selects deep cleanup.

The arguments are checked before that handoff, so a typo starts nothing. With no
option `sysclean` runs the routine cleanup; with exactly `-a` or `--all`, the
deep one. `-h` or `--help` on its own prints the usage to stdout and returns 0.
Any other argument list, a mistyped flag or an extra word after `--all`
included, prints the rejected arguments and the `Usage:` line to stderr and
returns 2, as `sysup` does.

## CLI release pruning

Step 1 keeps Claude's current binary and one fallback. It needs no sudo and
runs only when `sysclean` is invoked.

Codex's CLI is installed as the Arch package `openai-codex`: pacman owns
`/usr/bin/codex`, and `paru`/`sysup` update it. At the user's request,
`sysclean` no longer manages any Codex release directories, including the
separately managed app-server releases under `~/.codex/packages/`. This does
not imply pacman owns that app-server tree; its lifecycle is left to Codex.
Removing this cleanup step does not delete any existing release files.

## NVMe health — the one hardware fault nothing else would report

`_sysclean_nvme_health` runs as step 10. Everything else here that can fail
silently has a watcher — `config-drift`, `notify-failure@`, `sysup`'s health step — a
dying disk did not.

**Why `sysclean` and not `sysup` or a timer.** `smartctl` can't open an NVMe controller as
a normal user, so a plain user timer could never have worked. `sysclean` already holds a
sudo credential from step 2; `sysup` doesn't reliably (its only sudo is the at-most-
quarterly fwupd refresh). `smartd` stays rejected: it's built for polling several ATA
disks, and this is one NVMe — a daemon where a command will do.

**Why not `smartctl -H` alone.** That reports the drive's own pass/fail flag, derived from
`critical_warning`, which trips late. The fields that move first are in the same log for
free, so the check also warns on spare capacity below the drive's own threshold, wear at
80% of rated write endurance, and any media/data-integrity errors. A healthy run prints
one line: endurance used, spare, temperature, hours powered on.

**Not gated to an interval**, unlike fwupd and mirrorlist — those cost a network fetch or
a root write; this costs milliseconds under a credential already granted, and a disk can
go from healthy to failing well inside a quarter.

A missing or non-numeric field is reported as **"health NOT checked"**, never as good
news — an empty answer must never read as a clean bill. smartctl's exit status is a
bitmask (`man smartctl`): bits 0-2 (bad command line or failed sudo, device not opened, a
failed SMART read or checksum) or empty output are "NOT checked" too. The higher bits
come with a full report. Bit 3 (DISK FAILING) is the verdict `smart_status.passed` also
holds, so the report prints it as "self-assessment FAILED"; when health is NOT checked,
bit 3 is still shown on its own line. Bit 6 (error-log entries) is left out on purpose:
NVMe drives log harmless events too, such as a host's unsupported command, and
`media_errors` is the count that matters. Bits 4, 5 and 7 are ATA-only. Exits
126-127 (sudo could not run) and 128 or more (a signal) come from the shell, not smartctl:
NOT checked, nothing more. Fixtures in `tests/test_sysclean.py` cover these cases, and the
healthy line was checked against the real drive. Needs `jq`; skips with a message if
either tool is absent.

Interacts with the off-machine backup gap (`TODO.md`) — a health warning is only
actionable if there's somewhere to restore from.

## sysclean's removals — glob qualifiers are not decoration

Every `rm` takes an array built with `(N)`, never a bare pattern. In zsh a pattern that
matches nothing is a **fatal error for the whole command**, so `rm -f a/download-*
a/*.part` removes *neither* set when either one misses — and the error escapes
`2>/dev/null`, since globbing happens before the redirection applies. Not hypothetical:
with nine `download-*` files and no `*.part`, step 2 removed none of the nine and printed
`no matches found` every run (2026-09-17); step 7 then printed "coredumps cleared" over a
removal that never ran. `bash` forgives all of this, which is why the rule is `zsh -n` for
zsh files and never a Bash-only check. `rm -f` with zero arguments exits 0, so collecting
first is safe when everything is empty.

Pacman's `download-*` leftovers can be private staging **directories**, too.
Step 2 uses `rm -rf` on the collected paths to cover them and `.part` files;
a failed removal reports failure instead of claiming success. This was found
on 2026-10-10: four staging directories remained after a completed transaction,
and the previous `rm -f` could not remove them.

Partial-download cleanup skips an existing pacman database lock. Otherwise, its
sudo child atomically creates `/var/lib/pacman/db.lck` with shell noclobber before
removal, so libalpm cannot start a transaction during deletion. If a transaction
starts while sudo is waiting, lock acquisition fails and downloads are preserved.
The child releases only its own lock on exit or catchable signals; an existing
lock is never removed. Like pacman itself, an uncatchable kill can leave a stale
lock for manual investigation.

**The file-history prune refuses an empty answer.** Step 8 removes
`~/.claude/file-history/<id>/` with no matching `projects/**/<id>.jsonl`. If the session
glob finds nothing, it reports that and prunes nothing — "no sessions" means the probe
failed, not that every undo snapshot is orphaned, and the layout belongs to Claude Code,
which is free to change it. Same rule as "health NOT checked" above.

**npm is the one cache wiped only under `--all`.** `uv` gets `prune`/`clean`, `ccache`
`-c`/`-C`; npm has no prune equivalent, so its only action is a full wipe — a deep-clean
act that also undoes itself, since `sysup`'s bgutil rebuild runs `npm ci` and
re-downloads everything.

`tests/test_sysclean.py` covers all of the above; each glob and guard case was confirmed
to fail against the pre-fix code before being kept.
