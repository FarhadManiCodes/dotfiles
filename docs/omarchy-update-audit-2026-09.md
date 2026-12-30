# Omarchy update audit — September 2026

This audit compares Omarchy changes after the earlier closed comparison with this Arch Linux and Niri dotfiles setup. It records decisions rather than copying Omarchy implementation details blindly. Private secrets-management discussion is intentionally excluded from repository history.

The first reviewed Omarchy range ended at `31bd80da` (2026-09-11). A later remote refresh found 52 additional upstream commits through `9c5482c5` (2026-09-15); those later findings are included where already reviewed. The Omarchy checkout was fetched for comparison but not pulled while this document was started.

## Adopt

### Harden privileged configuration drift checks

**Done 2026-09-17.** Extended `bash/config-drift` with a "Root configs are root-owned and unwritable by others" section, separate from the existing content comparison because the two answer different questions: a 0666 `sysctl.d` drop-in, or a `pam.d` entry replaced by a symlink into `$HOME`, compares byte-identical and is still a way in. `stat` needs only search permission on the parents, so ownership and mode are answerable even where the content check has to skip. Every branch is covered by `tests/test_config_drift.py::test_privileged_root_config_checks`, one fixture per requirement below, with `/etc/nftables.conf` as the positive control for the clean path, because a permission check never seen to fail is indistinguishable from one that cannot. The requirements were:

- Require regular files rather than symbolic links.
- Verify expected `root:root` ownership.
- Reject group-writable or world-writable targets.
- Check that relevant parent directories are root-controlled.
- Verify expected executable modes where applicable.
- Report inaccessible state as **not checked**, never as safe.
- Remain report-only; never repair privileged files automatically.

### Pin the command path in root scripts

**Done 2026-09-17.** `install-root.sh` sets and exports `/usr/local/sbin:/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin` immediately after the root check, keeping user-local and repository directories out of privileged command lookup; every command it calls resolves on that path. Absolute paths were not adopted on top — the pin covers the same ground without making the script harder to read. Whether sudo's `secure_path` already did this is **unverified**: it is configured in `/etc/sudoers`, which is `0440 root:root` and unreadable here, and the script is runnable as root directly in any case.

Found while doing it: the same script built `dest="/etc${src#${DOTFILES}/etc}"` with the prefix unquoted, so it was matched as a glob. With a checkout path containing `[` or `*` that strips the wrong thing — `/tmp/my[repo]` yields `/etc/tmp/my[repo]/etc/pam.d/swaylock` — in a script that then writes the result as root. Quoted.

This is defense in depth, not protection against a maliciously modified `install-root.sh`: the script itself remains in a user-writable checkout and must be reviewed before it is deliberately run through sudo.

### Harden the Vifm picker exchange

**Done 2026-09-17.** Replaced the predictable `/tmp/vifm-pick-*` protocol shared by `bash/vifm-pick` and `vifm/vifmrc`. The injection was demonstrated, not assumed — a file named `data"; touch PWNED; echo ".csv` executed `touch PWNED`, and the old construction was re-run as a positive control so the test was not blind. Only `cd`/`goto` return to vifm, through `$XDG_RUNTIME_DIR/vifm-pick/` at mode 0700 — opening and copying happen in the helper, per the argument-array requirement below. A fixed directory name was chosen over a unique one: the parent is already 0700 and single-user, so uniqueness buys concurrency safety rather than security, at the cost of a much longer `vifmrc`. The original requirements were:

- Create a unique private exchange directory below `$XDG_RUNTIME_DIR`, mode `0700`.
- Pass that exact directory explicitly between Vifm and the helper.
- Validate returned actions against a fixed allowlist.
- Keep paths as data and correctly escape unavoidable Vifm command arguments.
- Prefer opening files and copying paths inside the helper with argument arrays so Vifm never builds shell commands from returned filenames.
- Remove the private directory after use.

This prevents predictable-path symlink attacks and crafted filenames crossing from path data into executable command syntax.

### Move remaining fixed runtime files out of shared `/tmp`

- **Done 2026-09-17.** Moved `/tmp/wobpipe` to `${XDG_RUNTIME_DIR}/wobpipe`, updating Niri startup and `bash/wob-control` together. `spawn-at-startup` does not re-run on config reload, so the live pipeline was migrated by hand the same way Niri will start it; verified by an OSD capture and by `volume-up`/`volume-down` moving the sink ±5% without blocking on the FIFO.
- **Done 2026-09-17.** `playaudio` now creates its fzf/mpv playlist with `mktemp` below `$XDG_RUNTIME_DIR` rather than truncating `/tmp/fzf_audio_queue.txt`, and removes it once mpv — the last reader, which outlives the function — exits. Verified with stubbed `find`/`fzf`/`mpv`: the queue is mode 0600, still present while mpv reads it, and gone afterwards on both the queued and empty-selection paths. (`playaudio` was removed 2026-11-16.)

The later Omarchy screen-recording fix confirms this rule but adds no separate recording task: `toggle-record.sh` writes audio directly below `~/Audio/Recordings` and stores no trusted control pathname in `/tmp`. Other reviewed temporary files outside the Neovim submodule already use `mktemp`; the Neovim submodule remains outside this finding.

### Validate `tmux-cpp-tools clean-all` targets

**Done 2026-09-17.** The hazard turned out to be concrete rather than theoretical, and was reproduced before being fixed: `find_project_root`'s first pass returns the path it reads out of `build/CMakeCache.txt`, and `CMAKE_SOURCE_DIR` is absolute, so a cache that travels with a copied or restored project still names the tree it was built in. The git-root guard on the walk does not bound that value. With `other/`'s cache sitting in `here/build`, `clean-all` deleted `other/build` while the shell was in `here/`.

`require_clean_target` now runs before the `rm -rf` and refuses unless the root resolves and holds a `CMakeLists.txt`, `BUILD_DIR` is exactly `$PROJECT_ROOT/build`, that path is not a symlink, and the current directory is inside the tree being cleaned — which is what catches the foreign-cache case. `compile_commands.json` removal is constrained to the same validated root. Only the destructive path is guarded: every other subcommand builds or reads, where a wrong answer is a confusing error rather than data loss.

Covered by `tests/test_tmux_cpp_tools.py` — foreign cache refused with the victim's build directory intact, ordinary project and subdirectory invocation still allowed, symlinked `build` refused, missing `CMakeLists.txt` refused.

### Protect package transactions from user-session teardown

**Declined 2026-09-17 — see `revisit.md`.** Measured rather than designed: 848 pacman transactions since 2025-11-20 with a started/completed gap of zero, `user@1000.service` at `NRestarts=0`, and no user-manager restart across three systemd upgrades. Both mechanisms were tested — a system scope needs interactive polkit authentication, which would put a root prompt in front of a command that deliberately needs none, and a user scope lands inside the cgroup it would have to escape. `check_pacman_transaction` already detects an incomplete transaction after every run, so the gap is prevention of something that has not occurred. The original requirement was:

The local implementation must:

- Launch Paru as the normal user inside a PID-1-managed system scope that survives user-manager re-execution.
- Preserve its interactive terminal, working directory, required trusted environment, and user identity.
- Confirm that Paru's elevated Pacman descendant stays in the protective system scope.
- Fail visibly rather than silently continue without protection if the scope cannot be established.
- Include a diagnostic or test proving both Paru and Pacman are outside the user manager's cgroup.
- Retain the existing sleep/idle inhibitor, which protects against a different interruption mechanism.

### Preserve the existing rootless container boundary

The current setup already satisfies Omarchy's Docker-group hardening. Continue using rootless Podman and its user socket; never enable the system Podman socket, use `sudo podman`, or join a group controlling a root-owned container socket. `/var/lib/docker` is only the legacy name of the user-owned rootless graphroot.

### Preserve the single-source firewall flow

Keep `etc/nftables.conf` as the tracked source, copy it through `install-root.sh` to root-owned `/etc/nftables.conf`, and let `nftables.service` load only the installed copy. Cover it with the privileged drift checks above.

### Prefer bounded privileged services

For future graphical or background operations requiring privilege, first look for an existing bounded system D-Bus service such as `systemd-timedated`, `systemd-hostnamed`, or `systemd-logind`. Prefer a typed method and narrowly scoped Polkit action over a passwordless sudoers grant for a general-purpose command. No timezone authorization is needed now because the dotfiles only read the timezone.

### Keep the existing agent set small

Claude, Codex and OpenCode are installed; AGY was uninstalled on 2026-11-20. A future general launcher may default to Claude and allow explicit Codex or OpenCode selection while preserving each tool's normal approval behavior. Do not add unrestricted approval-bypass modes. The Claude/tmux workspace layout remains a separate design task.

## Benchmark or decide before adoption

### BBR with `fq` pacing

**Keep the current settings (2026-09-28); revisit only for an observed upload or upload-latency problem.** The current kernel supplies `tcp_bbr`, while the live system uses Cubic and does not expose `net.core.default_qdisc` until the relevant queue-discipline support is loaded. The live Ethernet qdisc is `fq_codel` and Wi-Fi reports `noqueue`, so do not copy two sysctl lines without verification.

Before deciding:

1. Measure idle latency, loaded upload/download latency, and throughput with Cubic.
2. Temporarily load the required BBR and `fq` modules, apply the settings, and repeat the measurements.
3. Retain the change only for a material improvement.
4. If adopted, ensure module loading is persistent and make drift checks report when either sysctl fails to apply.

### Kyber I/O scheduling

