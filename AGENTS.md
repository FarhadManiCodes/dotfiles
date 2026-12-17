# Dotfiles agent instructions

Personal Arch Linux + Niri/Wayland configuration for data engineering and scientific
computing. `CLAUDE.md` imports this file, so this is the single source of agent guardrails.
Read `README.md` for the directory map, the app's file under `docs/architecture/`
before changing it, and `docs/system-notes.md`, `TODO.md` and `revisit.md` before package,
system or audit work — those hold operational constraints, not background. Do not reopen
accepted findings without new evidence; TODO items need the user. Read `niri/AGENTS.md`
before editing Niri and `nvim/AGENTS.md` before Neovim, a separate submodule, including
when working from the repository root.

## Live configuration and installation

- Live configuration is the source of truth. Tracked configs symlink into this checkout, so
  editing the target already changes the live file: confirm with `ls -la` or `readlink`
  before copying back, and do not overwrite independent live changes.
- Before editing untracked live config directly, make a private backup of the existing file
  or record that the file or setting was absent. Preserve any symlink and record its resolved
  target. After editing, verify the saved value and, where observable, the running behavior
  separately. Record the post-edit file identity and contents or checksum. Before undoing,
  confirm the path still points to the edited file and the contents still match that record.
  If either check fails, describe the intervening change and ask how to proceed.
- Switching branches changes live configuration and can leave dangling links. Preserve
  existing work and inspect affected links when switching.
- `install.sh` installs user configs without sudo; `install-root.sh` copies root files
  rather than symlinking them to user-writable paths — preserve `etc/` ownership and modes.
  A new config needs its installation mapping as well as its tracked source, on an
  `add-<name>-config` branch. Installation commands change the machine; they are not tests.
- Keep `zsh/.zshrc` plugin sources and `zsh/update-plugins.sh` synchronized. Shared exports
  belong in `.zshenv`; interactive directory creation does not.

## Evidence and audits

- Commit changes on a non-master branch. PR review must finish before any merge into `master`; an implementation plan's merge step is not permission to skip review. Leave the work on its branch for review.

For Omarchy pull comparisons, read `docs/omarchy-review-local.md` if it exists. It is a local-only workflow guide; decisions belong in `docs/omarchy-update-audit-2026-09.md`. A pull review appends to that one file on the current non-master branch: no new audit file, `audit-*` branch or worktree. The audit branch rule below does not apply to it.

- Prove a probe can detect something before treating empty output as absence: check
  permissions, names, glob matches including dotfiles, and errors.
- State what a probe actually measures. Package ownership, file metadata, content and
  rendered behavior answer different questions. Assert on observable behavior.
- Conflicting numbers remain unresolved when the original query is unavailable; a new probe
  does not by itself disprove the original measurement.
- Audits use `audit-<yyyy-mm>` branches, one evidence-backed commit per finding, and a
  `--no-ff` merge. Route every finding to a fix, `TODO.md` for user action, or `revisit.md`
  for accepted behavior — rejected ones too, with the reason.
- Do unit and sizing arithmetic with `qalc -t '1 TiB / (200 MB/s) to hours'`, not by hand.
  Prefixes are exact: TB is 10^12 bytes and TiB is 2^40, and they give different answers.

## Credentials and deliberate system choices

- Never commit tokens, passwords, keys, `git/config.local`, `gh/hosts.yml`, rclone
  credentials or Podman secrets, and never print unfiltered `rclone config show` output.
  Keep generated completions, plugin clones, bookmarks and session state out of commits.
- Preserve rootless Podman: no `sudo podman`, no system `podman.socket`, Quadlet lifecycle
  through `systemctl --user`. Read `containers/README.md` before changing it.
- Do not order user services against the system `network-online.target`; preserve retries,
  explicit enable lists and failure notification behavior.
- Long-running code (notifiers, watchers, user services) reacts to events — inotify,
  netlink, uevents, D-Bus signals, systemd path or socket units — instead of polling. A
  timer or loop is a last resort for state with no change signal; say why in a comment
  next to it. `notifiers/README.md` shows the existing event sources.
