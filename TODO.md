# TODO

Open work and decisions that need the user. Planning clarified 2026-09-11; renumbered again on
2026-09-16 when the test runner was delivered and closed. Item 4, the ath11k regulatory-domain
error, was closed to `revisit.md` on 2026-09-18 once 5GHz was tested and the error confirmed
cosmetic. Item 5, removing `mate-polkit`, was run by the user and closed to `revisit.md` the
same day. Item 4, Alt+p resolving citations from refinery, was built and verified 2026-10-02 and
closed to `revisit.md`; item 6, review copies for four imported books, was delivered 2026-10-02
by refinery's `--from review` stage (see `skills/papers-and-pdfs/references/convert.md`); item 9,
screenshot annotation, was delivered 2026-10-04 with Flameshot on Shift+Print; item 13,
sysup's yts step for the C++ rewrite, was reviewed and merged 2026-10-09 and proven by the
user's `sysup` run the same day (see `docs/architecture/zsh.md`); item 2, an editor + agent
tmux layout, was removed 2026-10-23, superseded by the Herdr migration
(`docs/herdr-implementation.md`, Milestone 5). The remaining numbers are kept. Accepted
findings remain in `revisit.md`; the runner's dropped follow-on scope is recorded there.

Off-machine backup remains deferred.

| Item | Status | Next requirement |
|---|---|---|
| 1. Off-machine backup | **Deferred by the user** | Explicitly reopen, then choose destination and scope |
| 3a. Sensitive-site Tridactyl rules | **Closed 2026-10-02, verified** | — |
| 3b. Tridactyl workflow review | **Closed 2026-09-16, no action** | — |
| 3c. Firefox containers | **Closed 2026-09-16, no action** | — |
| 5. Move useful study-library books into papis | Open 2026-09-27 | User picks the books |
| 7. Router drops wifi every ~8 h | Found 2026-09-29 | Check the router's schedule |
| 8. Hibernate at critical battery | Requested 2026-12-01 | Verify disk-backed resume, then choose a safe trigger and threshold |
| 10. Evaluate pv, entr and strace | Open 2026-10-02 | Audit usefulness, overlap and dependency cost |
| 11. Install qalc and VisiData for the study books | qalc installed 2026-10-04 | Install VisiData with `uv tool`, then try both |
| 12. Python venv for the study-book experiments | Open 2026-10-03 | Pick which venv, then install |
| 14. Image viewer and Qt icon theme | Viewer chosen 2026-11-14 (phototonic); icon theme open | Set the Qt icon theme |
| 15. Fingerprint recovery after resume | Installed; hardware verification pending | Several normal cycles, including an active scan; check fingerprint and password unlock |
| 16. Offline PDF signatures | Explore; no implementation yet | Compare established tools with a small Sioyek integration |
| 17. Stale results and overlapping writes | Code findings; live reproduction pending | Guard header/source switching, bibliography updates, and Docs sync-back |
| 18. External text and download limits | Code findings; implementation pending | Four guards for notifications, OCR responses, Docs terminal text, and mirror downloads |
| 19. Phone clipboard link | Open 2026-10-16; user will build their own | Design a light PC-to-phone (and back) text path |
| 20. External browser links | Planning; implementation pending | Establish Firefox delivery and focus behavior across windows |
| 21. Test usefulness and reliability | Future audit | Inventory coverage, measure sequential suite durations, fix known gaps and propose standing test rules |
| 22. Bounded Vifm image previews | Investigation only | Measure decoder costs, then choose a preview policy |
| 23. Timed notification snoozing | Investigation only | Explore Mako modes and transient timers; preserve critical alerts |
| 24. Claude release cleanup | Investigation only | Establish active-session risks and choose a retention policy |
| 25. Consistent battery reporting in batt | Planned; battery health added 2026-11-27 | Align estimates and state labels with the status menu, show battery health, and run the recalibration test |
| 26. sysup upgrade lifecycle | Investigation only | Test dependency replacement, partial failures and recovery reporting |
| 27. ptipython in the venv, with preloads | Open 2026-10-27; after Herdr Milestone 0 | Pick the venv, measure startup, then install |
| 28. sysup restart and reboot notice | Planned 2026-11-07 | Build a read-only end-of-run notice; two rclone mounts already run a replaced binary |
| 29. Screen power-off on the display key | Planned 2026-11-07 | Confirm Fn+F7 reaches niri as `XF86Display`, then replace `Mod+Shift+O` |
| 30. Clipboard picker overwrites the clipboard on Esc | Found 2026-11-07; user reports it has happened | Reproduce, then copy only when a selection was made |
| 31. lazygit diff pane in foot's light theme | Found 2026-11-12; not checked live | Drop `--dark` and look; pass the theme in if delta cannot detect it |
| 32. sysup new-dependency report | Requested 2026-11-15 | Plan a read-only list of packages an update newly pulled in |
| 33. Return to the sender's window | Opened 2026-11-19. Follow-up to [issue #2](https://github.com/FarhadManiCodes/dotfiles/issues/2) | Identify where the sender gets the Niri window ID |
| 34. Locked screen after a media key or resume | Opened 2026-11-20; resume check added 2026-11-24 | Press a locked-screen media key once the panel is dark, then suspend with the panel off; see whether it blanks again and lights on resume |
| 35. Ly waits 2 s for iwd at boot | Opened 2026-11-24 | Audit what the iwd `sleep 2` and `nowait.conf` are for, then decide; no change before that |
| 36. Stale mate-polkit startup entry | Opened 2026-11-25 | Remove the missing executable from Niri startup and update the related docs |
| 37. Battery drain during sleep | Opened 2026-11-27 as an open discussion; nothing decided | Check whether it is worth measuring, then discuss |
| 38. Panel self refresh is turned off | Opened 2026-11-27; nothing decided | Find why `amdgpu.dcdebugmask=0x10` is set, check panel support and measure idle draw; no change before that |
| 39. Packages from outside the repos | Opened 2026-11-27; low priority, nothing decided | Check whether `config-drift` or `sysup` should report an unexpected one |
| 40. Standalone pacman check sees only the last transaction | Opened 2026-11-27; nothing decided | Choose how far back a standalone `config-drift` run looks, then test it |
| 41. Pre-transaction hook output is misplaced | Opened 2026-11-27; nothing decided | Start each transaction block where pacman starts it, then test with the snapshot hook |
| 42. Reject invalid arguments before maintenance changes | `sysclean` guarded 2026-12-27, on `fix-sysclean-arguments`; the rest open | Guard the installers, Zsh plugin updater and virtualenv removal helper |
| 43. Remove the `linux-firmware-atheros` hold | Held 2026-12-27 at 20261124-1 | Wait for a fixed release, then upgrade and cold-boot test before removing `IgnorePkg` |
| 44. Two boots stopped in emergency mode because `/boot` did not mount | Found 2026-12-27; cause unknown | Check whether it recurs; if it does, find what removed `vfat` support before the mount |

## 1. Off-machine backup

**Deferred by the user 2026-09-07.** Revisit later; no implementation now.

**Problem:** snapshots share the data's filesystem. They protect against mistakes, but cannot
recover a lost or failed disk. See `docs/architecture/btrfs.md`.

**Deliverable when reopened:** recover irreplaceable data after losing the laptop, using
credentials available independently of it, with a demonstrated restore.

**Decisions needed:** destination and capacity/cost; data to include, including outside home;
acceptable data-loss window and retention; where to keep recovery credentials.

**Implementation sequence after those decisions:**

1. Inventory intended data, filesystem boundaries and regenerable exclusions. Define a
   consistent database-backup method if database data is included; backing up home alone does
   not cover separate Postgres storage.
2. Back up a small sample with restic, restore into a separate directory, and compare contents.
   Exercise recovery using independently stored credentials before broadening coverage.
3. Add scheduling, retention, maintenance and failure reporting after restore works. Test
   absent destinations, failed uploads and stale last-success reporting.

**Done when:** a recovery exercise succeeds, intended data is covered, and partial or failed
backups cannot appear as complete success. Document recovery as well as routine operation.

**Feasibility:** technically straightforward; destination, data scope and recovery arrangements
are the unresolved dependencies. The user must explicitly reopen this deferred task.

**Design constraints:** `~/projects/omarchy/plans/backup.md` is a revision-2 reference, not the
required feature scope. The parts that transfer:

- **restic**, and specifically **not `rclone sync`** — which mirrors deletions and ransomware
  to the destination, and whose versioning is provider-side or a `--backup-dir` hack. rclone
  stays the right transport for `~/Cloud` and the wrong basis for a backup.
- **`--one-file-system` is load-bearing on this machine.** `~/Cloud/gdrive` and
  `~/Cloud/Dropbox` are FUSE mounts under `$HOME`; without it a backup walks into them and
  pulls the whole Drive down through FUSE. What one stray `du` on an rclone mount already cost
  is recorded in `docs/architecture/niri.md`, "Sleep hooks". Verify intended coverage: needed
  data across filesystem boundaries requires an explicit plan.
- **State the threat model before the feature**, the way the rclone `combine` note already
  does: this defends against disk death, theft and deletion found late. It does **not** defend
  against malware running as this user, because the machine holds credentials that can delete
  from the repository.
- A local destination must **verify the target filesystem's UUID before writing**, or an absent
  USB disk silently gets a backup written into an empty mountpoint on the root filesystem.
- Notification policy worth stealing regardless: a single failed run is silent, no success in
  24 h warns once and then weekly. A one-shot warning lets a dead credential rot for months.
- Two systemd details that cost a debug session each: `Persistent=true` only works on calendar
  timers, and **pause must not be a unit condition** — a `ConditionPathExists`-gated unit never
  runs while paused, so it can never notice the pause expiring.

Interacts with the NVMe health check now in `sysclean` (`docs/architecture/sysclean.md`) — a
disk-health warning is only actionable if there is somewhere to restore from, which is why its
warning path points here.

## 3. Firefox items

Moved from `firefox/firefox-notes.md` on 2026-09-09. These are independent tasks; browser
preferences remain documented there and tracked Tridactyl settings in `tridactyl/tridactylrc`.
3b and 3c closed 2026-09-16 and 3a on 2026-10-02; nothing under this heading remains open.

### 3a. Sensitive-site Tridactyl rules — closed 2026-10-02

**Decided 2026-09-18, verified by the user 2026-10-02.** `blacklistadd` (avoid shortcut
interference; the content script still runs and a few keys stay bound) for the user's
Sparkasse branch (wildcarded in `tridactylrc` as `https://www.sparkasse-*.de/*` rather than
named literally, since this repo is public), `https://app.n26.com/*` and
`https://passwords.google.com/*`. Live via the existing symlink. The user reloaded Tridactyl
and confirmed each login flow works.

