# Handoff

Where the work stands for the next session: what is committed and waits on the owner's
go-ahead to push, what is in progress, and the Xbox 360 code review's open items. A plan: each
item is deleted as it is done, and the file with the last ([docs](DEVELOPMENT.md#docs)). The
rules it works under are [`../AGENTS.md`](../AGENTS.md)'s; the road ahead is
[`ROADMAP.md`](ROADMAP.md).

## Committed, not pushed (2026-12-13)

Nothing below is pushed or pinned: each push and pin waits on the owner's go-ahead
([the rule](../AGENTS.md#rules)). Every launcher branch builds warning-free and passes its
suite headless, none skipped (2026-12-13, after ENG.75): `scripts/dx.sh test` for linux-x86_64
74 of 74, linux-aarch64 74, windows-x86_64 63 under Wine, xbox360 64, trimui-smartpro 63,
android 63; the engine builds warning-free for linux-x86_64, linux-aarch64, trimui-smartpro,
windows-x86_64 and xbox360. `scripts/dx.sh check` fails only as it must before the push: each
repository past its pin, and the docs' 7 links to the `android` branches GitHub has not yet.
The console runs this state's build; the Air X the one before ENG.75 (deusex-launcher `android`
`e05ec11`), its pad layout in a multiplayer game not yet played there.

- **The workspace** (`main`): Android's CI and docs, the tests made headless and strict
  (`dx.sh test` fails on a skip), the push rule, the roadmap, bugs.md's fixes and rulings,
  DXController's fork in the docs, `check-docs.sh` taking links into the fork as they are.
- **DXEngine** (`main`): WIN.57 (three keys' codes), WIN.45 (the X11 window's pointer held from
  the start), NET.52 (a `TcpLink` opened again on a failed connect), HDTP's coronas and sprites
  sized by `USize`, the owner's rulings in NATIVES.md (ENG.40, WIN.54, REN.92 by choice; a mod's
  HD mips), the harness's mods (`DXCAP_SOURCE_INI`, `DXCAP_MOD_DLLS`, `DXCAP_PACKAGE_DIR`,
  `ModStartConsole`, `tools/dxcap/mods.sh`), `intlkeys.py`, `scroll2d.py` and `NavMPConsole`;
  ENG.74's engine half (a join DXController's `DeusEx.u` cannot make handed to the launcher,
  `join-handback`), merged into `android` (081a1afa) and `xbox360` (52cd273d), each device
  joining a stock server from the game's own menu with it.
- **DXEngine** (`xbox360`): LPORT.29's start screen
  (`DXEngine-xbox360/DXEngine/Xbox360/StartScreen.cpp`, 09f5127b), past its merge of `main`.
- **dx-reverse-info** (`main`): `windrv-dll.md`'s keys with no `EInputKey` of their own.
- **deusex-launcher**, every port branch (`linux-x86_64`'s, then cherry-picked): the tests
  trusted, fast (510 s to some 30 for the UI scripts) and headless with a stand-in install;
  LPORT.19 (64-bit times, `--install-desktop`'s failure in a box); Multiplayer's Connection row;
  HX's co-op in `docs/LAUNCHER.md`; DXController from our fork's release `v1.6.1-pem.1`
  (`cmake/deps.lock`, ENG.73: the multiplayer screens' navigation); ENG.74's launcher half (the
  join handed back started again on its server without the mod), ENG.75 (the mod's layout on
  the engine's pad for a multiplayer game where it is always on) and LPORT.29's joining page.
  `xbox360`'s and `android`'s port READMEs have the join in Verified. `android` adds the Touch
  rows on the Controller page, and its port's README the multiplayer screens by the pad in
  Verified.
- **Android** (DXEngine `android`, deusex-launcher `android`, never pushed): the port whole
  (PLAN.md's phases 1 to 3), DXEngine's `android` branch at `main` by its merge 081a1afa.
  Before its push: its release key in the workspace's secrets (the keytool command and the four
  `ANDROID_*` secrets, [CI](DEVELOPMENT.md#ci)); then its pins (`scripts/engine.sh pin android`,
  `scripts/launcher.sh pin android`).

## In progress

- **ENG.76, a stall once a minute on a public server**, on the console, on one map: no cause
  in the logs. Its hook and how to run it are in [bugs.md](bugs.md#eng-the-engine-its-input-and-its-config):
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
  `DeusEx.exe`, there being no Windows here: should dsgls take it and release, the launchers'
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
- **`main` against the original**, where the review's scripted runs did not reach: STAT CACHE's figures, the
  lip sync's lead timed on the console, the SDL3 mix loop, which the console alone builds.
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