- Rust, qpdf, the locally built mutool and `shellcheck-bin` have deliberate roles —
  read the package notes before suggesting a removal. Keep Tor Browser unconfigured. AOCL was
  removed 2026-10-01; if it returns, follow `docs/architecture/aocl.md` and do not expose its
  libraries or pkg-config paths globally.

## Validation

No CI runs anything. Use checks appropriate to the changed files, and report checks not run
and their limitations.

- `bash bash/run-tests` is the single entry point for the test suites: every suite runs even
  after an earlier failure, and a missing suite fails rather than passing quietly. It also
  flags a suite that reported skipped checks (`unittest`'s `OK (skipped=N)`) instead of
  folding that into a plain pass — a skip means something didn't run, not that it passed.
  Separately, `python3 -B -m unittest discover -s tests` for the checkers and
  `bash bash/check-skills` for skills.
- New tests must not depend on the invoking shell's inherited environment. If a test asserts
  on exact output that locale or color settings can change, `unset`/pin the relevant variable
  (`LC_ALL`, `NO_COLOR`, etc.) at the top of the file rather than assuming a clean shell.
- `bash -n` and `shellcheck` for Bash — with `-x` where a script sources another
  repo file, or its `source=` annotation is reported as unfollowed rather than honoured;
  `zsh -n` for Zsh, never Bash-only checks;
  `bash bash/config-drift` (or `-v`) to audit the live machine, read-only and no root.
- Units: `systemd-analyze verify <unit>` plus runtime evidence; verification alone cannot
  prove network ordering or successful execution.
- Do not run installers, `sysup` or plugin upgrades to validate unrelated edits, and do not
  reformat unrelated files. The only exceptions are Herdr Milestone 0's one-time whitespace
  fix and its shfmt and `ruff format` reformats of the files its plan lists, each in a commit
  of its own (`docs/herdr-implementation.md`), and a correction after a tool upgrade that
  reformats the files the upgrade made fail, one that reformats many files in a commit of
  its own, holding only the reformat, listed in `.git-blame-ignore-revs`
  (`docs/architecture/git-hooks.md`). Niri and Neovim follow their nested instructions.
- Where they are installed (see `docs/architecture/git-hooks.md`), the `pre-commit` and
  `pre-merge-commit` hooks run no tests: they run `git-hooks/checks` on what a commit or
  merge records. A rebase, cherry-pick, revert or `git am` usually runs neither hook, so
  count its commits as unchecked. When a hook stops a commit or merge, fix the cause;
  never bypass it, with `--no-verify` or otherwise. Adding a suppression comment, or
  changing a check or its settings (`git-hooks/`, `.pre-commit-config.yaml`,
  `.shellcheckrc`, `ruff.toml`, `.editorconfig`, `.gitattributes`), to let a commit or
  merge through needs the user's agreement. Run `git-hooks/checks` by hand only through
  `bash git-hooks/bootstrap run` (what is staged) or `bash git-hooks/bootstrap full <base>`
  (HEAD's tree, not staged or unstaged changes; `<base>` and the extra tools it needs are
  under "Manual runs"). The only prek commands to run are `prek --version`, `prek list`
  and `prek validate-config .pre-commit-config.yaml`; never run the Python `pre-commit`
  tool. Any other prek command can run the checks in the live working tree or replace
  the hooks.
- Format a shell file you change with `shfmt -w <file>`, or check it with
  `shfmt -d <file>`, adding no other flag: the style lives only in `.editorconfig`, and
  any parser or printer flag (`-ln`, `-i`, `-s` and the like) makes shfmt ignore it.
  Never run it on files the checks do not format: `tmux/`, `bash/tmux-cpp-tools`,
  submodules, `zsh/.zshrc`, `zsh/functions/sysup.zsh` and
  `zsh/functions/sysup/tool-tests.zsh` (`docs/architecture/git-hooks.md`, "Scope" and
  "Exceptions").
- Before judging a clone that `git-hooks/checks` reports, look it up in
  `docs/clone-verdicts.md`, and record each new verdict there.

## Reusable procedures

Read the matching `skills/<name>/SKILL.md`: `diagnose-boot-or-suspend`, `systemd-user-units`,
`local-postgres`, `python-venv`, `papers-and-pdfs`, `screenshot`, `measure-performance`,
`profile-cpu`.