**Mechanism note kept for a later change:** Tridactyl 1.25.0 describes `blacklistadd` as a
DocStart autocmd entering ignore mode, so `<C-o>`, `<S-Insert>`, `<S-Escape>`, `<AC-Escape>`
and ``<AC-`>`` remain bound. A more thorough disable is `seturl <url-regex> superignore
true` (see [Tridactyl's documentation](https://github.com/tridactyl/tridactyl)); switch only
if a site misbehaves.

### 3b. Tridactyl workflow review — closed 2026-09-16

**Problem:** "deep-config session" has no defined outcome. Existing settings already cover
search engines, hints, tabs, editor integration and reading/media shortcuts.

**Resolution:** asked the user for three recurring annoyances or missing actions; there are
none. The item traced back to `docs/omarchy-comparison.md` rather than an observed problem in
this config. Current Tridactyl config retained as-is. Reopen only if a concrete friction point
shows up in normal use.

### 3c. Firefox containers — closed 2026-09-16

**Use case (2026-09-16):** separate personal from work sessions. Manual container selection —
no automatic per-site assignment, so the Multi-Account Containers extension is not needed.

**Evidence re-verified 2026-09-16** (profile `g9208rug.default-release`, the `Default=` profile
in `profiles.ini`, Firefox not running while inspected): Multi-Account Containers is still not
installed. `containers.json` already defines the four native identities — Personal (`id 1`),
Work (`id 2`), Banking (`id 3`), Shopping (`id 4`) — via `contextualIdentities`, Firefox's
built-in feature, not the extension. `privacy.userContext.enabled` is unset (defaults off), so
the "Open New Container Tab" option is currently hidden from the `+`/right-click menu.
`privacy.userContext.extension` is `tridactyl.vim@cmcaine.co.uk`. Installed extensions: uBlock
Origin, Proton VPN, DownThemAll!, Tridactyl (all active), Catppuccin Latte · Mauve theme
(inactive).

**Decision:** flip `privacy.userContext.enabled` to `true` (added to `firefox/firefox-notes.md`
about:config table). No extension install, so no Tridactyl link-interception question — manual
selection doesn't touch link-opening behavior.

**Verified 2026-09-16 (user, interactive):** enabled the pref, confirmed Personal/Work cookie
separation, confirmed both container tabs survive a full restart, confirmed Tridactyl hinting,
tab open/close/switch behave normally with containers in use. No extension needed.

## 5. Move the useful study-library books into papis, then drop the copy

**Opened 2026-09-27** when `book-resources` (Mod+z) was deleted. Mod+z is now
`papis-fuzzel --books`: the papis picker filtered to entries tagged `book`, so a book
shows there only if its papis entry has the `book` tag (all 14 current books do).

**What is left:** `~/.local/share/study-library`, a static copy of Drive's `FAU/Library`
(21 files, newest 2026-05-16, no sync). The user picks which books are worth keeping;
Gottschling (Discovering Modern C++) and Meyers (Effective Modern C++) are already in
papis. Add the rest with a `book` tag plus the folder's topic as a tag (`control`, `cpp`,
`hpc`, `linear-algebra`, `math`, `multiscale`, `numerical-methods`, `PDE`).

Nothing reads the copy any more: `fbook`/`rgbook` (`zsh/functions/pdf.zsh`, mirrored in
`bash/vifm-pick`) search the papis library since 2026-09-27.

**Done when:** the kept books open from Mod+z and `~/.local/share/study-library` is deleted.

## 7. The router drops wifi every ~8 hours

Found while fixing `net-notify` (2026-09-29). Since at least 2026-09-18 the 5 GHz access
point (BSS `dc:a6:33:87:41:fb`, SSID Vodafone-6139) deauthenticates the laptop at about
05:10, 13:15 and 21:15, drifting a couple of minutes later each day. Reason 3,
`DEAUTH_LEAVING`, means the access point itself is going away, not a client problem. The
first reconnect attempt times out, and wifi is back after 20-90 s, usually ~44 s. That is
most of the 27 drops logged while the machine was awake that month.

Check the router for a scheduled restart, a WiFi on/off timer, or automatic 5 GHz channel
changes. It is the router's behaviour, so there is nothing to change on this machine.
`net-notify` reports these drops as they happen. To see the pattern:

```bash
journalctl -u iwd --since -7d | grep 'from_ap: true'   # the router's drops; resume drops say false
```

## 8. Hibernate at critical battery

Found while redoing `power-notify` (2026-09-29). The firmware's battery alarm (`BAT0/alarm`,
3791000 µWh = 5%) makes the kernel wake a suspended laptop when the charge crosses it:
measured with an alarm set just below the charge, which woke the laptop from s2idle about
4 min later, without a lid event (EC interrupt, IRQ 9). This is the firmware and kernel
default, with or without `power-notify`. There is no hibernation here (swap is zram only),
so the wake has nothing to save: in a bag it only shows the danger notice to nobody, and
lid-closed re-suspend after this kind of wake was not tested.

Keep the battery device's wakeup setting
(`/sys/devices/pci0000:00/0000:00:14.3/PNP0C09:00/PNP0C0A:00/power/wakeup`) enabled
so the firmware alarm can wake the suspended laptop for hibernation. Keep the 5% alarm
during testing. `power-notify` also reads it.

**Requested 2026-12-01.** Hibernate automatically on critically low battery to preserve the
session, including when the laptop reaches the threshold while suspended with the lid closed.

**To investigate.** Choose encrypted disk-backed swap (for example a LUKS resume device, so the hibernation image does not land on unencrypted disk) and verify a manual hibernate/resume with the
current Btrfs and GRUB setup first. Then check whether the existing 5% firmware wake leaves
enough charge to write the hibernation image under a realistic workload. Choose the automatic
trigger and threshold from that evidence, including the path while the laptop is awake.

**Swap activation option from Omarchy (2026-12-16).** Omarchy marks its disk swapfile `noauto`
in `fstab`. A systemd unit enables it before hibernation and disables it after resume if the
unit enabled it, leaving normal operation on zram alone. A logind drop-in bypasses the early
hibernation memory check because the disk swapfile is still inactive at that point. An image
that does not fit can therefore fail later, after the hibernation request has been accepted.
See [Omarchy commit `636d11a4e`](https://github.com/basecamp/omarchy/commit/636d11a4e577234b3f72d1c9db45d6fcab0277fb).

After proving encrypted manual resume, compare always-active low-priority disk swap with
on-demand activation. For the on-demand option, verify swap activation and cleanup after
resume or failure, and check how insufficient image space is detected. Use the existing
failure criteria below to judge whether the 5% wake leaves enough charge for the fallback.

**Acceptance criteria.** A controlled low-battery test while awake and one while suspended
with the lid closed both hibernate on battery at the proposed threshold. Under a realistic
workload, verify that the available charge leaves a margin to complete the image write
before battery cutoff. In each test, connect AC and power on the laptop, then verify that
the session resumes. Recheck AC immediately before submitting the hibernation request.
Cancel the pending action if AC is present at that point, including after a wake from
suspend. Once the system accepts the request, let hibernation finish even if AC is
connected during the image write. After cancellation, re-arm when AC is disconnected
and check the battery and sleep inhibitors immediately. At critical charge, submit one
request if sleep is allowed. If an inhibitor still blocks sleep, defer the request until
it clears and recheck AC and battery state then. The trigger stays armed for future crossings.

Arrange to observe the outcome before submitting each hibernation request. Follow the
queued operation through its systemd job and service result. If it fails while the
machine is still on critical battery, log the failure and request an orderly shutdown
when permitted. Establish protection against competing sleep requests as part of the
failed job's transition to shutdown. It must already be in force as the hibernation
job ends and stay in force through acceptance of shutdown. The
[power menu](docs/architecture/niri.md#power-menu-shutdown-protection) documents the
sleep, idle and lid-switch protections to preserve during the handoff. Recheck AC before
submitting shutdown, respect existing inhibitors and release the handoff's protection
on cancellation or failure. Keep automatic hibernation disabled until the transition
can be demonstrated on this system.

Test two failures after submission succeeds. In one, the hibernation service fails before
the image write starts. In the other, the image write fails and returns control while
power is available. Verify that each failure is logged and the laptop completes orderly
shutdown before battery cutoff, including with the lid closed. Validate enough reserve
at the chosen threshold for a failed attempt followed by shutdown. Run separate tests
with a lid-triggered and an explicit suspend request arriving as the failed hibernation
job ends, before any follow-up handler can acquire protection. Verify that the machine
completes shutdown without entering suspend.

Handle a request rejected before the image write starts. Log the rejection and issue a
critical notification explaining why hibernation was blocked and asking the user to
connect AC. If a sleep inhibitor caused the rejection, defer automated power-state changes
until it clears. On clearance, recheck AC and battery state and retry once if the machine
is still on battery at critical charge. For other rejections, use the same protected
shutdown handoff if permitted. If the retry is rejected or shutdown is blocked or fails,
report the blocked state and wait for the next re-arm event. Cancel a pending retry or
shutdown if AC returns before submission.

Test a rejection with a held sleep inhibitor. Verify that the inhibitor stays in effect,
the warning is delivered, and no retry or fallback runs while it is held. Release it and
observe one retry on critical battery. If that retry is rejected, verify that subsequent
battery updates do not trigger another attempt. Repeat with AC connected before release
and observe that the pending retry is cancelled. Then test unplugging AC again while
charge is still critical and the same inhibitor is held. Verify that re-arming sends
no request while blocked and that releasing the inhibitor allows exactly one request.
Also inject a rejection unrelated to inhibitors and verify that the laptop completes
the permitted shutdown.

## 10. Evaluate pv, entr and strace

**Requested 2026-10-02.** Look at `pv` for progress and throughput reporting in data
pipelines, `entr` for rerunning commands when selected files change, and `strace` for
diagnosing system calls, failed file access and subprocess behavior.

**Audit scope:** identify concrete uses in the current workflow, compare with existing tools
and scripts (including `inotify-tools`), and check package size plus any additional
dependencies. Try representative examples before deciding which tools are worth installing.

**State 2026-10-04:** `pv` is installed for the trial; `entr` and `strace` are not.
`inotify-tools` is already installed, so it is the baseline for the `entr` comparison.

**Done when:** record an evidence-backed keep-or-skip decision for each tool and the reason.

## 11. Install qalc and VisiData for the study books

**Requested 2026-10-03.** Two small tools for reading DDIA and *Fundamentals of Data
Engineering* (`~/projects/DDIA_study`, `~/projects/DataEngineering_study`):

- `libqalculate` (16 MB, ships the `qalc` command) for unit-aware sizing arithmetic such
  as `1 TB / (200 MB/s) to hours`. `numbat` is the smaller alternative; `qalc` was preferred
  for its larger unit database. **Installed 2026-10-04**, with `qalculate-qt` (4 MB on top of
  Qt libraries already present) as the GUI.
- `visidata` for browsing CSV, JSON, SQLite and Postgres, installed as a uv tool rather than
  from pacman, like `jupytext`: `uv tool install visidata --with pyarrow`. Parquet needs
  `pyarrow` in the environment `vd` runs from, so it goes into the tool's own environment
  and `vd` reads Parquet from any directory. `sysup` upgrades uv tools.

Skipped on purpose: Miller (overlaps DuckDB, no Parquet), Graphviz (the books carry their
own figures; revisit if redrawing topologies), `qalculate-gtk`.

**Done when:** `uv tool install visidata --with pyarrow` has been run and `qalc` and `vd`
both open, `vd` on a Parquet file.

## 12. Python venv for the study-book experiments

**Requested 2026-10-03.** Libraries for small experiments while reading DDIA and
*Fundamentals of Data Engineering*, not system tools:

- `pyarrow`, `fastavro`, `protobuf`: write one record as Parquet, Avro and Protobuf and
  compare the bytes with `xxd` (DDIA ch. 5). VisiData has its own `pyarrow` (item 11), so
  this venv is only for the experiments.
- `numpy`, optionally `matplotlib`: simulate tail latency and why averaging percentiles is
  wrong (DDIA ch. 2).
- Later, optionally `dbt-duckdb`: local transformation practice against DuckDB.

**Decide:** which of the three environment locations to use; read `skills/python-venv`
first and do not create a new environment as a side effect. Nothing is installed yet.

**Done when:** the packages import from the chosen venv and one encoding comparison runs.

## 14. Image viewer and Qt icon theme

**Raised 2026-10-05**, while moving off GTK4. The two are linked: any Qt viewer shows its
menu and toolbar icons from the system icon theme, and Qt applications here have none yet.

**Image viewer — decided 2026-11-14.** `gthumb` 4.0 moved to GTK4 and libadwaita, so
`phototonic` (Qt6 and exiv2 only; Thomas Lübking's maintained fork, release 3.3.0 on
2026-10-30) now opens BMP, GIF, JPEG, PNG, SVG and ICO from `mimeapps.list`, and crops
(Shift), rotates (Ctrl), flips, scales and saves. WebP and AVIF go to Firefox; TIFF, HEIC
and HEIF were dropped rather than install `qt6-imageformats` (jasper, libmng, and it keeps
freeglut) or `kimageformats`, and `[Removed Associations]` stops GIO offering phototonic for
TIFF and HEIC, which its desktop file claims. `xdg-open` ignores that section and still
tries phototonic, which fails; accepted, and installing `qt6-imageformats` (TIFF) or
`kimageformats` (HEIC) fixes them if ever needed. SVG and ICO are mapped by hand (its
desktop file omits them); SVG needs `qt6-svg`, which only `flameshot` and `qalculate-qt`
keep installed. Every image viewer in the official repos was compared: `oculante` (39 MiB,
every format, lossless JPEG crop) and `cosmic-viewer` (48 MiB) were the other finalists;
`lximage-qt` will not crop (upstream calls that an editor's job); `geeqie` and `loupe` need
GTK4; `gwenview`, `koko`, `kuickshow` and `maui-pix` need KDE Frameworks; `eog`, `eom`,
`gpicview`, `xviewer`, `pqiv`, `imv` and `swayimg` do not crop; `viewnior` and `vimiv` are
unmaintained; feh, nsxiv and sxiv are X11-only.

**Qt icon theme.** `QT_QPA_PLATFORMTHEME` is unset in `environment.d/wayland.conf`, so Qt
falls back to `hicolor` and every icon looked up by name is missing. Tested 2026-10-05 with a
small Qt 6 program under Wayland: `QT_QPA_PLATFORMTHEME=gtk3` gives Adwaita (the current
GTK setting) with all five icons found; `xdgdesktopportal` gives `hicolor` again. Papirus is
installed and has those icons; getting it means
`gsettings set org.gnome.desktop.interface icon-theme Papirus` as well, which also changes
Firefox's icons. `pcmanfm-qt` already sets `FallbackIconThemeName=Papirus` itself.

**Decide:** Adwaita or Papirus for the machine. Setting the platform theme is a change to
`environment.d/wayland.conf` and needs its own branch.

**Done when:** a Qt application, `phototonic` included, shows icons from the chosen theme.


## 15. Verify fingerprint recovery after resume

**Recovery installed 2026-10-05; hardware verification pending.** During several normal suspend/resume cycles, include one scan active before suspend. Confirm the `fprintd-resume` submission and fprintd stop/start evidence in matching journal windows, fingerprint recovery after wake, and password fallback. Also observe a cycle with fprintd inactive: the hook should leave it inactive. No automatic suspend or forced scan failure. Procedure and rollback: [system notes](docs/system-notes.md#fingerprint-recovery-after-resume-2026-10-05).

## 16. Explore offline PDF signatures

**Requested 2026-10-12.** Currently uses online tools; an offline workflow would be useful for placing a handwritten signature on a PDF, adding text or dates, and saving a separate completed copy. Omarchy's Signed is excluded by preference.

**Explore:** established tools such as Xournal++ and Okular, compared with a small extension or feature in the user's Sioyek fork. Distinguish placing a signature image from certificate-based digital signing before choosing scope. For Sioyek, investigate visual placement and resizing, PDF coordinates and rotation, reusable signature storage outside the public dotfiles, and export that preserves the original document and existing PDF features.

**Next decision:** choose a standalone tool, a Sioyek command that opens one, or a narrowly scoped native signing feature. No installation or implementation is authorized by this exploration item.

**Done when:** choose a practical offline workflow and confirm a saved copy displays correctly in another PDF reader.

## 17. Guard stale results and overlapping writes

**Requested 2026-10-12.** Review of local code found three places where work based on earlier state can affect newer state. These are code findings, not reproduced live failures. This item records follow-up work; no implementation yet.

- **Neovim header/source switching — first priority:** `nvim/lua/config/lsp.lua` sends an asynchronous clangd `textDocument/switchSourceHeader` request and edits the returned file without checking whether the originating buffer or request is still current. Switching buffers or issuing another request before the response arrives can let an older response navigate away from newer state. Capture the originating buffer and a request generation; apply the response only while both still match. Verify delayed responses after switching buffers and responses arriving out of order.
- **Bibliography updates:** `bash/papis-bib` reads, computes, and atomically replaces `refs.bib` without a lock around the transaction. Separate editor instances, or pruning overlapping a compile, can overwrite changes computed from the same earlier file. Add a per-bibliography lock covering read through write; interactive pruning also needs to detect external edits before saving. Atomic replacement alone prevents partial files, not lost updates. Verify overlapping syncs preserve all additions and pruning refuses to overwrite intervening edits.
- **Google Docs sync-back:** `bash/gdocs-open` downloads directly over the original file. A local edit during the download or another sync terminal targeting the same file can be overwritten. Serialize syncs with a per-file lock. Download to a temporary file in the original's directory. After a successful download, verify the original still matches its starting state, then replace it with a same-filesystem rename. Verify a failed or interrupted download leaves the original intact, intervening edits are preserved, and overlapping syncs cannot overwrite one another unchecked.

  **Omarchy finding (2026-12-16).** Its browser download helper stages a copy in the destination directory when the downloaded file and destination are on different filesystems. Staging beside the original gives sync-back a same-filesystem rename even when the document is on another mount. [Omarchy commit `c7aea2bc4`](https://github.com/basecamp/omarchy/commit/c7aea2bc48c1adb59242b329829206b62f7683a8)

**Done when:** each guard has focused behavioral verification, with stale navigation discarded and conflicting writes rejected or serialized.

## 18. Treat external display text as untrusted and bound downloads

**Requested 2026-10-12.** Four follow-ups from local source inspection; no implementation yet. Prioritize notification escaping and OCR response limits. Wi-Fi notification text already escapes markup and sanitizes control characters, so it needs no corresponding change.

1. **OCR and QR notification escaping:** `bash/capture-ocr` and `bash/qrscan` pass recognized text directly into notification bodies; Mako enables Pango markup by default. Escape ampersands and angle brackets in displayed text while preserving the original clipboard contents. Verify literal markup-like text displays correctly and clipboard bytes are unchanged. `notify()` already drops NULs, which cannot go in argv, but a lone surrogate (an error message holding `\ud800`, for instance) makes `subprocess.run` raise `UnicodeEncodeError`, which `notify()` does not catch: the notification is lost and `run()`'s last resort reports only the error type (found 2026-10-27, Herdr Milestone 0 step 7). Replace characters that cannot be encoded in displayed text as well.
2. **OCR response byte limits:** `bash/capture-ocr` parses successful JSON responses and reads HTTP error bodies without a byte cap. The short notification preview happens after downloading the response. Bound reads before parsing, including error responses, and reject oversized replies explicitly. Verify oversized success and error responses stop at the limit and are not reported as successful OCR.
3. **Google Docs terminal rendering:** `bash/gdocs-open` puts filenames and error text through `echo -e`, interpreting backslash escapes; embedded terminal control characters can also alter the display. Use fixed `printf` formats and sanitize control characters in variable display text while retaining the actual paths for file operations. Verify unusual filenames and error text cannot inject terminal formatting or controls.
4. **Mirror status download limit — lower priority:** `bash/mirrorlist-rank` (`fetch_status`, used by `--check` from sysup and by ranking) downloads the mirror status JSON with a timeout (8 s for `--check`, 20 s for ranking) but no byte cap. Bound downloaded bytes and report an oversized response as an unsuccessful validity check. Verify ordinary responses still parse and oversized responses cannot produce a successful check.

**Done when:** all four guards have focused behavioral verification, preserving original data for clipboard and file operations while bounding external downloads and rendering external text literally.

## 19. Share text between the phone and the laptop

**Requested 2026-10-16.** KDE Connect does this but pulls about 200 MiB of KDE Frameworks
(`breeze-icons` alone is 57 MiB), so it was not installed. The user will build a lighter
version. Starting points: `ntfy` (`curl -d text ntfy.sh/<topic>`, use a self-hosted server or
a long random topic) for laptop to phone; Android 10+ blocks background clipboard reads, so
phone to laptop needs a manual share or notification action. Any `wl-copy` call needs
`setsid`.

**Done when:** copying on the laptop makes the text available on the phone and the reverse
path is chosen, with no heavy dependency pulled in.

## 20. Open external links in a predictable browser window and bring it into view

**Requested 2026-10-16. User story:** As a user with multiple Firefox windows, I want a link opened from another application to appear in a predictable window and bring that window into view, so I can continue without searching for which window received the tab. The user reports that links currently open out of sight and that two browser windows make the destination confusing.

**Goals:** make link delivery and focus agree, work across workspaces, and preserve normal/private browsing and profile boundaries. Prefer an on-demand solution using Firefox and Niri's existing capabilities; add no persistent daemon or idle polling.

**What Omarchy does — reference `9f49906d2`:** a hidden `applications/omarchy-browser.desktop` routes HTTP/HTTPS to `bin/omarchy-launch-browser` through `config/hyprland-mimeapps.list`. The actual browser remains in the ordinary `mimeapps.list`; `omarchy-cmd-default-browser` skips the routing entry to avoid recursion. After launch/handoff, `omarchy-hyprland-focus-app` sorts matching windows by `focusHistoryID` and focuses the most recently used one with a workspace-aware dispatcher. This is a destination heuristic, not confirmation that the window received the tab. `omarchy-cmd-browser-handoff` bypasses startup through Chromium-family singleton sockets only; Firefox falls back to its normal executable. Their tests establish handler resolution, recursion avoidance and selection by focus history, but do not prove real Firefox tab delivery with multiple windows/profiles. They also suppress browser default-handler checks because the wrapper sits in front of the actual browser; assess that tradeoff before adopting a wrapper.

**Implementation hints:**

- Reproduce with two normal Firefox windows and a distinguishable test link, including windows on different workspaces. Trace the actual caller paths: `xdg-open`, the OpenURI portal, and direct launches. Local HTTP/HTTPS defaults currently use `firefox.desktop`; `environment.d/defaults.conf` sets `BROWSER=firefox`, and `bash/gdocs-open` calls `setsid firefox --new-tab` directly. A MIME handler alone will not cover direct launches.
- First investigate whether the existing desktop entry and Firefox/Niri activation can reliably raise the receiving window. The installed Firefox desktop entry already has `StartupNotify=true`; trace whether activation information survives each caller path rather than assuming this flag alone solves it.
- If a helper is necessary, consider a hidden desktop handler forwarding URL arguments to a shared on-demand opener. Keep browser selection separate from routing and prevent recursion. Confirm desktop-specific MIME lookup on this Niri session before choosing a filename; do not copy Omarchy's Hyprland-specific path blindly. Include installation mappings for any new helper or desktop entry.
- Establish Firefox's actual window-selection behavior before choosing a focus strategy. Do not focus the first app-id match or assume the most recently focused compositor window is the browser's destination. Niri supports querying windows and `niri msg action focus-window --id ID`; inspect the installed IPC schema for usable selection information. If observing launch/window changes is needed, use a short-lived event subscription with a deadline. A compositor window list alone does not identify which existing window received a tab.
- Define and document the destination rule for ordinary external links, multiple profiles and private windows before implementation. Prefer normal Firefox window reuse where reliable; if delivery cannot be correlated, evaluate an explicit new-window fallback or user choice rather than silently guessing. Preserve explicit private/profile launch requests and pass URLs as arguments without shell evaluation or logging their contents.

**Acceptance criteria:**

1. With Firefox closed, an HTTP or HTTPS link opens once in Firefox and its window becomes visible. With one normal window open, the link opens once in that window and brings it into view, including from another workspace.
2. With two normal windows open, repeated distinguishable links from another application follow the documented destination rule; the focused window is the one containing the new tab. Verify after alternating which browser window was last used and with the two windows on different workspaces.
3. Verify `xdg-open`, a real application using the OpenURI portal, and the existing direct-launch path used by `gdocs-open`; document any intentionally excluded callers. Test the real desktop as well as isolated handler/argument tests.
4. Ordinary links do not unexpectedly enter a private window or a different profile. Explicit private/profile requests retain their requested context. Verify supported combinations with normal and private windows and multiple profiles; define unsupported cases visibly before shipping.
5. URLs containing query strings, ampersands, percent escapes and fragments arrive intact. Each invocation opens exactly once; there are no recursive handler launches, duplicate tabs, or arbitrary unrelated windows focused. Two rapid link requests do not let an older request steal focus after a newer one.
6. Browser default resolution remains coherent with any routing handler, existing unrelated MIME associations remain intact, and the change can be rolled back. Delivery or focus failure is reported usefully without re-opening an already delivered link or exposing its URL in diagnostics.
7. No persistent daemon, browser-debugging service, or idle polling is introduced. Any temporary observation or wait ends on success or a bounded deadline and cleans up its child processes.

**Scope:** planning and later implementation; this TODO change does not authorize installing or activating a handler now.

## 21. Audit the existing tests for usefulness and reliability

**Requested 2026-10-16.** Keep the current sequential runner. First establish how many tests exist, what they cover and how long the suites take; do not assume the suite is large or needs parallel execution. Inspired by Omarchy's test cleanup and synchronization improvements in the latest pull.

**Review:** inventory suites reached by `bash/run-tests` and any tests outside that entry point. Check that important behavior and failure paths are exercised, assertions can detect the failures they claim to cover, and stubs model the relevant real behavior. Look for inherited-environment dependencies, accidental live-system effects, leaked processes or temporary files, fixed sleeps, and cleanup that waits for deadlines unnecessarily. Distinguish mocked coverage from hardware or desktop checks that still need manual verification. Identify redundant tests and important gaps without adding tests merely to increase the count.

**Known gap (found 2026-10-27, Herdr Milestone 0 step 7, when every `subprocess.run` got an explicit `check=`):** these tests run their script through a helper and never assert its exit status, so a failing script passes when the side effect they check happens anyway. `tests/test_virtualenv.py`: `test_vr_does_not_deactivate_an_unrelated_environment`, `test_vr_deactivates_only_the_same_local_environment`, `test_get_envrc_env_reads_central_and_local_activate_lines`, `test_arguments_are_classified_by_type_not_position` and `test_vr_refuses_a_name_that_escapes_central_venvs`. The helper returns the code and these ignore it: `test_arxiv_id_matches_a_stored_version`, `test_duplicate_papis_refuses_is_not_reported_as_added` and `test_suggested_key_skips_taken_ones` (`test_papis_add_paper.py`); `test_menu_lists_every_entry_with_tags_as_words`, `test_books_view_lists_only_entries_tagged_book`, `test_pick_opens_the_recorded_file` and `test_entry_without_a_file_opens_in_the_browser` (`test_papis_fuzzel.py`); `test_later_capture_skips_papis_and_writes_no_empty_quote` (`test_sioyek_papis_note.py`), and `test_open_reads_existing_notes_from_the_top` for its setup capture. The result is discarded: `test_herdr_runs_after_the_rest_of_the_setup` (`test_install_user_units.py`), `test_canceled_confirmation_never_starts_teardown` (`test_powermenu.py`), `test_timeout_keeps_the_suite_in_the_foreground_process_group` (`test_sysup_tool_tests.py`); `test_a_leftover_suite_process_does_not_keep_the_sysup_lock_held` checks only the lock. `test_sioyek_papis.py`'s helper accepts exit 0 or 1, so a failure exiting 1 passes. The audit confirms each and, where right, adds the exit status its scenario expects.

**Known fixed sleep (found 2026-11-07, Omarchy review of `573b518be..9044b7e8e`):** `tests/test_sysup_ctrl_c.py:207` sleeps 0.3 s and then asserts the sleep inhibitor exited. On a busy machine the process can take longer, so the test fails with nothing wrong, the same class as `d5b32d24d`. It has not flaked yet. Wait for the process to exit with a generous upper bound instead.

**Startup and reload readiness (Omarchy review, 2026-11-26):** [Omarchy commit `522d47afe`](https://github.com/basecamp/omarchy/commit/522d47afee83cefd46485146a853c1f867f57d31) fixed a smoke test that proceeded when an old plugin disappeared, before the full reload had recreated the widgets. The test now waits for a recreated widget whose marker confirms the reload completed, retries panel opening on a missing IPC target, and reports the log if the shell exits. During the audit, check that each bounded wait observes the state the next assertion needs. For startup and reload, look for a signal from the new instance or the operation it must serve. Report early exits and timeouts with the last observed state or relevant log. No equivalent local reload race was confirmed.

**Standing test rules (added 2026-11-07, from the Omarchy review of `573b518be..9044b7e8e`):** `AGENTS.md`, `CLAUDE.md`, `docs/`, `skills/` and `.agents/` hold no rules for when a test earns its place; the Validation section covers only how to run tests. Omarchy's `AGENTS.md` ("When to add a test") has them. As part of this audit, decide which fit this repo and propose them as a short `AGENTS.md` section, adapted rather than copied: name the breakage a test would catch before writing it; a test must fail without the change it guards, for the right reason; do not test a stub the test itself supplies; do not restate the implementation or add change-detectors (snapshots of large output, exact counts); extend the area's existing test file; keep the test in proportion to the change. Also Omarchy's run discipline for agents: write a run's whole output to a log file and read it from there rather than piping it through `grep`, `head` or `tail`, and rerun only after changing something the test covers. The audit's findings (dead assertions, stubs that supply the behavior under test) are the evidence for which rules are worth the lines.

**Tests out of proportion to their code (found 2026-11-11, Herdr Milestone 0.5):** how it came up: the plan asked to extend `test_search_and_formatter_are_mirrored` so the two copies of the pickers (`bash/vifm-pick` and the zsh functions) cannot drift in `fbook`'s `fd` command, `fdata`'s extension list and opening an EPUB. The test written for that, comparing what both copies do, came to about 30 lines plus a change to the fake fzf, to guard a handful of lines anyone can check by eye, so the user dropped it before its commit; each file's "MIRRORS" comment stays the guard. Measuring every test file against the code it tests showed the same pattern elsewhere. Test lines per line of the code tested: `test_cliphist_store_guard.py` 357 for a 55-line script (17 tests, several on the same size-limit edge), `test_niri_session_isolated.py` 461 for 113, `test_pdf_meta.py` 156 for 43, `test_powermenu.py` 243 for 87, `test_herdr_cargo.py` 618 for 226 (plus part of `test_sysup_ctrl_c.py`), the two `test_media_menu*.py` 558 for 236, `test_git_hooks.py` 1663 for about 780, the six `test_sysup_*.py` about 1,500 for about 1,000. `test_vifm_pick_rgbook.py` is about 1:1 but carries a 47-line fake fzf. Aim for well under 100 lines where the code is small: group overlapping tests, keep one per real failure, and show the user which go before editing. A line count is a pointer, not a verdict.

**Done when:** report the inventory, measured suite durations, coverage limits and a short prioritized list of evidence-backed improvements, plus the proposed standing test rules above. Keep sequential execution unless measurements justify revisiting it; keep timing-sensitive checks isolated. Any proposed speedup must retain meaningful failure detection and cleanup. Follow the performance-measurement skill when timing suites. This is a future audit, not authorization to rewrite or expand tests now.

## 22. Investigate bounded and optional image previews in Vifm

**Requested 2026-10-17. Investigation only:** decide how to keep browsing responsive when a selected file is an expensive or malformed image, while retaining useful previews for ordinary images. Do not change preview behavior or install tools as part of this TODO.

**Earlier Omarchy approach — references `dc2b18098` and `f4357a3b2`:** `bin/omarchy-tailscale-receive` previously passed received image files to notifications through `--image`, choosing by filename extension. That change used the same fixed file glyph for every received file, displays the filename and save location, and retains an explicit click-to-open action using `xdg-open` with the path as a separate argument. Receiving a file therefore does not automatically request image decoding just to announce delivery. This avoids that preview entirely; it is not a thumbnail optimization. Their follow-up tests inspect the notification's actual arguments/hints, rejecting `image-path` and `image-data` while checking the glyph, urgency, localization, and literal click-to-open path.

**Upstream change reviewed 2026-10-24:** [`d743f8e82`](https://github.com/basecamp/omarchy/commit/d743f8e8245dd98f27b73b1d37dcfbd579c825d3) restores Taildrop image previews in `bin/omarchy-tailscale-receive`, choosing image extensions and passing `--image` again, with the send glyph retained as a fallback. The stated rationale is that Taildrop accepts files from the user’s own devices. The earlier no-preview design above is historical, not current upstream behavior. Device trust does not establish bounded image dimensions, decoding memory or processing time; a large image from a personal device can still be expensive. Retain this local investigation and choose automatic, bounded or on-request previews from measured costs and convenience; do not copy upstream’s reversal automatically.

**Local relevance:** Vifm's `fileviewer` runs when a file is selected in the preview pane, before explicitly opening the image. `vifm/vifmrc` already has decoder-assisted JPEG downsampling; preserve that work. The BMP/GIF/ICO/PNG/TIFF/WebP/AVIF group still passes the original file directly to Chafa with a small output size. That output size alone does not establish bounded decoding memory or time. SVG uses a separate `resvg -w 800` path and should be considered when defining the preview policy. These are candidates from source inspection, not demonstrated failures for every format. The custom notification scripts checked in this review do not attach received image files, and the clipboard picker already lists text rather than thumbnails; neither currently needs the Taildrop change. Ordinary installed application icons are separate from previewing a received file. Third-party applications' notification behavior has not been audited.

**Options to investigate:**

- **Preview on request:** show basic file information or a fixed image label by default, with an explicit action to generate a preview or open the viewer. This is closest to Omarchy's approach; assess the extra interaction against the value of automatic previews.
- **Automatic previews within a budget:** keep ordinary images convenient, but run decoding with bounded memory, wall time, threads, and temporary storage, falling back to file information when a limit is reached. Scope limits to the entire preview pipeline and clean up decoder children. A byte-size check alone misses highly compressed images with huge dimensions; inspecting dimensions can itself invoke a parser and needs a budget.
- **Format-aware downsampling:** investigate each installed decoder's support for reducing work before full decoding, following the existing JPEG approach where supported. Resizing after a full decode and reducing Chafa's terminal output are not equivalent to limiting the initial decode. Treat animated images, multi-page TIFFs, and extreme SVG dimensions explicitly. Resource limits remain useful where early downsampling is unavailable.
- **Hybrid policy and optional caching:** compare bounded automatic previews for common cases with an explicit preview action for costly or unsupported cases. If caching is worthwhile, bound its size, invalidate it when the source changes, and define cleanup. Prefer short-lived helpers and existing Vifm capabilities; add no persistent daemon. Changing selection should stop obsolete preview work and prevent an older result from replacing the current selection's preview.

**Investigation outcome / acceptance criteria:** reproduce current behavior with ordinary and very large images before choosing a policy. Measure end-to-end preview latency and decoder peak memory, not just terminal output size, following the performance-measurement skill. Include a small compressed file with large pixel dimensions, animated or multi-page input, a malformed file, and rapid selection changes. Document which formats can decode at reduced resolution, which need limits or an explicit action, the proposed limits and fallback text, and the usability tradeoffs. A later implementation must preserve the existing JPEG improvement, keep browsing responsive, clean up children and temporary files, and still allow explicit opening of the original file. Resource bounds reduce exposure and cost; they do not establish that an image decoder is immune to malformed input. Choose the policy with the user before implementation.

## 23. Investigate timed notification snoozing with Mako

**Requested 2026-10-20. Planning only. User story:** temporarily silence ordinary notifications while concentrating, with an explicit duration and automatic resumption, without adding another persistent daemon. Keep Mako; start with global snoozing and consider per-application snoozing only if needed.

**Omarchy's philosophy:** quiet is a delivery policy rather than deleting notifications or stopping the notification service. A source or all sources can be snoozed until an absolute deadline. Non-ephemeral suppressed messages remain available for deliberate review in the panel; transient notifications are discarded. Expiry resumes delivery, while reviewing held messages is a separate action. Screen sharing offers a timed snooze rather than silently enabling it. Their implementation lives inside the existing Quickshell notification daemon, not a separate snooze service.

**Upstream references:** notification rewrite introduced in `4671ae2d3` ("Replace the notification engine with Omapager's stacks, snoozes and panel"), merged by `03ff1eff3`. Use the final reviewed snapshot `7901c449a` when studying the resulting design; intermediate helper/sandbox implementations in this pull were subsequently removed. Repository: https://github.com/basecamp/omarchy.

- [`Service.qml`](https://github.com/basecamp/omarchy/blob/7901c449a/shell/plugins/notifications/Service.qml): `snoozeSource`, `snoozedUntil`, `unsnooze`, `unsnoozeAll`, expiry handling, and IPC methods `snooze`, `snoozeAll`, `snoozes`. Stores per-source `since`/`until` timestamps; global key `*`. Extending an existing snooze and starting a fresh duration are distinct behaviors. Its expiry housekeeping uses a timer in the existing shell; this need not be copied into a new local polling loop.
- [`Delivery.js`](https://github.com/basecamp/omarchy/blob/7901c449a/shell/plugins/notifications/Delivery.js): pure `quietReason`, `bypassesQuiet`, and `isEphemeral` functions separate delivery policy from presentation. Their exceptions are own user-action toasts, critical messages named `notify-send`, and optionally detected verification codes. These names are self-asserted policy conventions, not authenticated identities. Do not copy this allowlist blindly: local power/network/service-failure notifiers have their own names.
- [`Store.js`](https://github.com/basecamp/omarchy/blob/7901c449a/shell/plugins/notifications/Store.js): validates and bounds quiet-state persistence and held history. State lives in `~/.local/state/omarchy/notifications/quiet.json`; history defaults to 100 entries/24 hours, with verification-code content redacted before persistence.
- [`NotificationPanel.qml`](https://github.com/basecamp/omarchy/blob/7901c449a/shell/plugins/notifications/NotificationPanel.qml) and [`Settings.js`](https://github.com/basecamp/omarchy/blob/7901c449a/shell/plugins/notifications/Settings.js): source/global controls, duration choices and preferences. [`docs/notifications.md`](https://github.com/basecamp/omarchy/blob/7901c449a/docs/notifications.md) documents silencing, snoozing, persistence and IPC.

**Local starting point:** `mako/config` defines ordinary/critical styling, expiry and service-failure grouping, but no quiet mode. `niri/config.kdl` currently binds Mod+N to dismiss all notifications; preserve that existing action. Investigate the installed Mako version's mode, visibility and history behavior before selecting rules. Hidden, expired and dismissed notifications are different: do not assume hiding preserves messages or that resuming will avoid a backlog burst.

**Possible implementation:** an on-demand helper enables a dedicated Mako snooze mode and arranges a transient systemd user timer to remove only that mode at the deadline. Use existing Mako/systemd capabilities, no sleeping background shell, new daemon or idle polling. Expose duration, remaining time and early cancellation through a shortcut/menu when requested. Treat timer creation and enabling quiet as one recoverable operation: failure must not leave quiet enabled indefinitely. Read the systemd-user-units skill before implementation. Define replacement/extension semantics, serialize overlapping requests, and prevent an older timer from cancelling a newer snooze through cancellation plus generation/deadline checks. Keep independent manual DND separate. Decide explicitly whether a snooze survives logout/reboot; if it does, store an absolute deadline and reconcile it at startup. Verify suspend/resume expiry rather than assuming a relative timer follows wall time.

**Decisions before implementation:** choose which local critical alerts must bypass quiet, whether suppressed messages should be retained and how to review them, expiry/backlog behavior, and a visible indication that snoozing is active. Verification-code detection and exceptions are optional later work, with false-positive and privacy costs; no need to reproduce Omarchy's full panel, web-source grouping, history store or screen-share integration.

**Acceptance criteria:**

1. Ordinary notifications are quiet for the selected duration, automatically resume, and can be resumed early. Approved critical alerts still appear; verify actual local notifier app names and urgencies.
2. Repeated, overlapping and cancelled requests behave predictably. An expired older timer cannot undo a newer snooze, and ending snooze leaves unrelated Mako modes unchanged.
3. Timer/helper failures do not strand the desktop in quiet mode. Mako restart, suspend/resume and logout/login follow the documented policy, with useful diagnostics and no notification-content logging.
4. Verify retained-message/history behavior and the chosen backlog policy with real Mako notifications; no unexpected flood when quiet ends. Existing Mod+N dismissal and ordinary grouping remain usable.
5. No additional persistent daemon, polling loop, heavy shell UI or package dependency is introduced. Test isolated timer/mode failure and race paths plus focused live desktop behavior before activation.

**Scope:** investigation and later implementation; this item does not activate snoozing or authorize installing software now.

## 24. Investigate Claude release cleanup around active sessions

**Requested 2026-10-20. Investigation only:** determine whether cleanup can remove a release still needed by a running Claude session, and choose a proportionate protection policy before changing it.

**Current behavior:** `_sysup_prune_claude_versions` in `zsh/functions/sysup/claude-prune.zsh`, called by both `sysup` and `sysclean`, preserves the release selected by `~/.local/bin/claude` and the newest other completed version. It removes older version-named entries from `~/.local/share/claude/versions` without checking whether sessions still execute them. A long-running session spanning several upgrades can therefore outlive the retained fallback. This is a source-level possibility, not a demonstrated session failure. Unlinking an executable on Linux does not by itself stop a process already executing it.

**Omarchy reference:** commit [`02da3adab`](https://github.com/basecamp/omarchy/commit/02da3adab54846eb9fe605e95d2229f596708b54) sets `upgrade.auto_prune = false` in `etc/mise/conf.d/omarchy.toml`, explaining that an upgrade must not delete an installation directory underneath a live session. Transfer the lifecycle principle; this system does not need Mise to apply it. Claude's versioned native binary layout differs from a tool installation containing runtime files, so establish the actual dependencies before claiming equivalent breakage.

**Investigation:**

- Inspect how the installed Claude updater retains/removes versions and how live processes identify their executable. Determine whether a session later reopens its own binary, launches helpers from that release, or needs adjacent files. Avoid inspecting or logging session contents or credentials.
- Use isolated versioned executable fixtures first to compare process identity before and after an upgrade and unlink, including a session older than both the selected release and fallback. Test any real Claude behavior only with an explicitly chosen disposable session; do not prune files underneath personal sessions as a probe.
- Compare retaining detected active releases alongside current plus fallback, deferring all pruning while Claude sessions exist, and leaving release cleanup to the native updater if it now provides a suitable policy. Consider disk cost and lifecycle uncertainty rather than adding a watcher or daemon.
- If using `fuser` or `/proc`, prove the probe detects a known running fixture. Define behavior for missing tools, permission/probe failures, deleted executable paths, PID reuse and sessions starting during cleanup. A one-time “not in use” observation is not synchronization with concurrent launches or the updater; document residual races or use a coordination mechanism the participants actually share.
- Keep scope limited to completed release binaries. Preserve current/fallback selection, updater staging files, unrelated files and symlinks outside the intended directory. Do not reintroduce Codex cleanup; it was removed separately at the user's request.

**Acceptance criteria:** report evidence of whether active-version removal causes a practical problem, or state that no failure was demonstrated. Recommend a clear retention policy with its limits. If a later fix is agreed, verify active older releases survive, eligible inactive releases can be removed, current/fallback and staging remain intact, uncertainty preserves files, and both `sysup` and `sysclean` use the same policy. Cover races/failure behavior with isolated fixtures and run focused Zsh/tests without live cleanup.

**Scope:** investigation and recommendation only; this TODO does not change Claude cleanup, install tools, stop sessions or remove release files.

## 25. Align batt with the status menu's battery reporting

**Requested 2026-10-23. Planning only:** make the terminal `batt` helper in `zsh/helpers.zsh` follow the sensible battery-reporting rules already used by `bash/status-menu`. No battery configuration or notifier changes are needed for this item.

**Current behavior:** `batt` calculates remaining time for any positive `power_now`, so a tiny transient reading after resume can produce an unrealistic estimate. It guards zero draw, but labels every non-discharging state as “Charging / AC”, including full or not-charging states. The status menu already suppresses power/time estimates below 1 W, handles unreadable charge data and estimates charging time to the configured charge limit.

**Omarchy reference:** [`eb0c5155c`](https://github.com/basecamp/omarchy/commit/eb0c5155c8e52509972f06971512bd8a0c6f0c50), `bin/omarchy-battery-status`, explicitly labels fully charged batteries and omits estimates or power readings that lack useful supporting data. Adopt the reporting principle while retaining this machine's existing threshold and charge-limit policy.

**Implementation hints:** inspect the current status-menu and power-notify behavior before choosing shared logic or a small helper adjustment. Distinguish charging, discharging, full, not charging and unknown states; do not infer charging merely from absence of discharge. Suppress remaining-time estimates for missing, zero or unsettled draw, and retain an explicit unavailable/calculating indication where useful. If adding a charging estimate, target the configured charge limit rather than assuming 100%. Preserve the existing sensor dashboard and introduce no daemon or polling.

**Acceptance criteria:** use isolated readings to check ordinary discharge, tiny/zero draw, charging to a configured limit, full/not-charging states and missing readings. Estimates remain finite and meaningful; labels reflect the reported state; unavailable readings do not become plausible zero values. Run focused Zsh checks and verify normal terminal output before considering the change complete. This TODO authorizes no implementation yet.

**Added 2026-11-27: battery health in `batt`.** Show what a full charge holds against the design capacity (`BAT0/energy_full` over `BAT0/energy_full_design`); a missing or zero reading must not become a plausible figure. The charge thresholds (75–81%) are not part of this number. Readings so far, with 86 Wh design capacity: 75.83 Wh (88.2%) in session logs of 2026-09-29 to 10-01, and 69.78 Wh (81.1%, 252 cycles) live on 2026-11-27. Two readings cannot tell gauge drift from wear. **Test, not run:** with the charger connected and work saved, `sudo tlp recalibrate BAT0`, let it charge to 100% without unplugging, run `sudo tlp setcharge` to restore the thresholds, then read `energy_full` again. Watch whether idle suspend or the low-battery alarm triggers during the forced discharge. Source of the idea: Omarchy [`f7bdd8378`](https://github.com/basecamp/omarchy/commit/f7bdd8378e5e14463e4c5587e747feede409489c).

## 26. Investigate sysup dependencies across upgrades and partial failures

**Requested 2026-10-23. Investigation and isolated testing only:** establish whether `sysup` can finish reliably when an earlier update replaces executables, libraries or helpers needed by later steps. This is a possible failure class, not a demonstrated local bug.

**Omarchy reference:** [`ce39c5e9e`](https://github.com/basecamp/omarchy/commit/ce39c5e9e9e4f5db7e023a07d0eeda9351ef9c80), channel-switch handling in `bin/omarchy-channel-set` and its package-refresh path. A repository transition could downgrade Omarchy's own updater before it finished switching packages, leaving an incomplete transition and misleading recovery instructions. Their fix preserves the required machinery through the transition and checks installed packages before describing the resulting state. This system has no equivalent Omarchy channel switch; transfer the lifecycle and reporting questions rather than their package exclusions.

**Investigation:** inspect `zsh/functions/sysup.zsh`, its modules under `zsh/functions/sysup/`, and `docs/architecture/zsh.md`. Map which commands and on-disk helpers later steps resolve after paru, uv, Cargo, Herdr and plugin updates. Distinguish functions already loaded in the shell from external commands, dynamically loaded libraries and files reopened later. Check dependent-step ordering, whether a failed prerequisite permits unsafe continuation, and whether the final status describes actual completed, failed and skipped work. Inspect current behavior before proposing snapshots, version pinning or additional infrastructure. Keep Claude active-release retention in item 24 as a related but separate investigation.

**Acceptance criteria:** exercise the real orchestration with isolated command substitutes and temporary homes: an early update replaces a helper with a compatible version, an incompatible or missing version, or fails after partially changing fixture state. Confirm later steps either use a supported dependency or stop/skip with a clear reason; partial work never becomes an unqualified success. Check non-zero final status where appropriate, accurate failure summaries and actionable retry instructions; retries must not blindly repeat unsafe completed actions. Prove fixtures reached the intended transition and assert resulting files/calls as well as messages. Report existing protections, demonstrated gaps and coverage limits; recommend only evidence-backed changes. Do not run live `sysup`, upgrade packages, alter repositories or replace real tools as a test.

**Runtime-split example (2026-12-21).** When Arch moved .NET 10 to `dotnet-runtime-10.0`, Omarchy's package refresh could fail on machines where Pinta still needed .NET 10 and the removal migration had yet to run. Omarchy included the versioned runtime in that earlier package transaction when Pinta was installed, then removed Pinta and dropped runtimes only when the package manager's removal preview succeeded. [Omarchy commit `882c10928`](https://github.com/basecamp/omarchy/commit/882c10928fea09260583178c4689cc7c25c226b5).

**Isolated case to check.** Use a fixture with an installed app that still needs an older runtime and a repository that moves that runtime to a versioned package. Test the upgrade before any later cleanup, with and without the versioned dependency available. Verify the app remains usable when its dependency is resolved. If resolution fails, verify that `sysup` reports the package transaction failure and does not proceed as if the upgrade succeeded. Neither Pinta nor a .NET runtime is installed here. Item 39 separately covers packages that disappear from the repositories and may show up in the AUR.

## 27. Run ptipython from the venv, with numpy, polars and SymPy preloaded

**Requested 2026-10-27, after Herdr Milestone 0.** The user's Python REPL is `ptipython`. The only copy is the `ptpython` uv tool, whose environment has no IPython, so it stops with "IPython not found"; and a uv tool runs its own interpreter, so even `ptpython` cannot import an activated venv's packages (tested 2026-10-27: `ModuleNotFoundError: No module named 'polars'` with a venv that has polars active).

**Decide first:** which environment gets IPython, ptpython and SymPy: a central venv under `$CENTRAL_VENVS` (none exists yet; `zsh/functions/virtualenv.zsh` manages them) or a project venv. IPython is today only in `~/projects/academic_suche/.venv`. Read `skills/python-venv` first. Related to item 12; decide the two venvs together.

**Plan:** install `ptpython` into that environment, so `ptipython` sees its packages. `ptipython` reads the IPython profile, its `exec_lines` and `startup/*.py` included, and applies `ptpython/config.py` on top, so one set of preloads serves both REPLs. Herdr Milestone 0 moved the imports (`numpy as np`, `polars as pl`, `Path`) from `startup/00-imports.py` into `c.InteractiveShellApp.exec_lines` in `ipython/profile_default/ipython_config.py`, one entry each: IPython runs each entry on its own, so a venv missing numpy still loads the rest, where the startup file stopped at the first failed import. Add SymPy there, with `init_printing()` for Unicode formulas in the terminal; pandas is not preloaded, polars takes its place. SymPy pushes `ipython_config.py` past the planned jscpd run's 50-token minimum (48 on 2026-10-27), so its `STANDALONE` entry in `git-hooks/report.py` and its line in `docs/clone-verdicts.md` no longer apply: remove both. IPython 9 warns that `highlighting_style is deprecated since 9.0 and have no effect`: `startup/01-theme.py` sets it, so its `pastie` and `one-dark` syntax styles no longer apply; register them as `IPython.utils.PyColorize.Theme`s in `theme_table` and select them with `colors`, which IPython 9 also wants lowercase (`LightBG` warns). The toggle remembers the theme itself, so after a UI scheme change through ptpython's F2 menu its idea of the theme can be wrong (true before and after Herdr Milestone 0; F2 changes neither the code scheme nor the terminal colors). Asking ptpython for the active scheme fixes that, with a fallback for a scheme that is neither theme, such as ptpython's own `default`; but `_current_ui_style_name` is private, so weigh it against an upgrade renaming it. `ptpython/config.py` and `ipython/profile_default/startup/01-theme.py` read the theme state from a hardcoded `~/.local/state/foot_theme_state`, while `bash/toggle-foot-theme.sh` writes it under `${XDG_STATE_HOME:-$HOME/.local/state}`; they agree only because `XDG_STATE_HOME` is that path today, so read it the same way. Remove the uv tool once the environment's copy works, and record where ptpython is installed from.

**Acceptance criteria:** with the venv active, `ptipython` starts, uses the ptpython config (theme toggle, Vi mode) and has `np`, `pl`, `Path` and SymPy loaded; plain `ipython` does too. A venv without one of the packages still starts both REPLs, with the other preloads available. Startup time with and without the preloads is measured with hyperfine (polars alone imported in about 114 ms, 2026-10-27), and the user accepts the cost.

## Investigate actionable notifications for completed media downloads

**Requested 2026-10-29.** Make it convenient to open a completed yt-dlp download from a desktop notification, following the approach in [Omarchy commit f85b887c0](https://github.com/basecamp/omarchy/commit/f85b887c032a3e51b469634f45df29b1e5fce995) and `bin/omarchy-chromium-ytdlp-host` at that commit. Omarchy obtains the final path with yt-dlp's `after_move` output after download and post-processing, then offers Open and Cut actions for that exact file. It handles notification failure as best effort after a successful download.

**Investigate:** map the existing `yts-gui` download flow, direct `yt-dlp` use and the `yta` audio alias before choosing where to integrate. Determine whether the GUI already reports completion or supports actions. Consider Open and Show in folder for local workflows, and a Cut action only if an appropriate installed editor and use case exist. Keep the exact filename as data, not shell code; use the final path after merging or audio conversion. Decide how to handle playlists, partial failures, missing or moved files, notification expiry and action availability in Mako. Preserve useful terminal output and exit status, avoid claiming success for failed downloads, and do not require a permanent daemon. Evaluate the cost and value of Omarchy's thumbnail extraction separately; this system already has an investigation into image previews and resource use.

**Acceptance:** an isolated test of the chosen entry point covers a successful final video and converted audio file, paths with spaces or leading dashes, failed downloads and multiple items. Invoking an action opens the intended existing file or folder; failed or expired actions report or handle the condition sensibly. Notification failure must not make a successful download appear to have failed. Document the chosen behavior and any limitations with the affected tool.

## 28. Tell the user what needs a restart or reboot after sysup

**Requested 2026-11-07. Planning only:** make `sysup` end with a read-only notice naming what an upgrade left running on old code, so a restart or reboot is never silent. Found while reviewing the Omarchy pull `573b518be..9044b7e8e` (178 commits); the idea predates that range and is not one of its commits.

**Current behavior:** `sysup` runs `paru -Syu` and the later steps, reports `.pacnew` files (`_sysup_pacnew`), and says nothing about a running kernel, compositor, daemon or mount that now differs from the installed package. On 2026-11-07 the running kernel (7.2.14) and niri were current, but two user processes were running a replaced binary: the `rclone mount` processes for Dropbox (PID 1640) and gdrive (PID 1642), both showing `/usr/bin/rclone (deleted)`. Nothing had told the user. On 2026-11-15 a kernel update (7.3.4-arch1-1 to -2) removed the running kernel's `/usr/lib/modules` directory before `overlay` had been loaded, and rootless podman then failed with the misleading "'overlay' is not supported over btrfs", so `pg.service` could not start. After a reboot into the new kernel on 2026-11-16, `overlay` loaded, `podman system df` worked and `pg.service` started healthy. A module the running kernel has not loaded yet cannot be loaded after such an update, so this notice is also what explains errors like that one.

**Omarchy reference:** [`bin/omarchy-update-restart`](https://github.com/basecamp/omarchy/blob/9044b7e8e/bin/omarchy-update-restart) ends every update. It compares `uname -r` with the kernel module directories under `/usr/lib/modules` that a package owns, treats a running compositor whose `/proc/<pid>/exe` ends in `(deleted)` as needing a reboot, and offers the reboot with a confirmation.

**Plan:** add a final, report-only step beside the `.pacnew` report, with three outputs:

1. Report that the running kernel is stale when `/usr/lib/modules/$(uname -r)` is gone or no longer owned by a package. Surface known boot problems from the transaction diagnostics. Leave the reboot decision to a separate bootability check.
2. Log-out-and-back-in notice when niri or one of its login helpers runs a deleted binary from one of the checked paths below: the foot server, swaybg, the polkit agent, `wl-paste --watch`, wlsunset (the `spawn-at-startup` lines in `niri/config.kdl`). They have no unit, so only a re-login restarts them.
3. Informational list of the user's other processes with a deleted binary from one of the checked paths, such as the rclone mounts, the shpool daemon, swayidle or mako, naming the user unit to restart when the process belongs to one (`systemctl --user restart swayidle` costs nothing, a re-login closes every window).

**Decisions to make first:**

- Never restart anything automatically. The rclone mounts are FUSE: a restart can drop open files, and `system-sleep/unblock-fuse` documents how a wedged mount has already blocked suspend. Report only, as `_sysup_pacnew` does.
- Root-owned processes need `sudo` to inspect (`/proc/<pid>/exe` is unreadable). Decide whether the notice stays user-only plus the kernel, which needs no extra prompt, or whether one `sudo` read is acceptable. `sysup` already avoids a sudo prompt on every run (`_sysup_fwupd_refresh_if_stale` refreshes only stale metadata); a notice that adds one each run would undo that. paru's `SudoLoop` keeps sudo alive only while paru runs, so a read after the later steps will usually prompt again.
- Check only the paths an update replaces: `/usr/` for `paru`, plus the folders `sysup`'s own steps write to — `~/.cargo/bin` (`cargo install-update`, Herdr; `shpool.service` runs `%h/.cargo/bin/shpool`), `~/.local/bin` and `~/.local/share/uv/tools` (`uv tool upgrade`), and `~/.local/share/claude/versions` (`claude update`). Ignore every other deleted path and `memfd:` mappings, or the list will carry false positives. Do not filter out browser processes: on 2026-11-07 Firefox ran 18 processes, the sandboxed ones chrooted but with a readable `exe` of `/usr/lib/firefox/firefox`, and all 430 of their deleted mappings were `memfd:` (mostly `mozilla-ipc`), so the path filter alone left zero false hits, while a browser filter would hide the main process that needs the restart.
- Group processes that run the same deleted file into one line ("`/usr/lib/firefox/firefox` (17 processes)"), so a Firefox update gives one or two lines, not 18. The update case itself (Firefox running while paru replaces it) is not yet observed; check it against the first real Firefox update.
- Check replaced shared libraries too, not only `/proc/<pid>/exe`: most updates (glibc, OpenSSL, Mesa, Qt) replace libraries, and a running process keeps the old one loaded with a current-looking `exe`. Read `/proc/<pid>/maps` (readable for the same processes) for file-backed mappings marked `(deleted)` in the checked paths, as Debian's `needrestart` does. After a glibc update about 40 processes match, so above a threshold summarize ("N processes use replaced libraries; log out and back in") and list only services with their units.
- Classification, designed when building against fixtures, not here. Goal: each stale process gets one piece of advice: restart a unit, log out and back in, restart an app, or restart a program in the terminals. Known traps, checked live 2026-11-08 unless noted:
  - niri itself runs as `session.slice/niri.service`. A "`.service` names its unit" rule would advise `systemctl --user restart niri.service`, which ends the session; niri needs a re-login.
  - Every niri spawn gets an `app-niri-<name>-<pid>.scope`, but `<name>` is `sh` for `spawn-sh-at-startup` and for key bindings that spawn `sh -c` (the foot server is `app-niri-sh-1747.scope`, swaybg `app-niri-sh-1753.scope`), and the wob startup line runs `sleep` and never execs. Neither the name nor the command line alone separates login helpers from key-bound commands.
  - The foot server's scope holds every shell, tmux and nvim in the terminals (12 processes on 2026-11-08), so they are not apps.
  - The tmux server needs `tmux kill-server`, not a new terminal: Mod+Return runs `footclient tmux new-session -A -s main`, which reattaches to the old server (from `niri/config.kdl`, not observed).
  - An app started through a launcher (fuzzel, papis-fuzzel) lives in the launcher's scope after the launcher exits, so the scope's main PID may be gone (not observed: no such scope was running).
- A Claude Code session one version behind is not reported, by design: `claude update` leaves the old file in `~/.local/share/claude/versions` (and `claude-prune` keeps one older version), so the session runs from an intact file and nothing breaks. Only a session whose version prune has deleted shows as `(deleted)` and gets listed.
- Preserve Ctrl-C handling, `_sysup_skipped` bookkeeping and the existing `try`/`always` structure. Run the notice wherever `_sysup_pacnew` is reached today, including when `paru` fails after a system transaction.
- Keep the kernel status independent of the current transaction diagnostics. Surface
  their initramfs warnings even if the package transaction completed. If the diagnostics
  are unavailable or incomplete, say so. The kernel notice reports the running release
  and module status. It leaves bootability and reboot advice to the separate check.
- Related to item 26, which asks whether earlier steps can replace what later steps need. This item is only about the end-of-run report; keep them separate.

**Acceptance criteria:** with isolated `/proc`, `/usr/lib/modules`, package-ownership and transaction-diagnostic fixtures, the notice is silent when the kernel and processes are current; reports a stale running kernel when its module directory is missing; names a replaced niri, foot server or `wl-paste` started at login as a re-login, never as `systemctl --user restart niri.service`; lists a replaced Firefox opened by key binding as an app to restart; reports a replaced zsh inside the foot server's scope as a terminal program, not an app; lists a replaced swayidle with `swayidle.service` rather than as a re-login; reports a process whose `maps` holds a deleted `libc.so.6` while ignoring `memfd:` and `/dev/shm` mappings; summarizes instead of listing when many processes match; prints one line for a Firefox main process and its children on the same deleted binary; lists a replaced rclone mount without restarting it; lists a replaced `~/.cargo/bin/shpool` with `shpool.service` as the unit to restart; ignores a deleted path outside the checked paths, such as a temp file; and still prints something useful when `/proc` entries are unreadable. It must never call `systemctl restart` or `kill`, and calls `sudo` only if the decision above allows one read. Run the focused sysup tests. Then, right after one real `sysup`, list the user's processes whose executable is a deleted file in the checked paths (`/proc/<pid>/exe`, same path filter as the notice); the notice must name exactly those. It must also say that some of the user's own processes could not be checked (`systemd --user`, `sd-pam`, `gpg-agent` and `scdaemon` mark themselves non-dumpable, so their `exe` is unreadable without sudo) instead of skipping them silently; if nothing is stale it prints only that note. This live check reads `/proc` the way the notice does, so it proves filtering and reporting on real data, not the notice's blind spots; the fixtures are the proof. A snapshot taken before the run would miss what the run replaces, and grepping for `deleted` without the path filter also matches `memfd:`, `/dev/shm` and `/etc/ld.so.cache` entries.

**Partial-update acceptance cases:** Use an isolated `pacman.log`, module and package
fixtures, and a stubbed `paru`. In each case the kernel package upgrade removes
the running kernel's module directory, and a later AUR build fails. Verify that `sysup`
runs diagnostics, reports the stale running kernel, skips the later uv/cargo/herdr
steps, and returns the original nonzero `paru` status.

- With a successful initramfs build, verify that the notice reports kernel status without
  recommending reboot or claiming the next boot is ready.
- With a completed package transaction and a failed initramfs build, verify that the
  existing diagnostics warn about the build failure alongside the kernel status.
- With unavailable transaction diagnostics, verify that their unavailability is reported
  alongside the kernel status.

Use the Omarchy reference for running diagnostics after an AUR failure. Preserve `sysup`'s
existing behavior of stopping after diagnostics and returning the original nonzero `paru`
status. [Omarchy commit `8f3b58966`](https://github.com/basecamp/omarchy/commit/8f3b589668e00cb9dda6bfa220e183afc269cd3c)

**Scope:** planning only; this TODO does not change `sysup`, restart the rclone mounts or install packages.

## 29. Power off the screens with the display key instead of Mod+Shift+O

**Requested 2026-11-07. Planning only:** the user finds the laptop's display key easier to remember than `Mod+Shift+O` and wants it to replace that binding. It would run the same action, `power-off-monitors` (DPMS), which any key or mouse movement undoes. Arose while reviewing Omarchy commit [`5a4f13664`](https://github.com/basecamp/omarchy/commit/5a4f13664) (#17262), which binds `XF86Display` to cycle its workspace layout; niri has no such layout action, so only the idea of giving the key a use carries over.

**Current behavior:** `niri/config.kdl:411` binds `Mod+Shift+O { power-off-monitors; }`. `systemd/user/swayidle.service:23` also calls `niri msg action power-off-monitors` after 305 s idle. The display key is unbound.

**Verified 2026-11-07:**

- The `ThinkPad Extra Buttons` input device advertises `KEY_SWITCHVIDEOMODE` (227), which xkb names `XF86Display`. This proves the device can send it, not that Fn+F7 does on this model.
- niri 26.04's default config binds no display key, and `logind.conf.d/10-lid-and-power.conf` only handles the power key and lid, so neither claims it. No desktop environment runs that would. No `hwdb` remap exists.
- niri 26.04 provides `power-off-monitors` and `power-on-monitors`. The `niri msg output <name> off` command is a different feature: it removes the output from the desktop like an unplug, and input does not bring it back. This item never uses it, so no last-screen guard is needed.

**Open questions, in order:**

1. Does Fn+F7 arrive in niri as `XF86Display`? Some newer ThinkPads send Super+P instead. If so, `Mod+P` (Firefox private) would already fire on that key. No key-event tool is installed (`wev`, `evtest`, `libinput`); the quickest test is a temporary bind that runs `notify-send`, or installing `wev`.
2. Does pressing the same key to wake the screens switch them straight off again? If niri still delivers the key that wakes the monitors, the bind would re-trigger. Test with the real key; if it does, wake with the mouse or another key, or bind `power-on-monitors` to a modifier combination.
3. Keep or drop `Mod+Shift+O`? The user wants it replaced. The only cost is an external keyboard, which has no display key, leaving no keyboard route to power-off. The user decides.
4. Should the new bind work while the session is locked (`allow-when-locked=true`, as the brightness keys do)? Powering off the screen on the lock screen is the likely use. Add `repeat=false` as the dictation binds do.

**Acceptance criteria:** the display key powers off the screens, and a key or mouse movement brings them back without powering them off again. It works on the lock screen if question 4 says so. `Mod+Shift+O` is removed or kept as decided, with a `hotkey-overlay-title` on the new bind. The swayidle idle timeout still powers off and wakes the screens. The niri README's bind list is updated if it names `Mod+Shift+O` (it does not today).

**Scope:** planning only; this TODO does not change `config.kdl`.

## 30. Stop the clipboard picker from overwriting the clipboard when nothing is chosen

**Requested 2026-11-07. Planning only:** closing the clipboard history picker without choosing an entry should leave the clipboard as it was. The user reports this has already happened: the clipboard was replaced after dismissing the picker. Found while reviewing Omarchy's clipboard panel commits [`1d880868b`](https://github.com/basecamp/omarchy/commit/1d880868b) and [`389f1ede9`](https://github.com/basecamp/omarchy/commit/389f1ede9) (#17562, #17564), which only add "empty" and "no match" messages; the overwrite is a separate problem in the local bind.

**Current behavior:** `niri/config.kdl:252` (`Ctrl+Grave`) runs `cliphist list | fuzzel -d ... | cliphist decode | wl-copy` in a plain pipe. Pressing Esc, or an empty history, sends nothing through `cliphist decode`, but `wl-copy` still runs. The `wl-copy` man page says copying from empty input (`wl-copy < /dev/null`) leaves the clipboard holding zero-sized data, which replaces the previous copy. The pipe has no `pipefail` and no check on the picker's result. Not reproduced by Claude, because testing overwrites the live clipboard; the user's report is the evidence.

**Scope check 2026-11-07:** this is the only fuzzel pipeline with the problem. `bash/media-menu.sh:149` already returns on Esc (`|| return 0`), and the suspend picker at `niri/config.kdl:239` stops because `grep -q` fails on empty input. `bash/qrscan` documents the same care about pipes ending in `wl-copy`.

**Plan:**

1. Reproduce: copy "abc", press `Ctrl+Grave`, press Esc, paste. Record the result. Already measured 2026-11-07 with cliphist 0.7.0, without touching the clipboard: `cliphist decode` on empty input prints "input not prefixed with id" and exits 1; on an id no longer in the history it prints "id ... not found", writes 0 bytes and exits 0.
2. Move the bind's body into a small script, in `bash/` beside `cliphist-store-guard`, that captures the picker's line in a variable and exits quietly when it is empty, decodes into a temporary file, and runs `wl-copy < file` only when decode exited 0 and the file is not empty; otherwise it exits without touching the clipboard. Exit status alone is not enough (a missing id exits 0 with no output), and decoded content must not pass through a shell variable, which drops trailing newlines and cannot hold NUL bytes. Keep the picker's position, width and line count.
3. When the history is empty, show a short notification ("Clipboard history is empty") instead of an empty picker, following Omarchy's idea. Use the same notification path the other bash helpers use.
4. Keep `cliphist-store-guard` as it is; it already handles empty and cleared clipboard states (`CLIPBOARD_STATE=nil|clear`).

**Acceptance criteria:** with text on the clipboard, opening the picker and pressing Esc leaves the clipboard unchanged. Choosing an entry copies it exactly, including multi-line entries and entries that start with a dash. An empty history shows the notice and changes nothing. An id missing from the history leaves the clipboard unchanged. An image entry is copied byte for byte. Test with isolated stand-ins for `cliphist`, `fuzzel` and `wl-copy` that record whether `wl-copy` ran, covering Esc, a selection, an empty history and a picker failure. Then one live check of Esc.

**Scope:** planning only; this TODO does not change the bind or the script.

## 31. Let lazygit's diff pane follow foot's light theme

**Found:** high review of `herdr/m0.5-repository-baseline`, 2026-11-12.

**Current behavior:** `lazygit/config.yml` runs its diff renderer as `delta --dark --paging=never`. Since `023c726` lazygit keeps its own colors only on a dark terminal, and `5370eaa` let plain git's delta detect a light terminal. So with foot in its light theme, lazygit draws a light interface and a dark diff pane. Not checked live: it needs the desktop.

**Open question:** whether delta can detect the background at all when lazygit runs it. delta asks the terminal (an OSC 11 query); inside lazygit its output is not the terminal, so detection may fail and fall back to dark. If it does, dropping `--dark` is not enough and the theme has to be passed in, for example from the same source foot's theme switch uses.

**Plan:**

1. In foot's light theme, open lazygit on a repository with a change and look at the diff pane. Then remove `--dark` from the renderer command and look again.
2. If delta now picks light, done. If not, find how the theme switch exposes light or dark (the foot and lazygit theme scripts) and pass `--light` or `--dark` accordingly.

**Acceptance criteria:** in both foot themes, lazygit's diff pane matches the rest of lazygit, and `git diff` outside lazygit is unchanged.

## 32. List the packages a sysup run newly pulled in

**Requested 2026-11-15. Planning only:** make `sysup` say which packages an update installed
as new dependencies, so a package that silently grows is noticed. Found during a cleanup:
`gthumb` 4.0 (2026-11-12) moved to GTK4 and libadwaita and its upgrade installed 18 new
packages (`gtk4`, `libadwaita`, `gst-plugins-good` and its codecs), undoing the Qt-only move;
nobody noticed for days. paru does list the packages before its prompt, but new dependencies
sit among dozens of upgrades and are easy to miss.

**Idea:** extend `bash/config-drift --pacman-since`, which already reads `pacman.log` from
the byte boundary `sysup` records before `paru -Syu` (`_pacman_boundary` in
`zsh/functions/sysup.zsh`), to also report the run's `installed` (not `upgraded`) packages.
The log does not say why a package was installed, so name the package that required each
with a lookup after the run (`pacman -Qi` "Required By" or `pactree -r`). Count only
packages still installed when the run ends, so AUR build dependencies that paru installs
and removes again are left out. Report only; never remove anything.

**Decide first:** whether to also name packages that became orphans; how to keep the list
short after a large update.

**Scope:** planning only; this TODO does not change `sysup`.

## 33. Return to the window that sent a notification

**Opened 2026-11-19.** Start with an opt-in Mako action for notifications sent from Foot. Herdr pane routing is a follow-up once the sender can supply a pane ID. [Dotfiles issue #2](https://github.com/FarhadManiCodes/dotfiles/issues/2)

**Related work.** [Item 20](#20-open-external-links-in-a-predictable-browser-window-and-bring-it-into-view) investigates focusing the browser window that received a link. [Actionable media download notifications](#investigate-actionable-notifications-for-completed-media-downloads) explores Mako actions for opening the completed file or showing it in its folder.

**Omarchy finding:** Searching for `fantasi` matched any Hyprland window class or title containing that word, so a window that merely mentioned Fantasi could receive focus. The agents panel now passes the anchored pattern `^fantasi$` to `bin/omarchy-launch-or-focus`. The helper focuses the address of the first matching window or launches the app if none matches. Two windows with the same class or title can still match. [Omarchy commit `0558c72c4`](https://github.com/basecamp/omarchy/commit/0558c72c416fd08f3daa06bf6a6c21b27f1543a5)

**Later Omarchy refinement (`e7ed59e21`, `49161bd3b`):** a click now matches the sender's window by PID first and falls back to app name or desktop entry only when no window has that PID, because a window with the same name could go urgent first and take focus. The window ID carried in the action needs no such guess. For a sender that cannot supply one, such as the Herdr pane follow-up, use the same order: match by PID first, and by app ID only when no window has that PID. `niri msg -j windows` reports each window's `pid`.

**Local approach to investigate:** Identify the originating Niri window when the notification
is sent, then carry its window ID and a compositor-instance identifier into the action.
Check where the sender can reliably get both, including when another window already has
focus. Use an identifier that changes on every Niri start, such as a startup token tied to
the live Niri IPC endpoint. Verify the instance before registering an action and again
before focusing. If the window is closed or the instance differs or cannot be verified,
leave focus where it is. Use the existing Mako action path without adding a persistent service.

For overlapping clicks, investigate a generation counter in a file under `$XDG_RUNTIME_DIR`
keyed by that compositor-instance identifier. Confirm that the Mako action path can
provide a shared receive point that sees actions in click order across notifications.
At that point, assign and publish each action's generation under the lock before dispatching
its handler. Run the window lookup outside the lock. Take the same lock again to verify
that the generation is still current and that the focus request targets the verified Niri
instance. Hold the lock through Niri's reply.

**Acceptance criteria:** With two Foot windows sharing an app ID and title on different
workspaces, a notification sent from either window returns to that window even if focus has
since moved. With the sender closed, clicking leaves focus where it is.

For two overlapping “Return to sender” actions, the second click takes precedence. In one
test, let the shared receiver publish the first generation, then pause the first handler
before its lookup begins and deliver the second click. In another test, delay the first
lookup result. In both tests, let the second action focus its window before releasing the
first handler. Verify that the first handler sends no focus request after release and that
focus stays on the second window.

Restart Niri in a test session that reuses the Wayland display name and runtime directory.
Retain an old notification action and its generation state as fixtures across the restart.
Invoking that action leaves focus and the new instance's generation unchanged, even if the
old window ID now names another window. A notification from the new instance still returns
focus to its sender.

## 34. Check the panel blanks again after a media key on the lock screen

**Opened 2026-11-20.** The volume, mic, brightness and play keys carry `allow-when-locked=true` in `niri/config.kdl`, so they work on the lock screen and wake a dark panel. Whether the panel then goes dark again is unverified.

**Omarchy finding:** On Hyprland a bound key wakes the panel but never reaches the lock surface, so the blank timer is not re-armed and the lock screen stays lit until unlock or suspend. They now watch idle state while locked and blank again after the usual quiet period. [Omarchy commit `3869d6652`](https://github.com/basecamp/omarchy/commit/3869d6652)

**Local expectation:** `systemd/user/swayidle.service` dims at 290 s, locks at 300 s, powers the monitors off at 305 s and suspends at 900 s on battery. swayidle reads niri's idle notifications, which I expect niri sends for any input, bound keys included, so the timers should re-arm and the panel should blank again. That is not confirmed, and `niri msg` actions probably do not count as input, so it needs a real key press.

**Check:** Lock the screen, wait for the panel to go dark, press volume-up, and see whether it goes dark again about 5 minutes later.

**If it stays lit:** Find out whether niri reports activity for bound keys before touching the idle timers.

**Second check, added 2026-11-24:** the same lock-screen area after a suspend. The monitors power off at 305 s and the machine suspends at 900 s on battery or when the lid closes, so it can suspend with the panel already off. Whether niri lights the panel on resume, or only on the first key press, is unknown. Omarchy's Hyprland did not light it, and the panel stayed dark after the lid opened. [Omarchy commit `eb7cfd015`](https://github.com/basecamp/omarchy/commit/eb7cfd015) lights the screen on a resume that finds it blanked. To test, lock the screen, wait about 5 minutes until the panel is dark, then run `systemctl suspend` or close the lid, open it, and see whether the panel lights without a key press. If it needs a key press, the cost is one key press, so decide whether it is worth a `power-on-monitors` call from the resume path.

**Acceptance criteria:** After a locked-screen media key, the panel goes dark again within the usual quiet period, or the cause is recorded and fixed. After a resume that found the panel off, the panel lights without a key press, or the key press is accepted as the cost.

## 35. Audit why Ly waits 2 s for iwd at boot

**Opened 2026-11-24.** Audit first; change nothing until the findings are read.

**What is measured:** `systemd-analyze critical-chain ly@tty2.service` shows Ly starting at 3.655 s after `systemd-user-sessions.service`, which waits on `network.target`, which waits on `iwd.service`. iwd takes 2.1 s to start (2.16, 2.16, 2.16 and 2.11 s over the last four boots, 2.110 s this boot). Almost all of that is `ExecStartPre=/usr/bin/sleep 2` in `/etc/systemd/system/iwd.service.d/override.conf`. The whole boot is 21.8 s, of which firmware is 10.4 s and the initrd 3.2 s, so the best case is a login prompt about 2 s sooner.

**What the history says:** Nothing records why the sleep exists. Both drop-ins first appear in commit `983febf` (2026-09-04), which only began tracking files that already existed in `/etc`; the tracked and live copies are identical. `override.conf` calls the sleep "a 2-second buffer to let the hardware wake up". The same week `fix-wifi.sh` (`d0de7f9`) was removed because the ath11k resume bug it worked around was fixed in the kernel, so the sleep may be from the same era of QCNFA765 trouble and may be obsolete too. This is a guess; no commit says so.

**A second problem:** `etc/README.md` says `nowait.conf` clears iwd's packaged `Before=`. It does not: `systemctl show iwd.service -p Before` still lists `network.target`, so iwd still holds up the target and Ly. A drop-in cannot clear ordering, so either the file does nothing and should go, or it needs a different mechanism.

**Audit steps:**
- Read the journal and the iwd and ath11k messages on a boot with the sleep removed for one test, to see whether iwd fails or the interface is late without it. `Restart=on-failure` already covers a failed start.
- Check what `After=dbus-broker.service`, `Before=` and `Wants=` in `nowait.conf` do on the live system, using `systemctl show iwd.service`, and whether any of it has an effect.
- Compare the options by what each saves and what it risks: drop the sleep; stop Ly waiting for the network by replacing `systemd-user-sessions.service` whole; or leave it. A full-unit replacement does not follow later systemd package changes.
- Several boots with wifi checked each time before choosing, since the original fault was intermittent.

**Acceptance criteria:** The reason for the sleep is known or recorded as unknown. The README matches what `nowait.conf` does. Any change is measured against `systemd-analyze` over several boots, with wifi up on each.

## 36. Remove the stale mate-polkit startup entry

**Opened 2026-11-25.** The read-only Omarchy review confirmed that live `niri/config.kdl` still tries to launch `/usr/lib/mate-polkit/polkit-mate-authentication-agent-1`. The executable and package are absent, as expected after the September 18 removal recorded in [revisit.md](revisit.md). The Arch `polkit` package is installed and `polkit.service` is active.

**Scope.** Remove the obsolete startup line and the matching dependency entry in `niri/README.md`. Update item 28 so its planned `sysup` restart report does not assume a graphical agent starts at login. Keep `polkit` and the existing terminal authorization paths. Once done, update the "Nothing else to clean up" line in revisit.md's mate-polkit entry.

**Acceptance criteria.** The Niri config validates, and a normal login no longer attempts to spawn the missing executable. The README and restart plan describe the actual startup helpers.

## 37. Discuss whether to measure battery drain during sleep

**Opened 2026-11-27. An open discussion, not a decision:** nothing is agreed beyond looking into it, and no hook is to be written before that talk.

**What is known.** The kernel reports hardware sleep time in `/sys/power/suspend_stats/last_hw_sleep` (microseconds). The 2026-11-26 suspend from 22:44 to 23:16 lasted about 1,944 s by the journal, with 1,942 s in hardware sleep. The journal records suspend entry and exit, but no record of the energy used was found: `upower` is inactive and the history file checked ends in May. `batt` shows only the current charge and draw. No drain problem has been recorded.

**To check.** Whether overnight drain has been noticed at all; whether `BAT0/energy_now` read before and after a suspend gives a believable figure; and whether the answer justifies another hook in `system-sleep/`.

**One possible shape, if wanted.** A small hook that logs battery energy, AC state and hardware sleep time to the journal before and after suspend, with no history file or display. Item 8 covers the separate wake at the 5% battery alarm.

**Omarchy reference:** [`f7bdd8378`](https://github.com/basecamp/omarchy/commit/f7bdd8378e5e14463e4c5587e747feede409489c), `default/systemd/system-sleep/omarchy-sleep-stats`, records energy and hardware sleep time across suspend and keeps a history for its power panel.

## 38. Check why panel self refresh is turned off

**Opened 2026-11-27. A check, with nothing decided:** no boot setting changes before the findings are read.

**What is known.** The kernel command line carries `amdgpu.dcdebugmask=0x10`, which turns off panel self refresh (PSR v1 and PSR-SU). The running system has it, as did the boots sampled from 2026-09-28 on. [etc/README.md](etc/README.md) calls it "an AMD GPU workaround"; the dotfiles history and the earlier Codex messages searched gave no further reason. `/etc/default/grub` is not tracked.

**To check.**
- Why the flag was added: which symptom, on which kernel.
- Whether the eDP panel supports PSR or Panel Replay, and which one is active with and without the flag (amdgpu debugfs, needs root). `0x10` turns off PSR only; Panel Replay has its own bit (`0x400`) and is on by default from DCN 3.1.4, the display core here, so without this the idle-draw comparison may not compare what it means to.
- Idle battery draw with and without the flag, for one boot each from the GRUB editor so nothing persists: same brightness, a still screen, runs back to back, each read after `BAT0/power_now` has settled. How long that takes on this machine is unmeasured: measure it first (the 30–50 s in Omarchy's guide is for a Snapdragon battery driver).
- Flicker, freezes and resume from suspend while the flag is off.

**Then decide** whether to keep the flag, with the reason recorded next to it, or remove it. The expected saving is unknown; a workaround of this kind may be there to stop flicker or freezes.

**Omarchy reference:** [`63695003a`](https://github.com/basecamp/omarchy/commit/63695003a) turns PSR on for a Snapdragon OLED laptop and reports the idle saving there; its [Snapdragon tuning guide](https://github.com/basecamp/omarchy/blob/5c799c21ea0b7b152da65b365d11ca9c794821d8/agents/skills/snapdragon-power-tuning.md) holds the measuring rules. The figures come from different hardware.

## 39. Check whether to report unexpected packages from outside the repos

**Opened 2026-11-27. Low priority, a check with nothing decided.** Nothing is wrong today.

**Why.** A package that leaves the repos stays installed. Omarchy reports that when Arch dropped an old .NET runtime, its AUR helper tried to build it from source and the update failed. `sysup` uses `paru`; no check was found in the `bash` or `zsh` scripts that reports a newly foreign package.

**Known state.** `pacman -Qm` lists `pandoc-bin`, `paru` and `shellcheck-bin`.

**Isolated test scenario (2026-12-16).** Exercise the real `paru` update decision used by `sysup` (`paru -Syu`) with disposable pacman databases, an isolated home and fixture repository and AUR responses. Start with an installed package from an official repository, then omit it from the synced repository. Offer a newer AUR package with the same name and record whether `paru` proposes it. Repeat with no AUR entry, and include an intentionally installed AUR package with a newer version as a positive control. Capture the proposed actions before any build or installation, with all package data confined to the fixture.

**Follow-up decision.** If `paru` offers the same-name AUR package, consider warning about newly foreign packages first. Evaluate whether `pacman -Qm` against a short expected list is enough and whether the warning belongs in `config-drift` or `sysup`.

**Omarchy reference:** [`c0987eac7`](https://github.com/basecamp/omarchy/commit/c0987eac74a5454b5dc98eb2dffdbacc1cc2a34c) removes the dropped runtime only when a pacman removal preview succeeds.
[`f6c938cb4`](https://github.com/basecamp/omarchy/commit/f6c938cb4f03410a1351db3e22fb694c748fe634) uses pacman's validation and packager metadata to identify likely repository builds among foreign packages and exclude them from its AUR update. That metadata is a heuristic for package origin.

## 40. Decide how far back a standalone pacman check looks

**Opened 2026-11-27, from the review of the initramfs check fix. Nothing decided.** This was already the case before that fix.

**What is wrong.** Run on its own, `config-drift` checks only the last pacman transaction (`check_last_pacman_transaction` in `bash/config-drift.d/pacman-transaction.sh`). If a kernel upgrade's initramfs build fails and any later transaction follows, such as `pacman -S ripgrep`, the section reads clean and the broken image goes unmentioned before reboot. `diagnose-boot-or-suspend` sends readers to this check for initramfs failures. `sysup` is not affected: it passes `--pacman-since` and every transaction after that point is checked.

**To decide.** Whether to look back to the last transaction that rebuilt an initramfs, to everything since the current boot, or to keep the last transaction and say so in the section header. Then add one test for the case above.

## 41. Start each pacman transaction block where pacman starts it

**Opened 2026-11-27, from the review of the initramfs check fix. Nothing decided.** This was already the case before that fix.

**What is wrong.** libalpm runs PreTransaction hooks before it logs `[ALPM] transaction started`, and both block splitters in `bash/config-drift.d/pacman-transaction.sh` cut at that line. This happens on every transaction here: `05-snap-pac-pre.hook` (the pre-update snapshot) runs first. In a `sysup` run, the first transaction's pre-hook output is dropped. A later transaction's pre-hook output is checked as part of the transaction before it. In a standalone run, the last transaction's pre-hook output is dropped. A failed pre-update snapshot printing `==> ERROR` would not be seen.

**To check.** Start a block at the `[PACMAN] Running` line, or at the first `[ALPM] running` after the previous `transaction completed`. Confirm against the real log that the replay still flags only the known 2025-11-20 failure, and add one test with an error in a pre-transaction hook.

## 42. Reject invalid arguments before maintenance changes

**Requested 2026-12-21.** `sysclean` checked only its first argument. A typo such as `--al` or a help request started routine cleanup, while `--all extra` started deep cleanup.

**`sysclean` is guarded (2026-12-27).** It now validates the whole argument list before the shpool handoff, as described below; the three tests are in `tests/test_sysclean.py`. The other helpers are still open.

**Behavior to implement.** Validate the full argument list before starting shpool or invoking any cleanup step. Keep routine cleanup with no arguments and deep cleanup with exactly `-a` or `--all`. A standalone `-h` or `--help` prints usage and returns success. Any other argument list prints usage to stderr and returns 2, following the existing `sysup` convention.

**Acceptance criteria.** In isolated `tests/test_sysclean.py` fixtures, exercise help, a misspelled flag, an unexpected operand and an extra argument after `--all`. Verify their exit statuses and that none starts a shpool session or reaches a cleanup step. Verify the three supported cleanup invocations still select their existing modes with stubbed commands.

**Other findings.**

- [`install.sh`](install.sh) and [`install-root.sh`](install-root.sh) ignore arguments. A help request or unsupported option can start user or system configuration installation. These are the next priority after `sysclean`.
- [`zsh/update-plugins.sh`](zsh/update-plugins.sh) ignores arguments and can start cloning or pulling plugins. Lower priority.
- [`vr`](zsh/functions/virtualenv.zsh) uses the first argument as the environment name and ignores extra arguments. It prompts before deletion, so this is lower priority. Require exactly one environment name for removal and keep the confirmation.

The installers and plugin updater should keep their no-argument behavior, show usage for standalone help, and reject unsupported arguments before doing work. Verify help and invalid invocations in isolation with no configuration writes, plugin updates or environment deletion. `sysup`, `herdr-cargo` and `powermenu` already reject unsupported arguments.

**Omarchy reference:** [`f4a154927`](https://github.com/basecamp/omarchy/commit/f4a154927226b9283315300bb5a5dff1620c4d22) rejects extra arguments to its package-cache prune helper before it runs.

## 43. Remove the `linux-firmware-atheros` hold

**Opened 2026-12-27. The hold is in place; nothing else to do until a fixed firmware release exists.**

**What is wrong.** `linux-firmware-atheros` 20261224-1 does not start this machine's Wi-Fi card (Qualcomm QCNFA765, WCN6855 hw2.1). After the 2026-12-25 upgrade, six of the nine boots between 2026-12-27 21:34 and 22:16 logged `ath11k_pci … failed to power up mhi: -110` and `probe with driver ath11k_pci failed with error -110`, so no `wlan0` existed; of the other three boots, one was powered off about a second into probing and two stopped in emergency mode when `/boot` failed to mount, before the driver ran. `linux-lts` (6.18.71-2-lts) is one of the six that failed: booting the LTS kernel does not avoid this. The same kernel, 7.3.11-arch1-2, worked before with 20261124-1 and again after the downgrade, and for this card the two packages differ only in `WCN6855/hw2.0/amss.bin.zst`. Reported upstream as [kernel Bugzilla 222492](https://bugzilla.kernel.org/show_bug.cgi?id=222492); the report on the Arch forum is [topic 315910](https://bbs.archlinux.org/viewtopic.php?id=315910).

**What is done.** `IgnorePkg = linux-firmware-atheros` in `etc/pacman.conf` keeps `sysup` from reinstalling 20261224-1. The machine is on 20261124-1, downgraded from the Arch Linux archive.

**Removal steps.** Do them in this order, and only once a release newer than 20261224-1 is in the repositories. A newer release is not proof of a fix: one person on the forum thread reports a later `-2` build still leaving the Wi-Fi missing.

1. Remove the `IgnorePkg` line and its comment from `etc/pacman.conf`, and apply the file with `sudo install -m 0644 -o root -g root etc/pacman.conf /etc/pacman.conf`. Check with `diff /etc/pacman.conf etc/pacman.conf`.
2. Run `sysup`, or `sudo pacman -Syu linux-firmware-atheros`. Without the refresh, `pacman -S` would read the local sync database, which still offers 20261224-1. Confirm `pacman -Q linux-firmware-atheros` shows a version newer than 20261224-1 before going on.
3. Shut down fully, unplug the charger, wait 30 seconds or more, then power on. A normal reboot was not enough for several people on the thread when switching between these firmware versions.
4. Confirm the card started: `journalctl -b -k -g ath11k` shows a `fw_version` line and no `failed to power up mhi`. Then confirm `wlan0` connected.

**If step 4 fails:** put the `IgnorePkg` line and its comment back in `etc/pacman.conf`, apply it to the live file exactly as in step 1 (`sudo install -m 0644 -o root -g root etc/pacman.conf /etc/pacman.conf`, then check `diff /etc/pacman.conf etc/pacman.conf` prints nothing), and reinstall 20261124-1 with `sudo pacman -U /var/cache/pacman/pkg/linux-firmware-atheros-20261124-1-any.pkg.tar.zst` (it was in the cache on 2026-12-27; otherwise use the archive link in the Arch forum thread). Then repeat the full shutdown in step 3. Editing only the tracked file leaves the live file unheld, and the next `sysup` would install the broken release again.

**Acceptance criteria.** A release newer than 20261224-1 boots with the `fw_version` line present and `wlan0` connected, checked after a full power-off. Then remove the hold here and in `etc/README.md` and `docs/system-notes.md`, which both say the file differs from the shipped default in three uncommented lines.

## 44. Two boots stopped in emergency mode because `/boot` did not mount

**Found 2026-12-27 while diagnosing item 43. Cause unknown. Nothing to do unless it happens again.**

**What happened.** Two boots on 2026-12-27, at 22:12 (kernel 7.3.11-arch1-2) and 22:14 (kernel 6.18.71-2-lts), reached emergency mode during the Wi-Fi troubleshooting. Both logged `mount: /boot: unknown filesystem type 'vfat'.` and `Failed to mount /boot.`, and neither reached the Wi-Fi driver. The boot at 22:07 and the boot at 22:16 on the same kernels mounted `/boot` normally, and every boot since has as well.

**What is not known.** Why `vfat` was unavailable in those two boots only. They came between other reboots of the same kernels, so it is not a missing kernel module in the installed images, and it is not the firmware: the Wi-Fi failure in item 43 happens later, after `/boot` is mounted. The journal does not record what was tried in the boot that ended at 22:11.

**If it happens again:** before rebooting out of emergency mode, note the kernel and run `journalctl -b -k -g 'vfat|fat'` and `lsmod | grep -E 'vfat|fat'` from the emergency shell. Then check item 40, since a failed initramfs rebuild is one way a module can go missing.
