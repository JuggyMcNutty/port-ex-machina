# The Xbox 360's release round: what it waits on

What stands between the working trees and the Xbox 360's first release: the work not yet
committed, the checks not yet run, and what a code review of the port found that is not yet
fixed or proven. A plan: each item is deleted as it is done, and the file with the last
([docs](DEVELOPMENT.md#docs)). The rules it works under are [`../AGENTS.md`](../AGENTS.md)'s.

The review's reports, one a piece of code, are on the development machine alone, in
`build/review/reports/`: `E1` and `E2a`, `E2b` (the engine's `xbox360` branch), `E3` to `E5`
(the engine's `main` past its pin), `L1` to `L3` (the launcher's `xbox360` branch and its
port's folder), `W` (this repository's scripts and CI), `CIFIX-worker` (what the CI's fixes
changed and ran) and `RENDER-qwen` (the stashed render work). An item below names its report.

## Committed, not pushed

The review's fixes are committed in each repository and none is pushed or pinned:

| Repository | Commits | Hold |
|---|---|---|
| DXEngine, `main` | `b679354b`, `ac12fe6f` | the fixes that reach every port; the CI's workflow for a port's engine branch; the README's Xbox 360 |
| DXEngine, `xbox360` | `dac14df3`, and `c6533223`, `main` merged | the console's fixes: the hand-back, the log's queue, the device thread's error |
| deusex-launcher, `xbox360` | `3f0f982`, `c98c7c6`, `524ad35`, `03505df` | the port's scripts and tools; the launcher's fixes and `test_xbox360`; the console's run verified; the port's vulkan4xenon patch |
| port-ex-machina | this file's commit and the one before it | the scripts and CI for a port whose engine is a branch; the docs |

Beside them, in DXEngine's clone, one piece of work is stashed, not part of the round
([`../AGENTS.md`](../AGENTS.md#to-do)).

## The round, in order

1. **Push**, with the owner's go-ahead: DXEngine's `main` and `xbox360`, the launcher's
   `xbox360`, dx-reverse-info, and this repository's scripts, which must be on GitHub before
   or with the pins: the run that builds a port's engine branch is theirs.
2. **Pin** (`scripts/engine.sh pin`, `scripts/engine.sh pin xbox360`,
   `scripts/launcher.sh pin xbox360`) and push the pins: `scripts/dx.sh check` passes from
   then, its engine pin and its links to the `xbox360` branches.
3. **Watch the first CI run** ([what GitHub has not run](#what-github-has-not-run)).
4. **On GitHub**: the repositories' descriptions and topics name no Xbox 360 yet.
5. **Upstream**: the port's vulkan4xenon patch dropped once
   [vulkan4xenon#1](https://github.com/xenosworks/vulkan4xenon/issues/1) is taken; xbdm's
   screenshot of a title started from the dashboard
   ([xsdk#6](https://github.com/xenosworks/xsdk/issues/6),
   [LUI.25](bugs.md#lui-the-launchers-screens-and-ui-kit)).

## The checks run

On the development machine and the console, at the commits above:

| Check | Result |
|---|---|
| `scripts/dx.sh test xbox360`, the launcher branch's host build | 56 of 56, `test_xbox360` among them |
| `scripts/dx.sh test`, linux-x86_64 | 65 of 65, `test_desktop_mime_cache` skipped |
| `scripts/dx.sh test windows-x86_64`, under Wine | passes |
| linux-aarch64, trimui-smartpro, windows-x86_64 and xbox360 built at the engine's head | each builds, no warning in our own code |
| `scripts/ci.sh package xbox360` | three zips, `DeusEx` their app folder |
| `scripts/ci.sh plan` and a dry `publish`, on a copy of the pins with the Xbox 360's lines | the port planned with its engine branch's commit; a release of its own in DXEngine |
| `scripts/check-docs.sh`, on that copy of the pins | nothing missing |
| AddressSanitizer and ThreadSanitizer builds of `main` at `23b2b808`, nine harness runs | one race, the mesh check's flag, since fixed; OpenAL Soft's own |
| On the console, by UI scripts: Home, Play, a 40 s game, the launcher again, quit | the hand-back "0, cleanly", `launcher.log` with the game's start and end, the note gone |
| On the console: Settings' Anti-aliasing pressed Right twice | `Settings.json`'s `Antialias` `Off` before and after |
| On the console: a UI script's `shot` of Home, before a game and after it, with the port's vulkan4xenon patch | the page each, as the TV has it |
| Scripted runs of both engines at DXEngine `ac12fe6f`, each beside the engine before the fixes (`23b2b808`): `MeshConsole`, `LipConsole`, `MouseLookConsole` by its timeline, `JoinConsole` of the original's server | the shots' ratio to the original the same before and after, the two builds' shots as far apart as one build's two runs; 30, 6 and 30 mouth shapes; 23.0 a count with the focus and with another window holding it; the join played to its end |
| actionlint 1.7.12 on the four workflow files | nothing |

## The checks not yet run

- **On the console**: the hand-back's fallbacks (lines past the launch data, an end for want
  of memory, an exception off the engine's thread), the launcher's stop said on its window,
  the Mods page while a profile is made, `port.sh`'s profile and `consolecap.sh` since their
  fixes, and the game played by hand.
- **`main`'s fixes against the original**, those the runs above do not reach: STAT CACHE's
  figures read, the lip sync's lead timed on the console, the SDL3 mix loop, which the console
  alone builds.
- **A clean build of the Xbox 360's**: every build here was on a tree and a `deps/` already
  made.
- **Sanitizer runs of a net game**: a listen server's map change, a client's join, a demo's
  playback and an HX travel, the map's collection now within its load (`E5`).

## What GitHub has not run

The CI's changes are proven by the scripts alone, on this machine. Not run:

- the workflow files themselves, as GitHub reads them;
- xsdk's toolchain built on a runner: its packages, its time within the limits (90 minutes for
  `deps`, 150 for the job), the runner's disk, its sources fetched with no retry;
- the toolchain's cache, saved and restored;
- `code_between` over the two `xbox360` branches, which were not on GitHub;
- the releases made for real: this repository's with every build, DXEngine's of the engine's
  branch, the launcher's first of the port.

## Found and not yet fixed

Each is the review's finding, read in the code, with no fix in the working trees.

### The engine's `xbox360` branch

- **Shared code changed on the branch** (`E1` C8, `E2b` 1.3): the light maps' page code, the
  temporary's name, the scene's render pass, pipeline and descriptor set, the shaders' macros.
  The desktop's results are the same; by the branch's rule the neutral part goes on `main` and
  the rest behind `__XSDK__`. Each will meet `main` at a merge until then.
- **A tile snapped to whole pixels where nothing is multisampled** (`E2b` 1.1): the Vulkan
  device's tile draw asks the setting, not the samples the scene has, so `MSAA4x`, the engine's
  own default with no `Settings.json`, changes a tile's texture coordinates by up to half a
  pixel at one sample. `main`'s too, for a GPU held to one sample. DXLauncher's console writes
  Off; an engine run by hand does not.
- **A light map's rows read as the engine writes its neighbours'** (`E2a` 2): the console sends
  a changed rectangle as whole rows, read on the device's thread. Each write is followed by its
  own upload, in order, so the picture ends right; a neighbour's texels can show a frame early.
- **The device thread's leftover draws made at its end** (`E2a` S1): a frame abandoned between
  its Lock and Unlock is replayed as the device goes, against textures that may be gone.
- **The scene drawn below the screen's size** where the scene's images are refused for memory
  (`E2b` 1.4), although the console's render scale is said to be 1 alone.
- **Latent**: the shader's mirror clip in its discard form, and its texture binds, keyed apart
  from the C++ (`E2b` 1.6); the trace's start before the device's own `try` (`E2b` 1.5).
- **The development switches in the released title**: `--env=`, `DXE_DEBUG_PRIORITY`,
  `DXE_DEVICE_THREAD`, `DXE_VK_TRACE` and the network heartbeat. The owner's, to keep or cut.
- **Comments that say other than the code**: MEMSTAT's "no page file" (`Engine.cpp`), the
  sample count's depth format (`SceneTextures.cpp`).

### The engine's `main`

- **A scene's occlusion-proxy candidates kept through a script** that runs between two of its
  views (`E3` 2.2), and `ProxyScene` left set where a scene's draw throws (`E3` 2.3).
- **A warp zone's script run while the walk ahead's workers read** the brushes' nodes (`E3`
  2.4); the stock maps are believed to have none.
- **An actor's kept mesh box and proxy box keyed by the mesh's address** (`E3` 2.5, `E5` 2.2).
- **A scene viewport narrower than the root** placed from the screen's left on a wide screen,
  where it was centred with the root (`E5` 2.1): a viewport window's run at 16:9 against the
  original would settle it.
- **A fractal or scripted texture saved with its one live mip** (`E5` 2.3).
- **An MP3's length the decoder's count of frames** (`E4` 2.1), for a mod's cut file.

### The launcher's `xbox360` branch

- **A mod's native code is not checked on the console** (`L1` C1): known and said in the
  branch's `docs/LAUNCHER.md`, the engine's features still naming `audit-natives`.
- **A game's end recorded for the profile `DXLauncher.args` names**, not the one played (`L1`
  C11), and the file's words taken again at every hand-back.
- **An atomic write's temporaries left by a power cut**, never swept, and their serial number
  no atomic (`L1` C10; `src/platform/xbox360/fs.c`).
- **The pad's kept picture keyed by its mesh's address and count** (`L2` S1); a profile whose
  mod has left the `Mods` folder cannot be switched off from Mods (`L2` S3).
- **No host test of the console's pages** -- Welcome, Home and Mods as the console cuts them,
  the still pad -- nor of `src/platform/xbox360/`'s files but the game's start (`L2` 9).
- **`xbdm.py`'s sync trusts its manifest** for a file present at its size (`L3` C6); the
  port's SDL driver's screenshot aid, `shot.request`, is in the released title (`L3` C9).
- **Whether a first start makes the `Game` and `Mods` folders** of an app unpacked from the
  release, which `deploy` makes here, is not read: the branch's README has the player make
  them.

## Suspected, for a run on the console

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

## Not reviewed

- The generated shaders of the launcher's renderer, `ports/xbox360/sdl3/vulkan/`'s header,
  against their GLSL sources.
- vulkan4xenon's shader translator, and the engine's texture uploaders on a big-endian machine
  beyond what the readback's review settled.
- The launcher's `src/core/` readers of the game's files for byte order, beyond a search for
  the pattern.
- DXEngine's `xbox360` branch for readers of what `main` has since changed: a texture's mips,
  a missing property's test.
- The port's README's history of its frame rates, cut from it to the current rows: git has it.
