# The Xbox 360's release round: what it waits on

What stands between the working trees and the Xbox 360's first release: the work not yet
committed, the checks not yet run, and what a code review of the port found that is not yet
fixed or proven. A plan: each item is deleted as it is done, and the file with the last
([docs](DEVELOPMENT.md#docs)). The rules it works under are [`../AGENTS.md`](../AGENTS.md)'s.

The review's reports, one a piece of code, are on the development machine alone, in
`build/review/reports/`: `E1` and `E2a`, `E2b` (the engine's `xbox360` branch), `E3` to `E5`
(the engine's `main` past its pin), `L1` to `L3` (the launcher's `xbox360` branch and its
port's folder), `W` (this repository's scripts and CI), `CIFIX-worker` (what the CI's fixes
changed and ran) and `RENDER-qwen` (a render change since tried and not kept). An item below names its report.

## Released

The port's first release is out: this repository's `2026.12.04-012d54d4`, with every port's
builds and the port's announcement over its notes; DXEngine's `2026.12.04-20c76b61` and, for
the console's engine branch, `xbox360-2026.12.04-2127f96a`; the launcher's
`xbox360-2026.12.04-03505dfc`. The pins are DXEngine's `main` at `20c76b61`, its `xbox360` at
`2127f96a` and the launcher's `xbox360` at `03505df`, and `scripts/dx.sh check` passes.

## What is left

1. **`scripts/ci.sh`'s change not yet pushed**: a port's engine branch's release in DXEngine
   made without "Latest", which the first one took from `main`'s (set back by hand). A push of
   it builds every port and makes a release of this repository's, the builds the same: it goes
   with the next pins.
2. **Upstream**: the port's vulkan4xenon patch offered as
   [vulkan4xenon#2](https://github.com/xenosworks/vulkan4xenon/pull/2), dropped once
   [vulkan4xenon#1](https://github.com/xenosworks/vulkan4xenon/issues/1) is taken; xbdm's
   screenshot of a title started from the dashboard
   ([xsdk#6](https://github.com/xenosworks/xsdk/issues/6),
   [LUI.25](bugs.md#lui-the-launchers-screens-and-ui-kit)).
3. The checks not yet run and the findings below.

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
  the Mods page while a profile is made, `consolecap.sh` since its fixes, and the game played
  by hand.
- **`main`'s fixes against the original**, those the runs above do not reach: STAT CACHE's
  figures read, the lip sync's lead timed on the console, the SDL3 mix loop, which the console
  alone builds.
- **Sanitizer runs of a net game**: a listen server's map change, a client's join, a demo's
  playback and an HX travel, the map's collection now within its load (`E5`).

## What GitHub has run

The run of the pins at `012d54d`: all five ports built, tested and packed, the Xbox 360's with
xsdk's toolchain restored from the cache the run before it saved (that run built it on the
runner, its `deps` 25 minutes); the releases made. Not run: a pull request's run in DXEngine
or the launcher into an `xbox360` branch.

## Fixed in the working trees, not yet committed

Committed in each repository, not pushed: DXEngine `main` `2f23774d`, its `xbox360` `c110cd0e`
(`main` merged), the launcher's `linux-x86_64` `3f49d67`, `linux-aarch64` `4452b3c`,
`windows-x86_64` `6db802e`, `trimui-smartpro` `8dd1812` and `xbox360` `f4b8699`. Run: `dx.sh
test`, `test xbox360` and `test windows-x86_64` under Wine, the five ports built warning-free,
the merged branch for the desktop too, `check-docs.sh`; each new launcher test failing on the code
before it; on the console, by UI scripts, a hand-back with `DXLauncher.args` naming another
profile (the end the profile played's, logged; a power cut's temporary swept), and a mod's profile
whose folder left `Mods` (its row on Mods, switched off, `default` again); five scripted runs of the engine against `20c76b61` (`MirrorConsole`,
`MeshConsole`, `ProxyWallConsole`, `LipConsole`, `SaveConsole`), their shots and lines as far
apart as two runs of the one build; GMDX's audit through `dxl-cli --mods`.

| Where | What |
|---|---|
| DXEngine `main` | the proxy candidates made again after a script (`E3` 2.2), `ProxyScene` left by a guard (2.3), the walk ahead stopped before a warp zone's `Generate` (2.4), a dying mesh's kept boxes let go of (2.5, `E5` 2.2); a parametric texture saved without its pixels (`E5` 2.3); a tagged MP3 cut short its frames' length (`E4` 2.1); a tile snapped by the scene's samples (`E2b` 1.1); the shared code the branch changed (`E1` C8, `E2b` 1.3): the page's texel, the temporary's prefix, the depth and bloom formats, the scene's post-process pass, the shaders' macros |
| DXEngine `xbox360` | the rest of `E1` C8 and `E2b` 1.3 behind `__XSDK__`; the device thread's leftovers dropped at its end (`E2a` S1); the trace started in the device's `try` (`E2b` 1.5); `XENOS` refused with the discard clip or bindless textures (1.6); the comments (`E2a` 2, `E2b` 1.4, MEMSTAT, the depth's); the development switches said kept, by choice |
| deusex-launcher, every port branch | `test_lan`'s second beacon counted from its browse (X.20); the natives audit given the mod's profile's paths (LCORE.45) |
| deusex-launcher `xbox360` | the atomic write's temporaries swept, its serial atomic (`L1` C10); a hand-back's end the profile played's (C11); the pad picture let go of at a new family (`L2` S1); a mod gone from `Mods` switched off there (S3); `Game` and `Mods` made at the first start; `shot.request` said kept, by choice |

## Found and not yet fixed

Each is the review's finding, read in the code, with no fix in the working trees.

### The launcher's `xbox360` branch

- **A mod's native code is not checked on the console** (`L1` C1): known and said in the
  branch's `docs/LAUNCHER.md`, the engine's features still naming `audit-natives`.
- **`DXLauncher.args`' words taken again at every hand-back** (`L1` C11): a development
  file's.
- **No host test of the console's pages** -- Welcome, Home and Mods as the console cuts them,
  the still pad -- nor of `src/platform/xbox360/`'s files but the game's start (`L2` 9).
- **`xbdm.py`'s sync trusts its manifest** for a file present at its size (`L3` C6).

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