**Keep the current settings (2026-09-28); revisit only if disk-heavy work makes the desktop sluggish.** The machine has one SK hynix NVMe device, `nvme0n1`, currently using the kernel's `none` scheduler with `mq-deadline`, `kyber`, and `bfq` available. Kyber may improve interactive read latency while builds, package updates, copies, or data jobs saturate the device, but it may reduce peak throughput relevant to scientific and data workloads.

Before deciding:

1. Measure a representative heavy-write workload with `none`, including throughput, interactive read tail latency, CPU cost, and desktop responsiveness.
2. Temporarily switch only `nvme0n1` to `kyber` and repeat the same measurement.
3. Retain the change only when responsiveness improves without an unacceptable workload penalty.
4. If adopted, use a narrowly targeted udev rule, install it through `install-root.sh`, and cover it with the privileged drift checks.

### SSH server

Decision pending. Preserve the current safe state: no configured `sshd` and no SSH firewall opening. If remote SSH is later wanted, verify at least one usable public key before enabling the service or firewall, disable password authentication, prohibit root login, retain local recovery, and verify the effective daemon configuration.

### Claude and ChatGPT/Codex desktop applications

Claude Desktop is not officially packaged for Arch. Omarchy's public recipe repackages the official vendor Debian package, pins its checksum, and supplies Arch and Wayland integration. The application remains proprietary even though the packaging recipe is reviewable. If Claude Desktop is wanted later, adapt that recipe locally rather than enabling the complete Omarchy package repository solely for this application.

The Codex CLI, Codex Desktop, and ChatGPT Desktop are distinct applications. Omarchy's public `openai-codex-desktop` recipe repackages the official Linux desktop application, pins checksums, and adds desktop and Wayland integration. The application remains proprietary while the packaging recipe is public and reviewable. If adopted, reconsider Omarchy's forced native-Wayland options for the local Niri configuration and display scale rather than copying them unchanged.

### 1Password display scaling

Revisit only if 1Password is installed and an Electron/Wayland scaling problem is observed. Do not configure a workaround pre-emptively.

### Temporary sudo convenience

There is no current `NOPASSWD` rule to change. If temporary cached or passwordless convenience is introduced later, require a clear lifetime, verified expiry, and fail-closed behavior.

### Matching kernel headers for DKMS

Conditionally required, with no package change now. The machine has the stock `linux` and `linux-lts` kernels, no matching header packages, and no installed DKMS modules. Headers are therefore not currently needed for normal kernel operation.

If a DKMS package is introduced, install the headers matching every kernel for which the module must work before installing or building the module—currently `linux-headers` and `linux-lts-headers`. Stop when header installation fails, verify each `/usr/lib/modules/<release>/build` tree matches its kernel, and require `dkms status` to report successful builds. Treat a DKMS package without matching headers as incomplete installation.

## Already safe or already handled

- The fixed global `PATH` has no automatic `./bin`, `$PWD/bin`, or Mise project-bin injection. Keep invoking trusted project tools explicitly, such as `./bin/tool`.
- `sysup` already treats a failed `paru -Syu` as failure and does not print an independent claim that package keys are correct; no Omarchy-style keyring helper is needed.
- `zsh/update-plugins.sh` accepts no arbitrary repository URL and uses a fixed HTTPS list. Keep the interface fixed. Zsh plugins are intentionally executable code; commit pinning was considered separately and declined.
- Fixed desktop entries need no generic web-app name/path validation. If a creator is added later, separate its display name from a strictly validated internal identifier.
- There is no privileged sudo/faillock reset helper interpolating environment data into a shell command.

## Declined or not applicable

- Quickshell plugin authorization: no Quickshell or comparable in-process third-party desktop plugin host.
- Perplexity Desktop, Basecamp CLI: not used.
- Hermes and OpenClaw: persistent services, credentials, memory, tools, and plugin/runtime surfaces overlap existing agents without a concrete need.
- T3 Code: overlaps the separately planned tmux agent workflow.
- Cursor CLI: revisit only for a specific need for Grok coding-agent access.
- Muse Code: background-agent and worktree features overlap existing tools and add another provider.
- Ori: another provider account, credential, billing relationship, and data processor for OpenRouter model experimentation; no current need.
- Claude browser integration: unsupported by the current Firefox workflow and expands the agent's access to browser content and actions. Do not install its Chromium extension system-wide or force `--chrome`. If browser automation becomes a concrete need, evaluate it separately with a dedicated Chromium profile, minimal logged-in accounts, and explicit activation.
- Video wallpapers and Omarchy's fullscreen-desktop toggle: Quickshell/Hyprland-specific and not useful enough to reproduce under Niri.
- Broadcom DKMS, hybrid-GPU/`supergfxctl`, Elgato Wave, KEF speakers, and the keyboard-layout widget: hardware or shell assumptions do not match this machine.
- `libfprint-git`: the reader works with stable `libfprint` and `fprintd`; switch only for a demonstrated support gap.
- `plocate`: previously considered and declined.
- Kitty hardening: Foot is the terminal.
- FIDO2 PAM enrollment: not used; SSH hardware-key use would be a separate design.
- Windows VM hardening: no Windows VM or root container daemon.
- Omarchy's screen-recording state change: no analogous local recording state; the general `/tmp` findings are already adopted above.

## Completed upstream range

The potentially transferable items in the later Omarchy range through `9c5482c5` have been classified. Factory reset, Windows RDP password handling, Quickshell/QConsole, Plymouth, Omarchy kernel selection, and hardware-specific fixes remain out of scope unless the local setup changes.

## Subsequent pulls reviewed

### 2026-09-27: `947e2fc0..c5b4db77` (89 commits)

No change adopted. Kept Paru's current `SudoLoop` and `CombinedUpgrade` behavior; Omarchy's revised sudo lifecycle addresses a different workflow, and the user is satisfied with `sysup`. Operand delimiters, per-theme wallpapers, and inhibitor-termination cleanup did not address an observed local issue. Quickshell, Hyprland, and hardware-specific changes did not transfer to this Niri setup.

### 2026-09-28: `c5b4db77..de63134b` (50 commits)

**Adopted:** `sysclean` now distinguishes an empty orphan list from a failed installed-package query before reporting “No orphaned packages found.” The two-line change in `zsh/functions/sysclean.zsh` passed `zsh -n` and was committed as `f77ee59`.

**Revisit only if needed:** Opening a new terminal in the focused terminal's directory could help when several projects are open, but it can also be surprising compared with the present latest-directory workflow. Keep `Mod+T` and the tmux-oriented `Mod+Return` unchanged; consider a separate “open here” shortcut only after a concrete need. Notification grouping is deferred until a dedicated notification review; broad grouping could conflate distinct notifications with identical text.

**Skipped:** Browser-default lookup optimization (Firefox is already explicit in `BROWSER`, `mimeapps.list`, and the Niri binding); optional `gcr-ssh-agent` (existing socket-activated agent with one-hour key lifetime); fingerprint-template removal (fingerprint unlock is in use); Hype (presentation workflow uses Typst); Monologue (webcam recording not needed); brightness-key processing optimization (no lag observed with `wob-control`). Theme-rendering, SSH-server/firewall cleanup, screensaver, YT6801 Ethernet, and Quickshell/Hyprland-only changes have no matching local need. Last reviewed Omarchy commit: `de63134b`.


### 2026-10-05: fingerprint recovery after resume

**Adopted on `audit-2026-10-fprintd-resume`:** recover an active fprintd daemon after resume through a root sleep hook submitting `systemctl --no-block try-restart fprintd.service`, with a `TimeoutStopSec=3s` drop-in. October 2 journal evidence shows an interrupted active scan (`Cannot run while suspended`) and Swaylock's failed release of the busy reader at 13:50:27 CEST, before resume at 14:09:50. Keep the existing password-first Swaylock PAM configuration, fingerprint enrollment and reader-specific TLP policy.

The hook logs request submission or submission failure under `fprintd-resume`; daemon completion is checked separately in fprintd's journal. Existing directory mappings install both files with root ownership and modes 0755/0644, and the drift checker enumerates both. Focused mocked tests cover pre/post dispatch and failure diagnostics; syntax and ShellCheck pass. Installed only these two files and reloaded the system manager: effective `TimeoutStopUSec=3s`, matching file contents and regular root:root files with modes 0755/0644 verified. Service verification and all 19 focused hook/drift tests pass. Added the drop-in to `etc/unowned.txt`; the live drift report has no findings, retaining its existing root-only access exclusions. Hardware verification remains pending until several normal suspend/resume cycles, including an active scan, demonstrate fingerprint recovery and password fallback (TODO item 15). Evidence, installation, journal checks and rollback: [system notes](system-notes.md#fingerprint-recovery-after-resume-2026-10-05).

### Shutdown and reboot lid protection — adopted 2026-10-05

Implemented on `audit-2026-10-shutdown-lid`: confirmed Shutdown and Reboot hold blocking `sleep:idle:handle-lid-switch` inhibitors while stopping the user `rclone@*` units and submitting the chosen systemctl request. Any inhibitor acquisition, teardown, or request failure cancels the operation and produces a critical notification with the diagnostic while preserving the failure status. The inhibited child exits after request submission; this protects the teardown/request interval, not proof of completed shutdown. No root configuration, service, background worker, delay, or window-closing routine was added. Other power-menu actions and dialogs retain their behavior.

