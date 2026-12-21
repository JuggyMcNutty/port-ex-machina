# Port Ex Machina -- agent guide

Deus Ex (UE1) on modern platforms:
+ our own launcher
+ our own engine, DXEngine, a hard fork of Surreal Engine
+ reverse engineering docs

All in four repositories side by side
([the repositories](README.md#the-repositories)).

Which doc holds what:
[the docs table](README.md#documentation).

Before changing anything, read
[`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md).

This repository is the workspace: from it we fetch the
others, build, stage, deploy and profile the ports, and pin the commits they build
([the commands](README.md#quick-start)).

This file is edited in place: change what changed, delete what is done, never append a log --
git is the record. Every session loads it, so keep it small.

## Rules

- **Ask the owner** when you are unsure what the proper path forward is.
- **Commit as JuggyMcNutty** (`11588877+JuggyMcNutty@users.noreply.github.com`), never the
  machine's global identity ([commits](docs/DEVELOPMENT.md#commits)).
- **Never commit the game's files**: no ini, `.int`, package, IDA database or capture, but for
  a README's screenshots ([docs](docs/DEVELOPMENT.md#docs)) and, the owner allowing it alone of
  what is made from the game's, DXController's patch from the stock `DeusEx.u` to its v1.6.1
  one (`DeusEx-v1.6.1.dxlpatch` in each port branch's `data/dxcontroller/`); never the mod's
  changed `DeusEx.u` itself, nor, in our four, `DXController.u`, fetched at its pin (another
  project's repository that ships a port, PortMaster-New's, may carry it: the owner's,
  2026-12-20). All four repositories are public. The RE is behaviour in our own words, never
  decompiled code.
- **Never push, pin or publish without the owner's go-ahead, given in this session for this
  push.** The owner decides, never the agent: not because the work is done, the checks pass, a
  plan or handoff lists the push as next, or an earlier session was told yes. A push of pins
  here starts CI and publishes a release to players, so it is stopped *before* any `git push`,
  `scripts/engine.sh pin`, `scripts/launcher.sh pin`, a pin's commit, or a `gh release`: report
  what is ready and ask. With the go-ahead, a change is committed in its own repository with the
  docs it affects, pushed, then pinned here and the pin committed.
- **A hard fork**: DXEngine is not in Surreal Engine's fork network; nothing is merged from it
  or sent to it, and its rules do not apply here
  ([how it is kept](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/ENGINE.md#how-it-is-kept)).
- **Launcher branches**: `main`, the original recreated as close to 1:1 as possible, and a
  branch per targeted platform, each tailored to it, so far that includes (`linux-x86_64`,
  `linux-aarch64`, `windows-x86_64`, `portmaster`, `xbox360`, `android`). `linux-x86_64` is
  the repository's default branch. None merges another: a change crosses only by a deliberate
  cherry-pick ([the branches](docs/PORTING.md#the-branches)). The repository is dxlauncher on
  GitHub; its folder here is `deusex-launcher/`, the name the launcher's program keeps.
- **Engine branches**: `main`, and a branch for a port whose engine has code of its own
  (`xbox360`, `android`), which holds that code alone and merges `main` at each pin; a change
  that serves every port goes on `main` ([an engine branch](docs/PORTING.md#an-engine-branch)).
  A change for speed that gives the original's results by another route, proven so, goes where
  any change goes; one whose results differ from the original's, or that would hold back
  another port or make another target harder to maintain, goes on `experimental-performance`,
  branched from `xbox360` and merging it, a branch of the clone here, not on GitHub.
- **Done** means `scripts/dx.sh test` and `scripts/dx.sh check` pass, and every cross port that
  ships ([the list](docs/DEVELOPMENT.md#the-development-platform-linux-x86_64)) builds
  warning-free, Windows' tests passing under Wine (`scripts/dx.sh test windows-x86_64`). An
  engine change is also proven against the original by a scripted run of both engines
  ([scripted runs](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#scripted-runs-of-both-engines)).
- **Docs** hold the current state only, each fact in one place
  ([docs](docs/DEVELOPMENT.md#docs)).

## Status

Each port's: [the ports](README.md#engine-ports); linux-x86_64 is the main platform developed
for. The game is played through end to end by hand on DXEngine, one playthrough, on
linux-x86_64 (the owner's, 2026-12-17). The Xbox 360's engine plays on the console, Liberty
Island drawn by the Vulkan device at some 26 frames a second, saves crossing to and from the
PC, a new game from the menu within its memory by scripted runs, DXController's among them
(ENG.62, the owner's game due), and runs as a dedicated server; DXLauncher's title plays it
there, handing the game to the engine's title and taking it back, its pages the console's: the
handhelds' tailoring, the settings cut, the game in `game:/Game` with no first run's pages, the
mods dropped in `game:/Mods` and switched on there, DXController always on, a public server
joined from the game's own menu without it (ENG.74, ENG.75). DXCapture's scripted runs on the
console (the port's `tools/consolecap.sh`), its sound among them, show it as the desktop but for
what the port's README's Verified names. The launcher's
branch `xbox360` holds the port (`ports/xbox360`), the engine's its code (`DXEngine-xbox360/`).
Android plays as one app (the launcher's and the engine's branches `android`): on a Mangmi Air X
with its pad and a Pixel 6 Pro by touch, DXLauncher its first activity, the engine in a second
process of the app, DXController always on, an on-screen pad where no pad is attached, Liberty
Island on Vulkan at some 40 frames a second on the handheld; its CI builds the APK, signs it
with the owner's release key and checks it ([CI](docs/DEVELOPMENT.md#ci)). PortMaster's
handhelds play one package, `DX-portmaster.zip` (the launcher's branch `portmaster`, built to
PortMaster-New's rules): on the TrimUI Smart Pro under spruceOS and the R36H under dArkOS4Clone,
and on the TrimUI Brick, which has no sticks, by the mod's layout reshaped for a d-pad. On every
port, a player with no PC gives DXLauncher GOG's offline installer of the game, and its first
run unpacks the game from it
([GOG's installer](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/docs/LAUNCHER.md#the-first-run)).
The road to 1.0 is
[`docs/ROADMAP.md`](docs/ROADMAP.md), the 1.0 release deferred by the owner; what is in
progress, [`docs/HANDOFF.md`](docs/HANDOFF.md).
The engine, [DXEngine](https://github.com/JuggyMcNutty/DXEngine) on branch `main`,
pinned by `ENGINE-PIN.txt`, plays the game as the original does but for what
[`NATIVES.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md)
lists. The launcher's `main` is the original `DeusEx.exe` recreated almost 1:1, and done: the
reference the port branches start from, changed only for a defect found (a missing feature is
one); `scripts/recreation.sh` builds, installs, checks and runs it. The RE,
[dx-reverse-info](https://github.com/JuggyMcNutty/dx-reverse-info), documents every binary read
([the binaries](https://github.com/JuggyMcNutty/dx-reverse-info/blob/main/README.md#the-binaries)).

## Decided

- **The project**: a cross-platform launcher for Deus Ex of our own, on our own engine. The
  original `DeusEx.exe` is the model, not a contract: each port's launcher departs from it where
  that serves the port, and the launcher's `main` keeps the original recreated beside it.
  linux-x86_64 is where the project is developed and tested ([porting](docs/PORTING.md)).
- **The engine is Deus Ex's alone**: no other game's code, nor Surreal Engine's platforms and
  tools that Deus Ex does not use
  ([how it is kept](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/ENGINE.md#how-it-is-kept));
  what is MSVC's alone is kept, neither built nor tested
  ([building](https://github.com/JuggyMcNutty/DXEngine/blob/main/README.md#building-and-running)).
- **DXEngine is developed first.** Porting work is taken up when the owner chooses.
- **Reading the original**: the game's DLLs are read when a need comes up and documented in
  dx-reverse-info. Only if needed: `SoftDrv.dll`, `WinDrv.dll` beyond its flags, the owner's
  `ALAudio.dll`, `OpenGLDrv.dll` beyond its gamma ramp (the look is judged against `D3DDrv`).
  Never: `Editor.dll`, `Window.dll`'s code, the Glide, Metal and SGL drivers, `Setup.exe`, the
  GOG DLL, `RGalaxy.dll`.
- **Mods**: the abandoned ones (HX, HXFix, Hotel Carone, The Zodiac) are read as the game's DLLs
  are, when a need comes up. Of the active ones (Deus Ex Randomizer, GMDX, Transcended, Revision,
  The Nameless Mod, Vanilla? Madder.) and the libraries they ship, nothing goes in a repository or
  is published: their content is played as it ships. One with native code of its own (Revision, The
  Nameless Mod, Vanilla? Madder.) does not play: its natives, and what its DLLs change in the
  engine, are its developers' work, not possible without their permission. Running them from the
  player's own DLLs (a mod loader) is set aside: what such a DLL changes in the original engine
  reaches only the loader's copy
  ([mods](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md#mods)).
- **DXController with every app**: dsgls's controller mod (GPLv3 or later) plays the game
  unless a profile's option says no. Its `DXController.u` is our fork's build
  ([JuggyMcNutty/DXController](https://github.com/JuggyMcNutty/DXController): v1.6.1 with the
  multiplayer screens' navigation, offered upstream) at a pinned release, fetched
  with a port's dependencies, never in our repositories; its changed `DeusEx.u`, v1.6.1's, is
  made on the player's machine by the patch DXLauncher ships; DXEngine's part is a mode of its
  pad, written from the mod's documented behaviour, none of its code
  ([the option](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/docs/LAUNCHER.md#dxcontroller),
  [the mode](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/ENGINE.md#the-pads-dxcontroller-mode)).
- **The tests run headless** (the owner's, 2026-12-12): the launchers' UI scripts on SDL's
  offscreen window, here and on CI's runners alike, a stand-in install where there is no game.
  The engines' scripted runs, which compare the original's pictures with DXEngine's, keep the
  desktop's display, one display for both
  ([the display](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#the-display)).
- **Every Linux build at glibc 2.28**: RHEL 8's, the oldest of the actively maintained mainline
  distributions (to 2029), so that every one runs it, linux-x86_64's too, not the build
  system's own; built with a buildroot toolchain, a GCC 13 on glibc 2.28, as Godot's Linux
  builds are ([the glibc ceiling](docs/DEVELOPMENT.md#gotchas-that-cost-time)). The engine's
  OpenAL Soft (LGPL) is built from its own copy and shipped beside it, as Windows', so a
  desktop with none plays.
- **CI builds at the pins**: the workspace's push of pins that change code builds every port
  on GitHub's CI and publishes the apps in a release here, the engine alone in DXEngine's and
  each port's launcher alone in dxlauncher's; DXEngine and the launcher run the same jobs
  on pull requests and by hand, never on a push, which would build against the old pins
  ([CI](docs/DEVELOPMENT.md#ci)).
- **The Xbox 360 on xsdk**: titles on the retail kernel of an RGH or JTAG console, developed and
  verified there, never on a devkit kernel shadowbooted (RGLoader), built by
  [xsdk](https://github.com/xenosworks/xsdk)'s toolchain (nxdk is the original Xbox's), its SDL3
  (SDL-xenon) and its Vulkan (vulkan4xenon), each pinned by commit; the engine a title of its
  own first, DXLauncher's title after; the console reached over xbdm; the launcher's branch begun
  from linux-x86_64, the console tailoring cherry-picked from the Smart Pro's branch (since folded
  into `portmaster`), and its settings cut to what the console can use: none it cannot take or
  that would hurt it there.
- **PortMaster's handhelds by one package** (the owner's, 2026-12-20): `portmaster`, built to
  PortMaster-New's rules, the engine on each firmware's own SDL2, GL and OpenAL, in the place of
  the Smart Pro's own build and branch; a device's sticks, PortMaster's `ANALOG_STICKS`, choose its
  controls, the mod's layout reshaped for one stick or none, the left trigger a shift. Its
  pull request is the owner's, opened where PortMaster's crew says (PortMaster-New or its
  multiverse) once PortMaster's testers have run the firmwares its template names.
- **Windows at 10 1903 or newer, x86_64**: the UCRT and a UTF-8 code page; built here by
  llvm-mingw (Clang), pinned as the SDKs are, the C++ runtime and SDL3 linked in, OpenAL Soft
  beside the engine as `OpenAL32.dll` (LGPL); proven under Proton's wine and on Windows 11 in
  a virtual machine ([dependencies](docs/DEVELOPMENT.md#dependencies)), which has no GPU, so
  the Vulkan device is not run on Windows itself. Its engine builds D3D11, which no launcher
  offers until it matches the Vulkan device.
- **What the READMEs and the site say** (the owner's, 2026-12-17): the game is played through,
  and one engine plays on every port, so no port's README says the game is not played through
  there; the ports are at feature parity for the most part; the original launcher recreated is
  the branch DXLauncher began from, never advertised as a feature; no picture sets the
  original beside DXEngine, the two meant to be alike.
- **The website**: one static page in `port-ex-machina-site/`, beside the repositories and in
  none, its words the READMEs' and its pictures copies of their screenshots; the owner hosts
  it himself, its address due (2026-12-17). Its README says what it shows and how it is made.

## To do

Decided work for later sessions, each deleted when it is done. The road to 1.0, every item
here and bugs.md's open ones in order: [`docs/ROADMAP.md`](docs/ROADMAP.md).

- **One linux-aarch64 engine build for every aarch64 target**, PortMaster's package's included
  (its launcher stays its own), with what differs between devices found at run time: every GPU
  fully supported (Snapdragon, Mali, PowerVR), on development boards the owner is acquiring; the
  engine's build-time device choices moved to run time (the package's borderless fullscreen;
  X11 and Wayland, compiled out of its build); one sysroot for all
  ([running on our devices](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/ENGINE.md#running-on-our-devices)).
- **D3D11 to parity**: windows-x86_64's D3D11 device brought to the Vulkan device's picture
  and features, then offered by its launcher, its GPU probe naming the D3D11 adapter
  ([where it stands](https://github.com/JuggyMcNutty/DXEngine/blob/main/README.md#for-advanced-users)).
- **Mods with no natives of their own**: The Zodiac, Hotel Carone, GMDX, Deus Ex Randomizer and
  Transcended each import into DXLauncher's Mods and play their menu and a new game's first map
  side by side with the original (DXEngine's `tools/dxcap/mods.sh`); next, each played a
  mission's length against the original. HX's co-op plays through DXLauncher, the original's
  `HX.exe` joining DXEngine's host too.
- **The Xbox 360 port**: a new game from DXLauncher's menu played on the console, the runs that
  reproduced its end at Liberty Island's start now within the title's memory (bugs.md ENG.62);
  the game played on the console at the owner's target of 720p at 30 frames a second
  (2026-11-24; 60 beyond the Xenon with the original's results, an island frame some 78 ms of
  work on all its threads; native 1080p wanting a display mode xsdk has not), 25.8 at 720p now
  (37.1 ms by 300-frame means; Hong Kong's market 30.2, 33.1 ms; Area 51's bunker 38.1,
  past the target), the GPU's frame 12.3 ms there, the engine's thread the limit (the port's
  README, Performance): the owner's choices (2026-11-23), each giving the same picture: the
  meshes' vertices and lights worked out on worker threads (done,
  DXEngine `4228f390`); the render device on a thread of its own, its calls recorded on the
  engine's thread (done, DXEngine-xbox360 `e23695c2`, and the sound's threads moved off the
  engine's hardware thread, `0f543ec4`); then exact increments, each 1-3 ms (done: the level's
  actors' passes for its lights, ambient sounds and brushes on the workers, a wet texture's step,
  the workers off the engine's core, `0ab985e4`; the light maps' casts by tables and in runs,
  their builds few and costly, DXEngine `f5a6ff38`, DXEngine-xbox360 `08ad5a59`; the visibility
  walk's geometry worked out on the workers ahead of the walk, its decisions the engine thread's
  in the original's order, DXEngine `bd1f73fe`, `29ee7509`, `b8691c95`; the tick's scripts
  profiled, some 6 ms on the island spread over some 50 functions, none alone over a fifth);
  then, the owner's choice (2026-11-25), more exact increments first, each 0.5-2 ms (done: the
  sky's spans appended where they go, its frame's grid from bits, its walk ahead, DXEngine
  `50a10a7a`, `6b39f9ca`; the light maps' lookups, 1.67 ms where 2.05, and the proxies' set-up,
  1.50 where 1.73, DXEngine `50de2372`, `cfaeeed8`; the HUD's 1.6 ms its scripts', none of the
  engine's own; the script interpreter's cost spread thin on the console, a virtual call's kept
  lookup measured no faster there); the owner's ruling (2026-11-28): next, the exact work the
  engine's thread still does moved to the other hardware threads, and other exact gains, then
  a Quality/Performance preset of the console's own in DXLauncher, its settings measured
  there (done: a mesh's faces on the workers, DXEngine `0b9aee7b`; tried and not kept, the
  meshes' lights and the light maps' builds on the workers, and the preset, no setting moving
  the island's frame past a run's noise, the engine's thread the limit, the port's README);
  next, exact gains within the visibility walk and the tick (tried and not kept: the opaque
  surfaces' textures taken once for a run of one material, the same picture, Liberty Island 39.4
  ms where 39.2, four runs each way), the engine thread's 9.9 and 9.5 ms
  of the island's 37: the walk's shares by temporary hooks (which stretch it to 13 ms) its
  surfaces' grid tests and fills 4.6, the nodes' boxes 2.4, the planes' sides 1.9, the actors
  filed in its nodes 2.0, of which `VisibleActor::PassedOver`'s checks 0.76 for 1,030 actors a
  frame, 102 of them reaching their box's test -- a check kept a frame for each actor first, as
  the occlusion proxies' candidates keep it; not the drawing overlapped with the next tick,
  shelved (the owner's, 2026-11-28): its
  prototype on `experimental-performance` (DXEngine-xbox360 `678270d4`, `09100e77`,
  `--env=DXE_OVERLAP=1`, Liberty Island 31.9-32.7 ms where 38.3) races the tick, which a net
  game's replication makes a crash, takes the frame's `LastRenderTime` a tick late into the AI
  and the server's relevancy, and puts the device a frame behind the pad, kept as a record,
  never offered; not the visibility walk split by rows,
  which cannot give the same picture (a surface fills a row past its node's box, an actor's box
  sticks out of it), nor a coarser occlusion grid (measured slower); the game played with the pad
  and the sound listened to there,
  the menus' pad and XAM's keyboard working; the original's lazy loading of the texture and
  sound data (its `-lazy`) on the console, should its start (12.6 s) or its memory need it (the
  port's README, the start). Its first release is out (2026-12-04), built by the CI at the pins.
- **The code review's open items**: what of the Xbox 360's review is still to run, found and
  not fixed, suspected or not reviewed is [`docs/HANDOFF.md`](docs/HANDOFF.md)'s last part.
- **PortMaster's package brought to the Xbox 360's tailoring** (the owner's for the Smart Pro,
  2026-12-12, later work; the package is its launcher now): `portmaster`'s launcher given the
  cuts `xbox360` and `android` carry where it lacks them, its README and `docs/LAUNCHER.md` laid
  out as the Xbox 360's.
- **Cheats with the pad** (the owner's, 2026-11-27; the design his, 2026-12-04): a player with
  no keyboard has no console for `god`, `allammo` and the rest: an in-game menu on a pad
  combination, through DXController's windows, its cheats toggled live.
- **The next sweep**, once [`docs/bugs.md`](docs/bugs.md)'s items are through: what its
  "Not yet read" names, read area by area, each finding proven or refuted, into bugs.md.

## Open items

Bugs found and not yet fixed: [`docs/bugs.md`](docs/bugs.md), each fix citing its ID. Players'
reports: each repository's GitHub issues ([which takes what](README.md#reporting-bugs)).
Known defects, each by its bugs.md ID in the doc that owns its code: DXLauncher's
(linux-x86_64, linux-aarch64)
[`docs/LAUNCHER.md`](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/docs/LAUNCHER.md#known-defects),
windows-x86_64's copy of it
[`docs/LAUNCHER.md`](https://github.com/JuggyMcNutty/dxlauncher/blob/windows-x86_64/docs/LAUNCHER.md#known-defects),
the tailored copies of it, PortMaster's
[`docs/LAUNCHER.md`](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/docs/LAUNCHER.md#known-defects),
the Xbox 360's
[`docs/LAUNCHER.md`](https://github.com/JuggyMcNutty/dxlauncher/blob/xbox360/docs/LAUNCHER.md#known-defects)
and Android's
[`docs/LAUNCHER.md`](https://github.com/JuggyMcNutty/dxlauncher/blob/android/docs/LAUNCHER.md#known-defects),
and the recreation's
[README](https://github.com/JuggyMcNutty/dxlauncher/blob/main/README.md#known-defects).
Where the engine differs from the original: each section's "Differs" in
[`NATIVES.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md), the
owner's "by choice" or open by its bugs.md ID.
