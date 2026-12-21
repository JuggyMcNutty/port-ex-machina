# Handoff

Where the work stands for the next session: what is in progress, and the Xbox 360 code
review's open items. A plan: each item is deleted as it is done, and the file with the last
([docs](DEVELOPMENT.md#docs)). The rules it works under are [`../AGENTS.md`](../AGENTS.md)'s;
the road ahead is [`ROADMAP.md`](ROADMAP.md).

## In progress

- **The PortMaster package**: pinned, `DX-portmaster.zip` in the workspace's release from the
  pins' run, the Smart Pro's own build and branch retired (2026-12-20). The Smart Pro plays it
  under spruceOS's PortMaster, the R36H under dArkOS4Clone's, the Brick with the layout for no
  sticks (the devices' table in the `portmaster` branch's port README); ROCKNIX is not run (the
  owner's, 2026-12-19). Next: the PortMaster-New pull request, the owner's, its
  testers for the firmwares not run here.

- **Committed, not pushed** (the owner's go-ahead due; then the pins, `LAUNCHER-PIN.txt`'s
  `trimui-smartpro` line dropped in the working tree for the pins' commit): DXEngine `main`
  `49c118ab` (docs), `f757a572` (the pad's shift, the d-pad round the wheels, an Axis's
  `RAMP=`), `b0943054` (the profiling hooks re-based); `xbox360` `24bdd146` and `android`
  `197a2e77` (main's doc lines), then `main` merged into each, `cfc8ef95` and `ad57093d`;
  dx-reverse-info `054269c`;
  dxlauncher `portmaster` `82d9c12` (the layout for one stick or none), `5763c6d` (every map
  under each preset, the package's licences and README, device-sh.sh, zip-check.sh),
  `0a3f6fd` (LPORT.40 among its known defects) and `c0abb53` (the Brick's every map under each
  preset, the defaults kept), and each
  branch's README for its players (`main` `8b666d8`, `linux-x86_64` `1762dea`, `linux-aarch64`
  `c061d4e`, `windows-x86_64` `227f531`, `xbox360` `394969d` and `13d440a`, `android` `a98d3b6`); this
  repository's
  retirement of the Smart Pro's build, the release-notes guard (`scripts/ci.sh notes`) and
  `RELEASE-NOTES.md`; and GOG's installer's `d79c1b9` (below).

- **GOG's installer unpacked by DXLauncher** (the owner's approval of its plan, 2026-12-20): a
  player with no PC gives the launcher GOG's offline installer, and the first run unpacks the
  game from it, on every port but the recreation's `main`. Committed on local branches of their
  own, not yet on the ports' branches: `gog-installer` on linux-x86_64's `1762dea` (17 commits,
  `7024a6d` to `414cb0a`), and on each other port's head its cherry-picks, tailoring and docs as
  `gog-installer-<port>`: linux-aarch64 `6a0c856`, windows-x86_64 `0df2f3b`, android `ecdeb47`,
  portmaster `efe5426`, xbox360 `c56a2ac` (its own: `dxl_fs_replace` giving `game:` by its device
  path, as the console refuses a rename into another folder through `game:`). The game focuses
  the installer where `--game`'s folder holds no game (the owner's choice). This repository's
  `d79c1b9`, on `main`, links `reference/` into each launcher checkout and has CI skip
  `test_installer_gog` and `test_inno_corpus`; until a port's branch takes the feature's
  `.gitignore`, `reference` shows untracked in its worktree, never to be added. On each branch
  `dx.sh test` passes, windows-x86_64's under Wine too, its cross build is warning-free, and
  PortMaster's package passes its checks. GOG's real installer, through the first run's pages,
  unpacks the same 290 files, byte for byte, and the game plays from them: on linux-x86_64
  (Xvfb; DXController's `DeusEx.u` made from the unpacked one), on the R36H (exFAT) and the
  Brick, on the Air X (into Games/DeusEx, the owner's copy there moved aside for the run and
  put back) and on the Xbox 360 (into `game:/Game`, in 2 min 17 s); on Windows 11 in the VM
  (NTFS; `GetDiskFreeSpaceExW` refusing a drive with no room) at the heads before the focus and
  the move up's change. Each run's shots and logs are in
  `build/scratch-keep/gog-installer-2026-12-20/`. With the owner's go-ahead: each port's
  branch fast-forwarded to its `gog-installer` branch (`git merge --ff-only`), a line for each
  port in `RELEASE-NOTES.md`, then the push and the pins (port-ex-machina-release).

- **The CMake 4.5 fix on the console and the Air X** (the owner's, 2026-12-19): the release's
  `xbox360` and `android` apps run there, the fix having changed their host builds alone.

- **The site** (`port-ex-machina-site/`, beside the repositories and in none) follows the
  owner's review of 2026-12-17; its README says what it shows and what the owner ruled out.
  The owner hosts it himself, its address due: of its tools, `package.sh` packs the upload
  (`build/site/port-ex-machina-site.zip`), and `set-address.sh` gives the page its address
  when it has one.

- **The Xbox 360's runs due**: LPORT.27's second mod (its `-2`), then NET.49's and AUD.30's,
  by `build/scratch-keep/release-2026-12/xbox/runs/kit/README.txt` (their hooks, relay and
  timelines). X.19 can freeze the console mid-run, its clean-up never run: what a run changes is
  saved first and put back after (the kit's `restore-console.sh`). The console runs the clean
  build of the pins, the owner's files as they were before the runs.

- **ENG.76, a stall once a minute on a public server**, on the console, on one map: no cause
  in the logs. Its hook and how to run it are in
  [bugs.md](bugs.md#eng-the-engine-its-input-and-its-config):
  apply `build/scratch-keep/xbox360-hitch-hook.patch` to `DXEngine-xbox360`, build and deploy,
  `tools/netlog.py` running on the PC, play on DXMP_Smuggles2_revisited until it stalls; take
  the patch off before any commit (its lines are `TEMPORARY DEBUG TOOL`).

- **DXController's fork**,
  [JuggyMcNutty/DXController](https://github.com/JuggyMcNutty/DXController), pushed and released
  (`v1.6.1-pem.1`, the owner's go-ahead, 2026-12-12; branch `multiplayer-nav`), its clone
  `build/dxcontroller-src/src` on this machine alone. Beside the clone: `setup-gamedir.sh` (the
  game's System, the SDK's UCC and a Wine prefix) and `build-dxcontroller.sh`, which builds
  `DXController.u` under Proton against v1.6.1's `DeusEx.u` (`build/dxcap/dxc/`): UCC's
  batchexport of the stock source asserts in its class exporter, cause not found, so a change to
  the fork's `build/dxcontroller-src/src/DeusEx/Classes` overlay needs that solved first.
  `padpress.sh` presses the Air X's own pad over adb (`sendevent`). Its addition is offered
  upstream as [dsgls/DXController#9](https://github.com/dsgls/DXController/pull/9) (branch
  `multiplayer-screens-nav`, on dsgls's `master`, the same scripts), not run on the original
  `DeusEx.exe`: should dsgls take it and release, the launchers'
  `cmake/deps.lock` can go back to his release. On the Air X from this session: the app's
  DXController.u (its files folder's app-data/dxcontroller) the fork's (v1.6.1's kept as
  `.v161`; the next APK install copies the same file), and the default profile's `DeusEx.ini`
  with `[DXController.DXControllerDebug] bNavDebugLog=True` added (the ini before kept as
  `DeusEx.ini.before-navlog`): put back, or left, as the owner likes.
- **The "run due" items** ([ROADMAP.md](ROADMAP.md)): the tools are installed (weston, cage,
  mutter, fcitx5 with Mozc; Xvfb at `:77` for X11 runs, lavapipe for Vulkan); WIN.46's uinput
  device, `tools/dxcap/scroll2d.py`, is written beside `MouseLookConsole`, its run not made.

## The Xbox 360's code review

The review of the Xbox 360's port, its fixes pushed and pinned. Its reports, one a piece of
code, are on the development machine alone, in `build/review/reports/`: `E1` and `E2a`, `E2b`
(the engine's `xbox360` branch), `E3` to `E5` (the engine's `main`), `L1` to `L3` (the
launcher's `xbox360` branch and its port's folder), `W` (this repository's scripts and CI). An
item below names its report.

### Still to run

- **On the console**: the hand-back's fallbacks (lines past the launch data, an end for want
  of memory, an exception off the engine's thread), the launcher's stop said on its window,
  the Mods page while a profile is made, `consolecap.sh` since its fixes, and the game played
  by hand.
- **`main` against the original**, where the review's scripted runs did not reach: STAT CACHE's
  figures, the lip sync's lead timed on the console, the SDL3 mix loop, which the console alone
  builds.
- **Sanitizer runs of a net game**: a listen server's map change, a client's join, a demo's
  playback and an HX travel, the map's collection now within its load (`E5`).
- **On GitHub**: a pull request's run in DXEngine or the launcher into an `xbox360` branch.

### Upstream

The port's vulkan4xenon patch offered as
[vulkan4xenon#2](https://github.com/xenosworks/vulkan4xenon/pull/2), dropped once
[vulkan4xenon#1](https://github.com/xenosworks/vulkan4xenon/issues/1) is taken; xbdm's
screenshot of a title started from the dashboard
([xsdk#6](https://github.com/xenosworks/xsdk/issues/6),
[LUI.25](bugs.md#lui-the-launchers-screens-and-ui-kit)).

### Found and not yet fixed

The launcher's `xbox360` branch:

- **A mod's native code is not checked on the console** (`L1` C1): known and said in the
  branch's `docs/LAUNCHER.md`, the engine's features still naming `audit-natives`.
- **`DXLauncher.args`' words taken again at every hand-back** (`L1` C11): a development file's.
- **No host test of the console's pages** -- Welcome, Home and Mods as the console cuts them,
  the still pad -- nor of `src/platform/xbox360/`'s files but the game's start (`L2` 9).
- **`xbdm.py`'s sync trusts its manifest** for a file present at its size (`L3` C6).

### Suspected, for a run on the console

Not proven by reading; each wants the console.

- XAM's keyboard opened for the first signed-in user, not the pad in use (`E1` S1).
- The pad reaching the game while XAM's keyboard is open (`E1` S2).
- The title ending of itself with the keyboard or the Guide open, which xsdk's notes say hangs
  (`E1` S3).
- The light maps' 8-bit pages under the software device (`E1` S4).
- A scene shader's variant compiled at its first draw: a held frame in play (`E2b` 3.1).
- The engine's log's lines as DXLauncher's scanners take them (`L1` S3).
- The software renderer taken after the Vulkan one fails (`L2` S2, `L3` S4).
- A scripted run interrupted with the console's saves set aside (`L3` S5).

### Not reviewed

- The generated shaders of the launcher's renderer, `ports/xbox360/sdl3/vulkan/`'s header,
  against their GLSL sources.
- vulkan4xenon's shader translator, and the engine's texture uploaders on a big-endian machine
  beyond what the readback's review settled.
- The launcher's `src/core/` readers of the game's files for byte order, beyond a search for
  the pattern.
- DXEngine's `xbox360` branch for readers of what `main` has since changed: a texture's mips,
  a missing property's test.