Isolated unittest substitutes cover ordering inside the inhibitor, required flags, confirmation cancellation, all three operation failures, notification failure, and invalid internal arguments without touching real mounts or power state. The earlier harmless live inhibitor probe succeeded without root; battery-powered Shutdown followed by immediate lid closure remains a manual hardware verification step. See [Niri power menu reference](architecture/niri.md#power-menu-shutdown-protection). The installed menu symlinks into the checkout, so this edit activates immediately before merge. The remaining pull discussion is recorded below.

### 2026-10-05: `821ae589..81145eb1` (90 commits)

Reviewed the exact range fast-forwarded by the October 5 pull, identified from Omarchy's reflog: 90 commits including merges, with 160 files changed. This entry does not claim review of the intervening ranges since the September 28 marker.

**Already adopted:** fingerprint recovery after resume and shutdown/reboot lid protection, recorded above. Their outstanding manual hardware checks remain unchanged. The clipboard guard below was accepted in a follow-up to the initial review.

**Adopted after follow-up — three-second clipboard capture guard:** Omarchy's `b9e0ac4f` bounds capture reads and discards incomplete copies. The installed `cliphist` 0.7.0 waits for EOF before storing, while `wl-paste` 2.3.0 waits for its watch child. An isolated temporary database stored one complete synthetic copy; a second stream that emitted bytes and stayed open required an external one-second timeout (status 124), leaving the stored-entry count at one. This demonstrates the blocking mechanism, not a live clipboard incident; the user reports no observed stalls but accepted a preventive guard with a three-second deadline and immediate activation.

`bash/cliphist-store-guard` stages each watched stream in a unique mode-0600 runtime file, feeds only completed reads to `cliphist store`, preserves sensitive/clear-event handling, and cleans up on exit. Timeout applies only to capture, not the database operation. The Niri startup command uses the helper; the existing installation loop covers its user-level symlink. A legitimate transfer exceeding three seconds is omitted from history without changing the current clipboard. Failures go to stderr without clipboard contents or desktop notifications. All 12 isolated tests pass, including exact text/binary preservation, empty input, sensitive/clear/nil events, partial and stalled streams, subsequent capture, staging/read/storage failures, signal cleanup, and storage taking longer than the capture deadline. Bash syntax, ShellCheck and Niri configuration validation pass.

Activated 2026-10-05 on `add-cliphist-guard`: installed the helper's user-level symlink and replaced the sole verified old watcher (PID 1694, `wl-paste --watch cliphist store`) through Niri. The replacement was PID 201675, `/usr/bin/wl-paste --watch /home/farhad/.local/bin/cliphist-store-guard`. The installed helper and test file match the validated copies. A separate temporary database with the installed helper and real cliphist confirmed exact text/binary round-trips, rejection of a partial stalled stream with status 124, preservation of the two complete entries, sensitive-event skipping, clear-event behavior and runtime-file cleanup. These probes did not use the personal history database or change the live clipboard. No compositor restart or full installer was run. Behavior and rollback: [Niri clipboard history reference](architecture/niri.md#clipboard-history). Changes are recorded on the implementation branch for PR review; no merge was performed.

**Keep the existing agent status menu:** Mod+Shift+N already provides useful Codex and Claude information, confirmed by the user. Omarchy improves RPC error reporting, usage counting, caching and account dispatch, but its full collectors add maintenance without a demonstrated local need. A synthetic 15-minute limit formats as `0 h` in the local Codex formatter; this does not establish that the user's live windows are mislabelled. Revisit precise minute labels or diagnostics if they become useful; no dashboard, transcript scanner or account-switching setup adopted.

**Learn from bounded background work:** Omarchy's image picker renders a window around the selection, preserves overlapping previews, and limits lazy still-image thumbnail jobs to two lower-priority workers. The user reports no sluggishness in their tools, so retain this as a design lesson without changing local configuration. Other useful patterns in this range are explicit stale/unavailable statistics and migrations that preserve administrator edits and stopped/disabled service states.

**Already covered or not applicable:** local polkit uses the package stack at `/usr/lib/pam.d/polkit-1`, including `system-auth`, with no `/etc/pam.d/polkit-1` override; Omarchy's repair of its custom fingerprint/FIDO2 polkit stack does not apply. GNOME Keyring and EasyEffects are not installed. Apple T2 firmware, SDDM, Limine boot repair, Windows VM directory hardening, OpenClaw runtime migration, and Quickshell/Hyprland-specific UI, plugin, lock, idle and display changes have no matching adoption need. Steam driver ordering and Microsoft web apps do not motivate a local installation or setup change. Existing decisions about optional agents and hardware remain in force.

Discussion complete. Last reviewed Omarchy commit: `81145eb1`.

### 2026-10-06: clipboard guard staging size limit

**Review finding adopted:** the original deadline-only capture could stage an 8 MB copy that cliphist would later discard. Match [cliphist 0.7.0's 5,000,000-byte limit](https://github.com/sentriz/cliphist/blob/v0.7.0/cliphist.go#L95-L102) before storage: bounded `head` stages at most 5,000,001 bytes, then rejects copies exceeding the limit. The extra detection byte prevents accepting a truncated oversized copy; reaching it ends capture without waiting for EOF. Exactly 5,000,000 bytes remain accepted only with EOF before the existing three-second deadline. This bounds per-capture runtime storage without timing out database writes or changing sensitive/clear-event behavior.

All 17 focused tests pass, covering exact binary preservation below and at the boundary, rejection of 5,000,001-byte and 8 MB copies with staged-file size observed before cleanup, rejection of an oversized stream whose owner stays open, timeout of a limit-sized stream without EOF, and successful capture after rejection. Size-inspection failures also drop the copy. Bash syntax and ShellCheck pass. The installed helper's symlink lets the existing watcher use the updated script on its next capture; no watcher or compositor restart is needed.

### 2026-10-09: `81145eb1..2519fd9a` (64 commits)

Reviewed the exact fast-forward range from the October 9 pull at 21:46 CEST, identified from Omarchy's reflog: 64 commits including merges. Screened the new changes and discussed the locally plausible ideas individually. No package or configuration change adopted.

**Starship clarification:** `d38b70c3` adds a desktop theme palette and four spaceflight wallpapers, not changes to the Starship terminal prompt. The palette uses orange for its green slot. The user explicitly declined the desktop theme; no terminal-prompt change applies.

**Skipped USB and Thunderbolt authorization:** the user rarely connects USB devices and mostly uses their own accessories; the added daemons, trust-policy maintenance and approval workflow do not justify adoption now. USB device authorization is distinct from avoiding automatic filesystem mounting. Neither USBGuard nor Bolt was installed during this review. Boot-time USB blocking and firmware authorization changes were not adopted.

**Keep toggle dictation:** Omarchy's push-to-talk release fix handles other keys or mouse buttons being released during a hold. The local Niri bindings use `dictate toggle` and a separate cancel action; the user confirms the toggle suits them. No push-to-talk or backend replacement adopted.

**Skipped remote-session indicator for now:** Omarchy detects its Gliff server and displays active remote-control status. The user declined adoption now; no remote-access package or status indicator added.

**Keep ncdu:** Omarchy replaces its old disk-usage tool with [Disktree](https://github.com/tobi/disktree), a graphical treemap with selection review before removal. The installed local tool is ncdu 2.9.2, and the user is satisfied with it. No additional disk-usage application adopted.

**Design lessons retained:** verify the real authorization state before reporting success; invalidate approval requests when a connection changes; make remote control visible; and separate batch selection from deletion. These are lessons for relevant future work, not pending configuration tasks.

Discussion complete. Last reviewed Omarchy commit: `2519fd9a`.

### 2026-10-10: `2519fd9a..a15636b5` (15 commits)

The October 10 pull at 09:10 CEST fast-forwarded exactly 15 commits including merges. One large ARM/Apple Silicon integration changes most of the 181 affected files. Installer failure reporting and recording-toggle concurrency were accepted. Existing locale is `en_US.UTF-8`; Apple/ARM provisioning, Omarchy's Plymouth/Limine boot workaround, theme repairs and privileged Bash namespace checks do not require a matching local change.

**Adopted installer user-service enable failure reporting:** Omarchy's `55fc353e` enables each first-run unit separately and retains an aggregate failure result. The local installer already enabled units individually, but suppressed diagnostics and unconditionally claimed success. It now preserves systemctl diagnostics, names each failed unit, continues the remaining setup, and prints a final failed-unit summary with exit status 1. The service list and enable-only behavior remain the same; this does not add runtime service starts. A successful run or successful retry retains the existing success messages and status 0. This change tracks enable failures only, not every possible installer error.

Three isolated regression tests run the real installer in a temporary home with service, submodule, build and completion commands stubbed. They cover success, multiple enable failures while later units and agent-skill setup still run, and a successful retry after failure. Bash syntax and ShellCheck pass. No installer was run against the live home or service manager. Installer fix `47c71ba` and audit notes `49d627d` were reviewed and merged into master at the user's request before starting the recording change.

**Adopted recording-toggle concurrency guard:** inspired by Omarchy's recording serialization in `e1b0e5e9`, `bash/toggle-record.sh` now holds a nonblocking runtime lock around start/stop and ignores overlapping toggles. The background recorder closes the lock descriptor; status queries remain quick and read-only. Three isolated tests cover an overlapping toggle while startup still owns the lock, status while locked, a later stop proving the recorder did not retain the lock, sequential stop/restart, and inactive status without file writes. The overlap regression fails against the previous script and passes with the guard. Bash syntax and ShellCheck pass. No live audio was captured. The verified helper symlink activates the guard on the next invocation. The existing PID/name check remains unchanged. Implemented on `fix-audio-record-concurrency`; the user authorized merging after review on 2026-10-10.

Discussion complete. Last reviewed Omarchy commit: `a15636b5`.

### 2026-11-07: `573b518be..9044b7e8e` (178 commits)

The 7 November pull at 17:23 CET fast-forwarded exactly 178 commits including merges, from `573b518be` (the 29 October pull) to `9044b7e8e`. The range is mostly Hyprland and Quickshell work, installer and ISO changes, translations, and hardware enablement for machines this laptop is not (Snapdragon 8 commits, Apple Silicon 5, ASUS Zenbook 2, HP ZBook 2, NVIDIA and GB10 6, Intel 1, Cam Link 1, a Snapdragon camera fix 1). Reviewed in nine topics, one idea at a time. The previous entry above ends at `a15636b5` (2026-10-10). The 572 commits between that and `573b518be` had no entry here, although `TODO.md` cites some of them. They were reviewed again on the same day; see "Gap re-check" below.

**Added to `TODO.md`:**

- **Item 28, sysup restart and reboot notice.** Omarchy's `bin/omarchy-update-restart` ends every update by comparing the running kernel with the installed modules and checking whether the running compositor's binary was replaced. `sysup` reports `.pacnew` files but nothing about running processes. Verified 2026-11-07: kernel (7.2.14) and niri current, but the two `rclone mount` processes ran a replaced `/usr/bin/rclone`. Planned as a report-only step; it must not restart the FUSE mounts.
- **Item 29, display key powers off the screens.** Prompted by `5a4f13664` (#17262), which binds `XF86Display` to cycle Omarchy's layout. Here the user wants it to replace `Mod+Shift+O` for `power-off-monitors`. `ThinkPad Extra Buttons` advertises `KEY_SWITCHVIDEOMODE`; niri's default config and logind claim nothing. Open: whether Fn+F7 arrives as `XF86Display` or as Super+P, and whether pressing it to wake the screens re-triggers the bind. `niri msg output <name> off` is a different action (it removes the output like an unplug) and is not used.
- **Item 30, clipboard picker Esc.** Reviewing the clipboard panel messages (`1d880868b`, `389f1ede9`) exposed a local fault: `Ctrl+Grave` pipes `fuzzel` into `cliphist decode | wl-copy`, and `wl-copy` with empty input leaves zero-sized data on the clipboard. The user reports it has already happened. Not reproduced by the reviewer. `media-menu.sh` already returns on Esc.
- **Item 21, test audit.** Added the standing test rules (when a test earns its place, and the log-file run discipline) as something the audit should propose for `AGENTS.md`. None of `AGENTS.md`, `CLAUDE.md`, `docs/`, `skills/` or `.agents/` has them.

**Skipped, with the reason:**

- **Wallpaper change without a flash** (`8e1f951c8`): the README's `pkill swaybg` then respawn can flash; starting the new `swaybg` first would avoid it. Cosmetic and untested; the user is not bothered.
- **Night light identity reset** (`085708309`): hyprsunset at 6500K still tinted. `wlsunset -T 6500` may do the same; the source could not be fetched to confirm. The user has not noticed a tint.
- **Hotkey layout rules** (`09fa23e82`, AGENTS.md "Keybindings"): the user declined a written convention for the niri binds.
- **Auto-paste after dictation** (`ad4977b6a`): the user records while elsewhere and pastes themself; `dictate` stays copy-only. The existing flock-protected pidfile already covers the quick-second-press race that Hex's stop fix addresses.
- **Fixed 0.3 s wait in `tests/test_sysup_ctrl_c.py:207`**: can fail on a busy machine, the same class as `d5b32d24d`. The test has not flaked; recorded in item 21 as a known fixed sleep.
- **Rule that agents restore the live session after an experiment** (`162291a39`): not added to `AGENTS.md`.
- **Login-recovery note** (`5ef45270e`, UWSM `env.d`): no such note exists here, and what breaks login under Ly and niri was not verified. Not pursued.
- **Keyring refresh before updates** (`c2818bb36`): `archlinux-keyring` 20260909 is current and Arch's `wkd-sync` timer is active.
- **Ordinary sudo with a 10-minute timeout** (`56a910b0e`): the earlier decision to keep Paru's `SudoLoop` and `CombinedUpgrade` stands.

**Already safe or not applicable:**

- Resume hooks: `system-sleep/unblock-fuse` already hands the post-resume work to a transient unit and waits for the thaw, which is stricter than Omarchy's gvfs fix (`620fd0c2c`); gvfs is not installed.
- Locale: only `LC_TIME` is German, so the `top` parsing bug (`c3040266c`) cannot occur.
- Battery (`f53e0b2b7`, `4761d7b26`): `power-notify` decides "full" from the kernel status and the charge limit and retries unreadable sysfs values.
- Media widget (`31020accb`): `media-menu.sh` prefers Playing, then Paused, and never a Stopped idle player.
- Codex (`ada0b5119`): 0.167 here, 443 plain `.jsonl` sessions, nothing reads them. A future usage tool would need to read `.jsonl.zst` too.
- Shutdown watchdog, efivarfs, camera-at-login, GB10 idle, NVIDIA, Apple, ASUS, HP, Intel and Cam Link commits are hardware this laptop does not have. The ZBook USB-port fix (`fd3475a64`) concerns an Elan reader; this laptop has a Goodix one and its journal shows no USB enumeration errors. Audio (acp63 card, speaker and both microphones), camera (V4L2 and libcamera) and `hwdec=vaapi` with Mesa's `radeonsi` driver checked fine.
- Monitor panel, bar, tray, tooltips, clipboard and emoji panels, notification-click focus, image picker cache, the PR template and visual-evidence workflow, CI test fixes, translations and the end-user manual have no equivalent here.

**Left open, no TODO:** whether Herdr's OpenCode state plugin attributes sessions to the right pane when OpenCode 2's shared background service is used. `plugins/herdr-agent-state.js` reads `HERDR_PANE_ID` from the service's own environment, while `herdr-tui-session.js` runs in the client. Unverified; the service was stopped during the review. To check: start OpenCode in one pane, read the service's `/proc/<pid>/environ` for `HERDR_*`, then open a second pane. If it misattributes, try `opencode --standalone` in the Herdr launch. The user decided not to add a TODO; recorded in `revisit.md` as accepted and unverified.

**Gap re-check: `a15636b5..573b518be` (572 commits).** This range had been partly reviewed before (`TODO.md` cites `02da3adab`, `eb0c5155c`, `ce39c5e9` and `f85b887c0`) but never logged. It was reviewed again, and four ideas were new:

- Applied directly: a "react to events, don't poll" rule in `AGENTS.md`, from Omarchy's "Background Work" guidance (#15029). The notifiers already work this way. The only timer, `claude-burn-archive.timer`, was later removed; a Claude Code `SessionEnd` hook now starts its service (see `revisit.md`). The rule writes the design down so a new watcher doesn't add a polling loop. Unlike Omarchy, no idle-spawn test enforces it.
- Skipped by the user: cut `GRUB_TIMEOUT` from 5 s to 1–2 s (the loader takes 6.6 s of a 24.9 s boot).
- Skipped by the user: a note on removing a fingerprint from the Goodix match-on-chip reader (`fprintd-delete` does it).
- Skipped by the user: a touchpad `scroll-factor` window rule for foot (niri 26.04 accepts it; foot has `[scrollback] multiplier=5`).

Discussion complete. Last reviewed Omarchy commit: `9044b7e8e`.

### 2026-11-16: `9044b7e8e..3b36b9e19` (354 commits)

Three pulls, reviewed together: 19 commits on 9 November (`dace4c1a9`), one later that day (`8e33e7233`), and 334 on 16 November (`3b36b9e19`). Mostly Snapdragon and other ARM hardware enablement, translations, Quickshell panels, and Omarchy's own agents panel, app set and icon sets.

**Adopted:**

- **Wi-Fi signal as a word in `bash/status-menu`** (Wi-Fi bar cut-offs, `9305a184f`). The thresholds are the user's own scale: excellent from -55 dBm, very good from -61, good from -67 (the usual floor for reliable calls), fair from -75, weak from -85, very weak below. Uses the driver's average (`station dump`), not the last frame, and puts the details on their own line so the 360 px notification does not wrap. Merged on branch `status-menu-wifi-signal`.

**Skipped by the user:**

- **Reboot to firmware setup in `bash/powermenu`** (`c0cd26e8e`): logind reports `CanRebootToFirmwareSetup` as yes, and GRUB already has a "UEFI Firmware Settings" entry (`/boot/grub/grub.cfg` lines 164-167).
- **Touchpad `drag false`** (`29fbc4e2d`): niri accepts it since 25.05; there is no evidence of stray drags. niri cannot ignore the three-finger tap (a middle-click paste), only remap it.
- **One shared instructions file for every agent** (`25010f4f6`, `5b27f69f5`): the global files have drifted. `~/.claude/CLAUDE.md` carries the no-`Co-Authored-By` rule; `~/.codex/AGENTS.md` (61 lines, begins "Repository Guidelines" describing the `~/.codex` directory itself, then the ctx7 block) and `~/.config/opencode/AGENTS.md` (ctx7 block only) do not. All trailers in the user's repos are Claude's and predate the rule; none came from Codex or OpenCode.
- **Mic-mute key with no microphone source** (`cf631a70f`): `wpctl get-volume` on a missing node prints "not found" and exits 0, `set-mute` exits 3. `bash/wob-control` `mic-mute` would then show "100 mic" and leave the LED off. Needs the source to be absent, which the built-in microphones make unlikely.

**Second pass.** The message and file list of all 243 non-translation, non-merge commits were read after the first pass, and the diffs of the generic ones. Checked and already fine: `| grep -q` under `pipefail` (`074602097`, `fb2b004b9`; none of the four `| grep -q` pipelines is in a `pipefail` script), a cancelled file picker opening the editor (`25724bb46`; `zsh/functions/fzf.zsh` returns before the editor), and Qt theming (`df3d01ce8`; no Qt platform theme is set here).

**Already safe or not applicable:**

- Update terminal hangup (`9ac08836c`): `sysup`'s sleep inhibitor ends with the pty session, checked by `tests/test_sysup_ctrl_c.py`.
- Duplicate notification collapse (`255acd9b9`): mako has `group-by=summary`.
- Stale charge rate (`d7586fb52`): the battery code reads the kernel's `status` and ignores readings under 1 W.
- Update signing keys without keyservers (`7c479641b`): concerns Omarchy's own keyring step; the keyserver idea stays declined in `revisit.md`.
- Bitwarden hibernation (`61887f238`): Bitwarden is not installed and the machine has no hibernation (`docs/system-notes.md`).
- Herdr autostart in its own session (`ee71a457d`): niri does not autostart Herdr.
- `wf-recorder` frames (`74dff359f`): nothing here uses `wf-recorder`.
- NVIDIA GTK4 renderer (`fc3fd084a`), Baffin GPU hangs (`08e92a2e4`), ChromeOS EC lid (`5ab2f1222`), startup pointer (`f97d3e7dc`): hardware or Hyprland only.
- 19-commit part: AMD USB4 `thunderbolt.host_reset=0` and its revert; Herdr Desktop keys (the user runs the terminal Herdr from cargo); Evince to Papers (the user uses sioyek); Hyprland bell setting; weather and update refetch (no such widgets); Zenbook, Arm and Mahua commits, including `8e33e7233` (Snapdragon only).
- Everything else: translations, merge commits, Snapdragon, Surface, Zenbook, HP, Lenovo, Acer, Samsung and T2 Mac enablement, the agents panel and tailnet models, the app set (Omaview, Files, Plain, Chrome default, Yaru removal, mimeapps, web apps, games), Quickshell panels and OSDs, Omarchy-only command fixes, tests and CI, install-time keyring and locate steps.

Discussion complete. Last reviewed Omarchy commit: `3b36b9e19`.

### 2026-11-19: `3b36b9e19..b20d7876f` (116 commits)

The local reflog records a fast-forward at 19:53 CET. The review screened all 116 commits, including merges, and discussed the candidates against the Niri and Herdr setup. The 354 commits between the previous logged endpoint (`9044b7e8e`) and this pull's starting point (`3b36b9e19`) are outside this entry.

**Recorded for follow-up**

- **Return to the notification sender** (`0558c72c4`). Omarchy anchored its Fantasi match to avoid focusing a window that merely mentioned the app. [TODO item 33](../TODO.md#33-return-to-the-window-that-sent-a-notification) ties this to [issue #2](https://github.com/FarhadManiCodes/dotfiles/issues/2). Investigate carrying the originating Niri window ID in an opt-in Mako action. The acceptance check uses two Foot windows with the same title and app ID.
- **Verify Herdr visually in isolation.** Omarchy used the real renderer and isolated test settings after its software preview hid effects that worked on the desktop. [Herdr Milestone 1](herdr-implementation.md#milestone-1-base-config-live) calls for checking light and dark in a disposable Herdr session in foot. [Omarchy commit `c6945dec2`](https://github.com/basecamp/omarchy/commit/c6945dec274644ed825dd93df0b84ce81b53269c)

**Reviewed and skipped**

- **Terminal launch environment** (`b20d7876f`). Existing `footclient` calls use the Foot server's environment by default. Codex's command environment had the same color and pager overrides as the upstream report, but the running Foot server's environment was unavailable for verification.
- **Herdr binary update check** (`b49c74df8`). The migration already plans to disable it while keeping manifest checks enabled. `sysup` manages binary updates through `herdr-cargo`.
- **Regression fixtures and detached launches** (`eb701f1f9`, `c0c63402a`). Test audit item 21 already covers making assertions fail for the intended reason and cleaning up background processes and temporary files. No new local cleanup race was identified.
- **Manual agent account choice and per-agent launchers** (`92deb4302`, `f525d4368`). No account rotation is configured. Herdr Milestone 5 already plans a picker that opens an agent tab in the current project.
- **Model memory and download size** (`adaf22031`, `4be96ba83`). The offline GLM-OCR fallback already has a measured memory footprint. There is no local model update panel, and the `sysup` restart report is already planned.
- **Menu ranking, printing, and regional settings** (`d54cde78f`, `699319d40`, `b4010b232`). The checked Fuzzel menus search one list at a time. CUPS and cups-browsed are absent, and installed packages require Ghostscript. US English and the chosen German regional formats are already configured.

Discussion complete through `b20d7876f` for this pull. The earlier gap remains outside this review.

### 2026-11-20: `b20d7876f..3b88cbcee` (17 commits)

The local reflog records a fast-forward at 20:31 CET. All 17 commits were screened, 2 of them translation syncs.

**Recorded for follow-up**

- **Lock screen stays lit after a media key** (`3869d6652`). Your volume, mic, brightness and play keys work while locked and wake the panel. swayidle should re-arm its timers on any input, but this is unconfirmed. TODO item 34 holds a one-key check.

**Reviewed and skipped**

- **Drive formatting** (`38b2cebfa`). It hardens Omarchy's own `format-drive` function. The dotfiles have no `mkfs` or `dd` wrapper.
- **Fingerprint reader detection** (`19fe28340`). FocalTech is added to a vendor list. The reader here is a Goodix `27c6:6594`, already enrolled with fprintd.
- **Browser focus by window class** (`32baee97d`). It changes Omarchy's `omarchy-launch-browser`. The dotfiles have no browser-focus launcher; TODO item 20 covers external links.
- **Quickshell shell changes** (`3edd80310`, `eda4adb32`, `f458b5757`, `40556923f`). The keybindings menu, audio panel, crash dialog and agents panel belong to the Quickshell desktop, which is not installed.
- **Omarchy content and packaging** (`0c230d540`, `d7d69f63d`, `ff6533ee8`, `14b1ee10b`, `1eb7ed873`, `1a3493ce2`, `3b88cbcee`, `90cab2fc8`, `9aad31a99`). Optional app entries, fonts, theme loops, skill renames, the manual and translations. None changes behavior this system shares.

Discussion complete through `3b88cbcee` for this pull.

### 2026-11-24: `3b88cbcee..7427fab86` (188 commits)

The local reflog records a fast-forward at 11:03 CET. All 188 commits were screened: 147 messages and file lists were read, with about 40 diffs, and 41 are translation syncs and merges. Three ideas came out of it.

**Recorded for follow-up**

- **Ly waits about 2 s for Wi-Fi at boot** (`465247f11`). `systemd-analyze critical-chain ly@tty2.service` shows Ly behind `systemd-user-sessions`, `network.target` and `iwd.service`, which takes 2.1 s. Nearly all of that is a `sleep 2` in the iwd drop-in, and no commit records why it exists. `nowait.conf` does not clear iwd's `Before=` as the README says. TODO item 35 audits both before any change.
- **Panel after a suspend with the screen off** (`eb7cfd015`). The monitors power off at 305 s and the machine can suspend with the panel already dark. Whether niri lights it on resume is unknown. Added to TODO item 34 as a second check.

**Reviewed and skipped by the user**

- **Low-battery warning on a charger that cannot keep up** (`a91badb52`, `e0cdfc6de`). `notifiers/power-notify/power-notify.c` warns only when `AC/online` is 0, and its level timer is off while plugged in. With `AC/online=1` and `BAT0/status` Discharging, there is no low, critical or danger notice. Not tested with a weak charger.

**Checked and not applicable**

- **Boot and shutdown helpers** (`7ffd4a996`, `94a8c3c33`, `f38a102a7`, `3aab775bb`, `93a53afa8`, `db5fa1134`). `ufw` and `thermald` are not installed, and the previous boot's journal has no stop-job timeout.
- **Fingerprint packages** (`1bcb85eac`). The system runs stock `libfprint` 1.94.100-2, with no TOD or git variant to protect.
- **Bluetooth firmware unload** (`de35f241a`). The wireless card is a Qualcomm QCNFA765, not a MediaTek MT7925.
- **Symlinked configs, lock files and temp paths** (`eb12b5435`, `2d9c60fbc`, `19db4b759`, `ec17b203f`). The scripts use `mktemp`, keep their locks under `XDG_RUNTIME_DIR` with `flock`, and use no `sed -i`. The one script that rewrites a config, `papis-bib`, already writes through a symlink.
- **Orphaned watchers** (`b1bb225c9`, `4e633234d`). No script in the dotfiles starts a long-lived watcher child. The only `inotifywait` running is `grub-btrfsd`'s, with a live parent.
- **Key-position bindings and dictation** (`67bb5448b`, `1114430ff`, `6adb5fee8`, `cbdf480e6`, `dcb3f8e96`, `1010f2f0b`). These are Hyprland bindings, and the niri layout is plain `us`.
- **Download error on the toast** (`1d7186438`). It changes Omarchy's Chromium yt-dlp host, which has no counterpart here.

**Reviewed and skipped**

- **Omarchy's Quickshell desktop** (agents panel, local models panel, Pi, notifications, clipboard, lock service, launcher scrolling, polkit labels). Quickshell and Hyprland are not installed.
- **Installer, hardware families and regions** (kmscon setup, hostname, Surface, Snapdragon, HP, Yoga, Dell, Intel Mac, Samsung, China mirrors and hidden apps, Game Vibes, fonts, WeChat). They do not apply to a ThinkPad P16s Gen 2 AMD that is already installed.
- **Omarchy's own tooling** (CLI speedups, i18n, test suite, migrations, skill and manual changes, 41 translation syncs and merges). They change Omarchy's commands and documents, not behavior this system shares.

- **Fork-avoidance speedups** (`e3802fd9c`, `98e2adef5`, `9e998d91a`, `f8f9fed54`, `eef578065`). The technique was checked here by measurement on 2026-11-24, warm, from `/tmp`, with hyperfine. `zsh -i -c exit` takes 36.0 ms ± 4.8 ms over 40 runs, and 35.0 ms ± 1.5 ms in a second run, against 2.2 ms for `zsh -f`; `bash -ic exit` takes 2.8 ms. `bash/hardware-readings` takes 41.5 ms over 20 runs, of which `sensors -j` alone is 33.0 ms, so the script adds about 8.5 ms. Nothing is slow enough to gain from it. Not measured: `wob-control` (changes the volume), `cliphist-store-guard` (writes clipboard history), and `status-menu` and `media-menu.sh` (interactive menus). This is a measurement of the scripts named, not of every script.

Discussion complete through `7427fab86` for this pull.

### 2026-11-24: 7427fab86..65d3982b3 (11 commits)

All 11 commits were screened; the memory and slice diffs were read in full.

**Reviewed and skipped by the user**

- **Protect niri and pipewire under CPU or swap load** (`10c65dc6d`). Omarchy gives `session.slice` `CPUWeight=500` and `MemorySwapMax=0`. Here niri and pipewire run in `session.slice` and every shell and app runs in `app.slice`, so the layout matches. CPU pressure `full` is 0, memory pressure is about 0, and `pswpin` and `pswpout` are 0, so there is no measured stall. Not tested under a heavy numeric job.

**Checked and not applicable**

- **zram cap and reclaim tuning** (`3c295f275`). Omarchy moves from `zram-size = ram`, zstd and `vm.swappiness=150` to `min(ram / 2, 8192)`, lzo-rle and swappiness 1. This system already has `ram / 3`, zstd and swappiness 10 (`revisit.md`, accepted 2026-09-06), and has never swapped a page. Omarchy has moved toward the existing choice, not past it.
- **Firefox and Zen updater policy** (`873ffbc84`). The installed Firefox is Arch's package, which has no updater, and Zen is not installed.

**Reviewed and skipped**

- **Hardware and Omarchy-only** (`5dff22538` Snapdragon camera nodes, `f958290c6` Surface iptsd, `6169f05c8` ultrawide mode labels, `a19d38d0a` Quickshell notification icons, `372e1dec9` `omarchy-make-app`, `65d3982b3` Pi defaults, `6ffadc3e1` Gruvbox keyboard backlight, `9233a4b45` Omarchy CI). None applies to a ThinkPad P16s Gen 2 AMD on niri without Quickshell, Pi or Gruvbox keyboard lighting.

Discussion complete through `65d3982b3` for this pull.

### 2026-11-25: `65d3982b3..f767c7a6c` (69 commits)

The local reflog records a fast-forward at 21:26 CET. The review ran in Codex and screened all 69 commits, including 3 merges. This entry was written on 2026-11-27 from that session.

**Recorded for follow-up**

- **Stale `mate-polkit` startup line** (found while checking the polkit prompt change, `5318bdaca`). Niri still launches the removed agent. [TODO item 36](../TODO.md#36-remove-the-stale-mate-polkit-startup-entry). Terminal authorization stays as it is.

**Raised, no decision recorded**

- **Read-only hardware check** (`14504bfd8`). A short checklist for Wi-Fi, audio and the panel in the boot and suspend skill, for use after a kernel update or a bad resume.
- **Lower CPU priority for local model servers** (`c2ea2d87c`). Worth another look if the OCR fallback or the semantic checks make the desktop sluggish.
- **Race tests that wait for an event** (`d4512a755`). The test audit is the place for it.

**Checked and already covered or not applicable**

- Foot already has `workers=4` (`04cd61ae9`, `756adabab`), the DNS fallback rule is in `/etc/nsswitch.conf` (`4056b357f`), and Git finds the packaged `gh` through `PATH` (`3f5694e78`).
- The clipboard race (`de5d1cd61`) comes from reading a list by position. The local picker passes a Cliphist entry ID.
- Most of the other commits belong to Omarchy's desktop, its installer or other hardware.

Discussion complete through `f767c7a6c` for this pull.

### 2026-11-26: `f767c7a6c..7be231846` (45 commits)

The local reflog records a fast-forward at 19:30 CET. The review ran in Codex and screened all 45 commits. This entry was written on 2026-11-27 from that session.

**Recorded for follow-up**

- **Tests that wait for the state they check** (`522d47afe`). Added to TODO item 21.
- **USB microphone onboard processing** (`759535689`, Shure MV7+). A note in `revisit.md` for when a USB microphone is tried.

**Reviewed and skipped by the user**

- **A known-good boot image beside the rollback snapshots** (`c3108ac42`). Every GRUB snapshot entry loads the current files from `/boot`. GRUB and both kernels stay, with no boot change.
- **Clock resync after a clock jump** (`0eaa278b3`). The status menu reads the time on demand.
- **Webcam relay and speaker tunings** (`6c426bf23`, `155c4b4c0`, `a1dda991e`, `82656f6cc`, `27bc9726d`). The webcam is a USB `uvcvideo` device and the speaker profiles are for other laptops.
- **Workspaces left without a monitor** (`2dfb187fa`). The Niri bindings use native workspace actions, and no unreachable workspace is recorded. HDMI disconnect was not tested.
- **An installed Node that provides `nodejs`** (`e0d083ff4`). Arch's `nodejs` is installed; TODO item 26 covers dependency replacement.
- **Polkit prompt layout** (`a30167e00`, `618051603`). Authorization is in the terminal.
- **CLI-installed models in a panel** (`b64e765f6`). The local OCR model is an automatic fallback.
- **Initramfs rebuilds, bar surface size, menu width, keyboard layout table** (`982ea1eb0`, `e33c5a8fe`, `790e82485`, `b982dc919`, `f989b43e9`). No settings package, persistent bar or installer here, and the Fuzzel menus already have fixed widths.

Discussion complete through `7be231846` for this pull.

### 2026-11-26: `7be231846..9c2792f40` (4 commits)

The local reflog records a fast-forward at 19:55 CET. The review ran in Codex. This entry was written on 2026-11-27 from that session.

**Checked, no change**

- **Shure MV7+ controls in the CLI** (`081715b58`). The `revisit.md` microphone note already covers it.
- **Camera panel controls, translations and an ARM package list** (`7f762a75a`, `9c2792f40`, `1b9529000`). The webcam is a USB device and the dotfiles build no ISO.

Discussion complete through `9c2792f40` for this pull.

### 2026-11-27: `9c2792f40..153d177e7` (82 commits)

The local reflog records a fast-forward at 20:06 CET. The range holds 78 non-merge commits and 4 merges. Every non-merge message and file list was read, with the diffs that looked relevant. Later closer looks read about half of the remaining diff; tests, desktop UI code, the large new command files and much of the hardware setup were not read.

**Recorded for follow-up**

- **Idle cost of the Herdr server** (`0c67de009`). Omarchy stopped autostarting it, reporting about 16 wakeups a second while idle; this was not measured here. Herdr 0.9.5 was not running, with no startup line or user unit found. A check was added to [Herdr Milestone 1](herdr-implementation.md#milestone-1-base-config-live). The commit's SSH clipboard fix does not apply while `sshd` is disabled.
- **Battery drain during sleep** (`f7bdd8378`). Kept as an open discussion, with nothing decided: [TODO item 37](../TODO.md#37-discuss-whether-to-measure-battery-drain-during-sleep).
- **Panel self refresh turned off here** (`63695003a`, found on a closer second look). Omarchy turns it on for one Snapdragon OLED laptop; this system disables it with `amdgpu.dcdebugmask=0x10`, with no reason found beyond "an AMD GPU workaround". Nothing decided: [TODO item 38](../TODO.md#38-check-why-panel-self-refresh-is-turned-off).
- **Battery health in `batt`** (`f7bdd8378`). Added to [TODO item 25](../TODO.md#25-align-batt-with-the-status-menus-battery-reporting) with the readings (88.2% around 2026-10-01, 81.1% on 2026-11-27) and a recalibration test that has not been run.

**Adopted**

- **One initramfs success hid another build's failure** (the idea came from reading `0ca92c3c4`, which stops earlier log output from hiding an update's failed build). `config-drift` warned only when a transaction held no success line, so with `linux-lts` built before `linux`, a second build that stopped without an error line read as clean. Each preset build now needs its own success or deliberate skip, an empty preset file warns, and a hook run that printed output without any success warns, with cases that failed before the change. A hook that dies without printing anything is still not seen, because a run that selects no preset is silent and legitimate. Run over the whole pacman log, the only rebuild flagged is the known 2025-11-20 failure.

**Checked: already handled or set differently**

- **Tab-separated readings** (`7f81f1b6b`). `hardware-readings` always fills its five fields.
- **Subscribe before the first scan** (`fd25d608b`). `power-notify`, `mic-notify` and `net-notify` set up their event source before their first read.
- **Closed lid on external power** (`9dfce75c0`). The logind drop-in already sets `HandleLidSwitchExternalPower=lock`.
- **NMI watchdog, journal cap, huge pages** (`f5438c96d`, `9c6677eab`). The watchdog reads 0 and the journal is capped at 200M. Huge pages stay `always`: Omarchy's change targets 8 GiB machines, and this one reports 58 GiB.
- **Power profile on battery** (`67c1fee65`). It configures `power-profiles-daemon`; TLP sets `balance_power` here.
- **Browser video decode, `gh` credential helper** (`43821cb7e`, `e6b8386b9`). No Chromium package, and mpv uses `hwdec=vaapi`. Firefox hardware decoding was not checked: the profile's `media.ffmpeg.vaapi.enabled` is a name the installed Firefox 161 does not contain, so it shows nothing. Git already calls `!gh auth git-credential`.
- **Early-exit pipes** (`518062644`). No `| grep -q` was found on a line in the scripts that use `pipefail`. `check-skills`, `papis-bib` and `papis-add-paper` use `| head -1` without `set -e`. The `fzf` pipelines opened in `gci` and `tmux-cpp-tools` do not lose a selection to an early exit. Nothing was run to provoke the failure.

**Reviewed and skipped**

- **Memory protection, app memory cap, out-of-memory notice** (`dbc3aeaf1`, `0d225171e`, `7f81f1b6b`). Related to the `session.slice` change skipped on 2026-11-24. The cap's size threshold would include this machine, but no kernel OOM kill was found in the journal across all boots back to 2026-09-28, swap was unused, and `systemd-oomd` is disabled.
- **Network and Bluetooth commands** (`03e670714`, `9b1c2f30f`, `c5fbeec6e`, `d360a0b37`). Networking is iwd, Bluetooth is `bluetui`, and no rfkill toggle script was found.
- **Drive automounting** (`fd25d608b`, `b01e8b116`). No `udiskie`; drives are mounted from vifm.
- **Software not in use** (`7abc952fd`, `295e8b28a`, `30831d8b8`, `fa897dc05`, `a1d7fc1a8`, `a43cedd24`, `d461b9261`, `aeda788b6`): mise, CUPS, LibreOffice, Steam, Pi, the headless Chrome look tools and Omarchy's image viewer launcher.
- **`pkexec` reason text and agent resume at login** (`d4779d424`, `8f191d827`). Authorization is in the terminal; Herdr Milestone 3 covers agent resume.
- **Other hardware** (`0d03063cd`, `039b1f0ce`, `4f7e81385`, `8e92b7449` Intel; `c921707f6`, `c304e8ca1`, `44ff2065a`, `4e1ee517e`, `5c799c21e`, `1da3ffdad`, `eac590b60` ASUS, Snapdragon and Anduril; `10287a472`, `06ea210fe` 8 GiB tuning; `9bacda154` camera relay). Wi-Fi power save is already on here.
- **Omarchy's boot loader** (`f75565bab`, `7da256826`, `3c8da43aa`). This system boots with GRUB.
- **Omarchy's desktop shell and menus** (`10870ca48`, `a11b6a601`, `ecd8a5324`, `cbd7139ac`, `438a59c67`, `c1b2b03d4`, `4a2de629c`, `a9f721d93`, `33c2f660f`, `b02dd992d`, `105d18d53`, `37eb0a3bd`, `f5b4db67c`, `5cdb507d2`, `aed2a30ec`). Quickshell and Hyprland are not used.
- **Omarchy's commands and tests** (`c9af681cb`, `960f77263`, `c63f32f7a`, `bacc2acdd`, `e0ac77dc5`, `48f622d08`, `153d177e7`).
- **Translations** (9 commits).

Discussion complete through `153d177e7` for this pull.

### 2026-11-27: `153d177e7..c56cbe923` (11 commits)

The local reflog records a fast-forward at 21:38 CET. The range holds 9 non-merge commits and 2 merges. The diffs were read apart from the panel UI code and most translation files.

**Recorded for follow-up**

- **A package Arch drops can break an update** (`c0987eac7`). No .NET package is installed, and the three foreign packages (`pandoc-bin`, `paru`, `shellcheck-bin`) show no dropped leftover. [TODO item 39](../TODO.md#39-check-whether-to-report-unexpected-packages-from-outside-the-repos).

**Checked and not applicable**

- **Early-exit pipe in the test runner** (`f7e2d873c`). No unguarded case was found in the local scripts that stop on errors; the matching `tmux-cpp-tools` pipelines end in `|| true`.
- **Login screen popups** (`d0e2275ad`). Hyprland under SDDM; the login manager here is Ly.
- **Dell audio workarounds retired** (`12ffcf2c0`). Dell hardware. Removing a workaround once upstream is fixed already applies to TODO items 35 and 38.

**Reviewed and skipped**

- **Agents panel and Chrome offer** (`ea5838709`, `e2559a478`, `7d682ddb3`).
- **Translations** (`6cf7a9324`, `c56cbe923`).

Discussion complete through `c56cbe923` for this pull.

### 2026-12-12: `31e1a0c32..b100d518d` (261 commits)

Two fast-forward pulls, recorded together: 254 commits on 11 December at 20:52 CET and 7 on 12 December at 20:11 CET, with no merges. Every commit subject was read. About 15 commits were opened, several only by message or file list; the other diffs were not read.

The range before this one, `c56cbe923..31e1a0c32` (233 commits, pulled 2026-12-01), has no entry here and was not reviewed.

**Discussed and skipped**

- **Clock resync on reconnect** (`289842397`). `systemd-networkd` is inactive here, so `systemd-timesyncd` probably hears nothing when iwd reconnects. The journal's last line on 2026-12-11 was "No network connectivity, watching for changes" at 09:42, and `timedatectl` reported the clock as not synchronized that evening, with an offset of 2.3 ms. The cause was not confirmed. No wrong clock has been seen.
- **Keyring refresh racing an update** (`35f3e12f2`). The weekly timer is active and `sysup` does not pause it. The damaging window is a rename inside GnuPG, and no stray `pubring.kbx` was present. A `config-drift` check for that file was offered and skipped too.
- **Lid-open wake** (`8337222b1`). Specific to Hyprland's lid handling; no wake problem is recorded here, and none was tested.
- **Sudo authorization lost during an update** (`b0365a626`).
- **Test mock and review rules** (`bcf1ec892`, `0cd95031a`, `a32547775`). Adding the side-effect-free mock rule to the standing test rules in `TODO.md` was offered and skipped.
- **Timezone suggestion after connecting or waking** (`f31299def`). Asks a remote service for the network's timezone; `timedatectl set-timezone` covers the occasional trip.

**Checked and not applicable**

- **Kernel that refuses hibernation** (`62016a139`). `/sys/power/state` lists `disk` and lockdown is `none`.
- **Speaker balance, Wi-Fi scan before a speed test, `zoxide` on `cd`** (`9d4db7841`, `b631a2b4f`, `13c9bbf45`). Judged not to fit this setup; none was tested.

**Screened, not discussed with the user**

- **Everything else.** Boot loader and Secure Boot, TPM unlock, the lean Tiny session, the Hyprland and Quickshell desktop, hardware this machine does not have, games, translations, the manual and CI.

Discussion complete through `b100d518d`.

### 2026-12-16: `b100d518d..308f72900` (335 commits)

Fast-forward at 21:37 CET. Screened the subjects and changed-file lists for the full range, including 62 merges and 24 translation updates. Read relevant diffs and compared them with the dotfiles, package metadata and selected system readings. No live behavior tests were run.

**Recorded for follow-up**

- **Disk swap active only during hibernation** (`636d11a4e`). [TODO item 8](../TODO.md#8-hibernate-at-critical-battery) records Omarchy's on-demand activation, its later failure point when the image does not fit, and the comparison with always-active low-priority swap after encrypted manual resume is proven.
- **A dropped repository package appears in the AUR** (`f6c938cb4`). [TODO item 39](../TODO.md#39-check-whether-to-report-unexpected-packages-from-outside-the-repos) adds an isolated `paru` scenario with and without a same-name AUR entry. The three foreign packages observed were the expected `pandoc-bin`, `paru` and `shellcheck-bin`.
- **Separate display for optional Herdr GUI checks** (`f9e9a9ad7`, `007f56cdf`). [Herdr Milestone 1](herdr-implementation.md#milestone-1-base-config-live) records on-demand isolation for automated theme checks in foot.
- **Guarded undo for untracked live config** (`42f215790`, `630bad031`). [AGENTS.md](../AGENTS.md#live-configuration-and-installation) now covers recording the prior state, verifying the edit and checking for intervening changes before restore.
- **Stage a download beside its destination** (`c7aea2bc4`). [TODO item 17](../TODO.md#17-guard-stale-results-and-overlapping-writes) records same-filesystem staging for Google Docs sync-back and verification after interrupted downloads.

**Discussed and left as-is**

- **USB-C power detection and fingerprint wake** (`348a4c435`, `031abc96b`, `8ba17ec2d`). Keep `power-notify`. The existing hibernation, fingerprint recovery and locked-screen TODOs cover the relevant local behavior. USB-C transitions and fingerprint unlock were not tested.
- **Picker cancellation and stale GUI targets** (`2d733b48f`, `92bc89868`). TODO items 30 and 33 already cover the analogous local cases.
- **Captive portals and Android screen control** (`6dbbcd884`, `aca654492`, `5d0c093ca`, `4f2a35879`). Keep iwd and the existing phone text-sharing plan.
- **Session lifecycle, memory and NVMe behavior** (`2af05b70b`, `b6c8c13cb`, `2b15f18dd`, `cc35ce89e`). Keep the isolated Niri login and existing resource settings. NVMe reported `none` and zram was unused at the time of the check.
- **Failed update checks, installer mappings and privileged test isolation** (`bc4e03a2b`, `370611fef`, `95bbc1ebc`, `bcb92bcc5`). The mirror check already reports probe failure, installation rules require mappings, and TODO item 21 covers accidental live-system effects in tests.
- **Final pass.** Active audio-port handling (`fc1dfd30d`, `b1f701195`), notification write retries (`6fbd698ed`), terminal reload targeting (`c0f72f583`) and locale-independent command validation (`1453e720f`) produced no additional change. The remaining desktop, boot, hardware, Voice, games and translation work produced no local adoption candidate.

Discussion complete through `308f72900` for this pull.

### 2026-12-21: `308f72900..88171d050` (199 commits)

Fast-forward at 09:48 CET. Screened subjects and changed-file lists for all 199 commits, including 58 merges and 12 translation updates. Read relevant diffs, compared local source and package/configuration state, and used shell substitutes for the `sysclean` handoff and `wob-control` failure checks. No live cleanup, upgrade, audio change or desktop test was run.

**Recorded for follow-up**

- **Validate maintenance arguments before making changes** (`f4a154927`, `fd6848166`). [TODO item 42](../TODO.md#42-reject-invalid-arguments-before-maintenance-changes) prioritizes `sysclean`, then both dotfiles installers, with the Zsh plugin updater and `vr` lower priority. A stub confirmed that help, a mistyped flag and an extra operand currently reach the shpool handoff.
- **Resolve an older runtime during the upgrade** (`882c10928`). [TODO item 26](../TODO.md#26-investigate-sysup-dependencies-across-upgrades-and-partial-failures) adds an isolated fixture for an app that still needs a runtime moved to a versioned package. Test resolution and failure reporting before later cleanup could run. Pinta and .NET were absent locally.

**Discussed without a new TODO**

- **Preflight Herdr layouts** (`ed323953f`) and **keep rollback under the write lock** (`f8b80c269`). Herdr Milestone 5 already calls for no half-built layout when an agent executable is missing. TODO item 17 already calls for a lock across bibliography updates and staging Docs downloads before replacement.
- **Browser sign-in from an isolated home** (`a0b18be7c`) and **approval tied to a specific desktop action** (`00c298237`, `4d75d999e`). Keep these techniques for a demonstrated isolated login issue or future agent control of the live desktop. TODO item 20 concerns which Firefox window receives a link. The Herdr plan only uses automation in a disposable GUI test session.
- **Fingerprint feedback and PSR** (`950c0ec74`, `88171d050`). Keep swaylock and the current AMD boot flag. TODO items 15 and 38 already cover the relevant recovery and display measurements.
- **Wi-Fi defaults and reconnect** (`8ae575269`, `73a9cb057`, `0e68d4fc9`). Live and tracked configs request Germany, the time zone is Europe/Berlin, and iwd already recovered automatically in the logged router-drop case. The Intel BE211 power-save change targets a different adapter.
- **OSD return status** (`be4bf5620`). A stub confirmed `wob-control` returns success for an unsupported argument and after a failed volume adjustment when the display step succeeds. Discussed as low priority.
- **Disk image and file-share input validation** (`0e9f6037c`, `e90ced9af`). No matching raw disk-image writer was found. TODO item 19 is about text sharing, and LocalSend is absent.
- **Remove the active theme and bridge multiple tailnets** (`8c31a0dee`, `3cb8b6154`). The local theme toggle selects between two tracked variants. Tailscale is absent, and no need for two simultaneous private networks was identified.
- **Voice model readiness** (`5827a9bc5`). Local `dictate` already downloads missing models on demand and retains recorded audio on model failure. A distinct download message may be useful if cold-start feedback becomes confusing.
- **Remaining groups.** Omarchy's Quickshell/Hyprland menus and overlays, Gemini account tooling, agent desktop and voice integration, game handling, Apple/ASUS/Snapdragon hardware changes, documentation and translations yielded no additional local adoption candidate.

Discussion complete through `88171d050` for this pull.

### 2026-12-27: `88171d050..412fc7bde` (319 commits)

Fast-forward at 20:10 CET. Screened the subjects and changed-file lists of all 319 commits, including 49 merges and 50 translation updates. Read the diffs of about 20 that looked transferable and compared them with the dotfiles, `pacman.log` and mako's source. No live notification, audio, keyring or desktop test was run.

**Recorded for follow-up**

- **Match a notification click to the sender by PID before its name** (`e7ed59e21`, `49161bd3b`, `61fbe3809`, `4b6393720`). A window with the same name as the sender could take focus first, so Omarchy now matches by PID and falls back to app name or desktop entry only when no window has that PID. [TODO item 33](../TODO.md#33-return-to-the-window-that-sent-a-notification) already carries the exact Niri window ID, which needs no guess; it now records the same PID-first order for a sender that cannot supply one. `niri msg -j windows` reports each window's `pid`.

**Discussed and skipped by the user**

- **Check that the Arch signing keys are trusted after an update** (`4d9abe893`). Omarchy repopulates a keyring whose keys lost trust and verifies the result. Here `archlinux-keyring` was last upgraded on 2026-12-05, and `pacman.log` holds no unknown-trust or invalid-signature line. The pattern is pacman's message text as known from its source, not a line seen in this log. The keyring itself was not inspected. The check would run as root on every update for a failure that has not occurred here.
- **Transcribe saved audio and video** (`ab0883149`). It needs `whisper.cpp`, which is not installed, and a model download.

**Checked: already handled or set differently**

- **Urgency decides how long a notification stays** (`5c7bdc34c`). The Mako config already maps low to 6 s, normal to 10 s and critical to no auto-dismiss. Critical notifications match the `[urgency=high]` section: mako 1.11.0, the installed version, reads `high` as `critical` and compares the urgency exactly. This was read from mako's source, not tested on the desktop.
- **Help and argument handling** (22 commits, `412fc7bde` to `1a6f81ce1` and `15faa31c1`, `45600c3d5`). TODO item 42 already covers `sysclean`, both installers, the plugin updater and `vr`. Omarchy prints usage to stderr and exits 1; item 42 keeps exit 2 to match `sysup`. Its one value check, a name allowed against a fixed list (`2658b64d0`), matches the `vr` name check already planned there.
- **Volume above 100%** (`cd697e5ce`) and **progress validation for the on-screen display** (`b6413bf0e`). `wob-control` caps raising at 100% (`wpctl set-volume -l 1.0`) and computes the values it sends to wob.
- **Fixed names in `/tmp`** (`7d1165894`). The only `/tmp` path left in the scripts is a `mktemp` template in `bash/tmux-cpp-tools`.
- **OpenCode usage collectors** (`835cd50e5`, `8cacf4fdd`, `9fd2ee791`, `508130fcf`, `5444d73ae`, `984702958`, `fb436ae5d`, `806b54852`). Nothing in the dotfiles reads `opencode.db`.
- **Translated picture-in-picture titles** (`8b3efdbe0`). Firefox here has no language pack or locale override, so the English title matched by the niri rule is expected to hold. Not checked live.

**Reviewed and skipped**

- **Kyber scoped to non-rotational disks** (`06c4b7aeb`). The decision of 2026-09-28 to keep `none` stands.
- **Balanced CPU floor** (`1a7edf967`). It concerns efficiency cores on Apple Silicon.
- **Recording output folder** (`ef1c2cd9e`, `c42f5a83b`). Recordings go to a fixed directory under `$HOME`.
- **Test isolation** (`edf3e1245`) and the test race fixes (`b138f8af8`, `5e6f0e2de`, `3beebc2d5`, `6960d8e87`, `84bb7a820`, `683050018`). The polkit fix concerns a Quickshell test shell; no local test starts a polkit agent. TODO item 21 already holds the lesson about waiting for the state a test checks.
- **Dictation and local voice models** (`0b30f8786`, `f0f2c5af1`, `03ffe599d`, `e0aac9e9d`, `f105568fe`, `65f8e7022`). The toggle dictation decision stands, and the voice model message was discussed on 2026-12-21.
- **Package swaps that keep the session alive** (`30b046fdd`, `6b8186956`, `3f32059a6`). TODO item 28 covers the local notice for replaced binaries.
- **Wi-Fi power save** (`79890e73a`, `a6e9146ba`, `d5d541528`). Other adapters; power save is already on here.
- **Remaining groups.** Themes, cursors, screensavers, startup sounds, the dock, the window list and Theme Studio; the agents desktop, accounts and installers; the install and remove menus; Omarchy's boot loader and Secure Boot; the removed Android phone control; hardware this machine does not have; the manual, CI and translations.

**Closer look (same day):** the remaining commits were read again by changed-file list and diff, outside the desktop shell and the manual.

- **Memory that the AMD NPU driver locks** (`a20789dd7`). `amdxdna` counts the memory a model uses as locked, so Omarchy lets a user's services ask for 2 GiB where 8 MiB is the default. Here the module is loaded, but no local model runs on the NPU: the OCR fallback and the commit-time semantic scan use the GPU through Vulkan and work under the current limit. Nothing changed; the limit is the first thing to check if a model ever runs on the NPU.
- **No further candidate.** `bin/`, `etc/`, `install/`, `migrations/` and `docs/` added nothing beyond the items above. `default/computer`, `cmd`, `default/studio`, `default/games` and `default/phone` are Omarchy Cloud, the theme engine, Theme Studio and the removed phone control.

Discussion complete through `412fc7bde` for this pull.
