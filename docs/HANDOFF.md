# Handoff

Where the work stands for the next session: what is in progress, and the Xbox 360 code
review's open items. A plan: each item is deleted as it is done, and the file with the last
([docs](DEVELOPMENT.md#docs)). The rules it works under are [`../AGENTS.md`](../AGENTS.md)'s;
the road ahead is [`ROADMAP.md`](ROADMAP.md).

## Committed, not pushed (2026-12-17)

Nothing below is pushed or pinned: each push and pin waits on the owner's go-ahead
([the rule](../AGENTS.md#rules)). Besides docs, a README's screenshots, `LAUNCHER-PIN.txt`'s
address and `scripts/check-docs.sh`, there is code: the launcher's build under CMake 4.5 on
every branch, its new `portmaster` branch and `scripts/ci.sh package`, so a push of pins that
moves a launcher branch builds and publishes ([what builds](DEVELOPMENT.md#ci)). Every pinned
checkout stands past its pin, which `scripts/dx.sh check` fails on until they are pinned.

- **The vendored SDL3 under CMake 4.5** (2026-12-18): the launcher's `linux-x86_64` `59a02f0`
  builds SDL3 in a folder apart from its source, CMake 4.5 having stopped SDL's configure
  beside it; its tests pass, 74 of 74. Picked onto `portmaster` (`8bca682`), `linux-aarch64`
  (`1a57a60`), `trimui-smartpro` (`047fb46`) and `windows-x86_64` (`52381e7`), and made by
  hand on `xbox360` (`474b2e9`) and `android` (`2156ecd`), where it changes only their host
  builds; each builds with no warnings and passes its tests (74, 63, 63 under Wine, 64 and 64).
  Due: `xbox360` and `android` run on the console and the Air X (the owner's, 2026-12-19).
- **The PortMaster package** (the owner's plan, 2026-12-18): the launcher's new branch
  `portmaster` (worktree `deusex-launcher/portmaster`), begun from `trimui-smartpro`'s unpushed
  `17b5cef`, `8bca682` to `63c2a97`; the workspace's `scripts/ci.sh package portmaster`
  (`19dad98`), bugs.md's LPORT.36 to LPORT.39, LUI.26 and WIN.65, `ROADMAP.md`, and
  `check-docs.sh`'s paths on a device. Not in `LAUNCHER-PIN.txt` or CI's matrix: that is the
  release's step, at the owner's go-ahead.
- **The playthrough** (the owner's word, 2026-12-17): the workspace's, DXEngine's and
  `linux-x86_64`'s READMEs say the game is played through end to end by hand, one playthrough,
  on linux-x86_64. No port's README says the game is not played through there, one engine
  playing on every port (the owner's, 2026-12-17): the words are out of `windows-x86_64`'s,
  `trimui-smartpro`'s, `xbox360`'s and `android`'s READMEs and of the engine's `xbox360`
  branch's. What a port's own runs show stays, in its README's Verified, and bugs.md's items
  keep their states, "the owner's play due" among them.
- **The docs brought to the project's state** (the owner's review, 2026-12-17):
  - The workspace's README: linux-x86_64's status with no "under heavy development", Windows'
    as it runs, on Windows and under Wine or Proton, the ports at feature parity for the most
    part; the original launcher recreated out of its features and screenshots, Bob Page at
    Area 51 in (`docs/screenshots/area-51.jpg`, its timeline
    `build/scratch-keep/site-2026-12/area-51.txt`); bug reporting as where a bug goes and what
    a report says.
  - `windows-x86_64`'s README and its port's: what is run on Windows 11 in the virtual
    machine, as the runs' commits record it, and what is untried there. Whether a PC with a
    GPU has run it on Windows is the owner's to say: the port's README has the virtual
    machine's runs alone.
  - DXEngine's README: Android, word for word as its `android` branch's README has it.
  - The launcher's `main`: the `xbox360` and `android` branches in its README's table.
  - `PORTING.md`: the `xbox360` and `android` branches' `LAUNCHER.md`, Android's engine
    branch, and the port files the two brought.
- **The launcher's repository by its name on GitHub, dxlauncher** (the owner's, 2026-12-17):
  every doc's links to it, in the four repositories and their branches, and
  `LAUNCHER-PIN.txt`'s address; `scripts/check-docs.sh` takes either name. The folder here and
  the program stay `deusex-launcher`. CI's scripts keep the old name, which GitHub redirects,
  until the next push of code (bugs.md X.26); `RELEASE-NOTES.md` keeps its one link by it, a
  change to that file publishing its text again.
- **`linux-x86_64` the launcher's default branch** (the owner's, 2026-12-17): the workspace's
  README, `DEVELOPMENT.md`, `PORTING.md` and the launcher's `linux-x86_64` and `main` READMEs
  say so, `main`'s opening as the recreation's own page. GitHub's setting is switched with
  the push, not before it: `gh api -X PATCH repos/JuggyMcNutty/dxlauncher -f
  default_branch=linux-x86_64`. The repositories' descriptions and topics on GitHub lack
  Android, and the launcher's leads with the recreation: new ones are the owner's to approve.
  The clone here, `deusex-launcher/main`, keeps `main` checked out, and its remote the old
  address, which redirects.
- **The engine's port branches**: `main` merged into `xbox360` and `android`, docs alone.
  `android`'s README is `main`'s; `xbox360`'s is its own, the branch's side kept wherever
  `main`'s README changes meet it (`git merge -X ours main`, after
  `git merge-tree --write-tree -X ours xbox360 main` shows the merge changes nothing else).
- **The audit's findings** (2026-12-17), found and not fixed: bugs.md X.26, X.27 and LPORT.35,
  each in `ROADMAP.md`.
- **`AGENTS.md`** is not yet brought to this state: its write waits on the owner's approval.
  The text is `build/scratch-keep/site-2026-12/AGENTS.md.new`, what it changes
  `AGENTS.md.diff` beside it: the `android` branches among its rules, `linux-x86_64` the
  launcher's default, the repository's name, the playthrough in its status, and the owner's
  rulings on what the READMEs and the site say.
- **The site** (`port-ex-machina-site/`, beside the repositories and in none) follows the same
  review; its README says what it shows and what the owner ruled out. The owner hosts it
  himself, its address due: of its tools, `package.sh` packs the upload
  (`build/site/port-ex-machina-site.zip`), and `set-address.sh` gives the page its address
  when it has one.

## In progress

- **The PortMaster package**: the Smart Pro plays it under spruceOS's PortMaster, the R36H
  under dArkOS4Clone's, the Brick starts and draws it (the devices' table in the `portmaster`
  branch's port README). The R36H (192.168.1.187, its stock login; 640x480, a Mali-G31 by
  KMSDRM): the launcher draws by SDL3's KMSDRM, and a new profile begins on OpenGL ES at
  640x480 (`63c2a97`), the engine's Vulkan making no surface there; its first profile is kept
  aside on the device, `/roms/ports/deusex/conf.before-m26`. Next: ROCKNIX's Wayland, which
  has no handheld here for now; the package's 640x480 screenshot; then CI and the release, and
  `trimui-smartpro` retired, each when the owner says.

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
