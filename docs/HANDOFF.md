# The next push: a code review's fixes

What waits to be pushed and pinned, what was run to prove it, and what of the review of the
Xbox 360's port is still open. A plan: each item is deleted as it is done, and the file with the
last ([docs](DEVELOPMENT.md#docs)). The rules it works under are [`../AGENTS.md`](../AGENTS.md)'s.

The review's reports, one a piece of code, are on the development machine alone, in
`build/review/reports/`: `E1` and `E2a`, `E2b` (the engine's `xbox360` branch), `E3` to `E5`
(the engine's `main`), `L1` to `L3` (the launcher's `xbox360` branch and its port's folder),
`W` (this repository's scripts and CI). An item below names its report.

## Released

The Xbox 360's first release, this repository's `2026.12.04-012d54d4`; its pins are DXEngine's
`main` at `20c76b61`, its `xbox360` at `2127f96a`, the launcher's `xbox360` at `03505df`.

## Committed, not pushed

Each waits on the owner's go-ahead ([the rule](../AGENTS.md#rules)).

| Repository, branch | Head | What |
|---|---|---|
| DXEngine `main` | `f4680a50` | the proxies' candidates made again after a script (`E3` 2.2), `ProxyScene` left by a guard (2.3), the walk ahead stopped before a warp zone's `Generate` (2.4), a dying mesh's kept boxes let go of (2.5, `E5` 2.2); a parametric texture saved without its pixels (`E5` 2.3); a tagged MP3 cut short its frames' length (`E4` 2.1); a tile snapped by the scene's samples (`E2b` 1.1); the shared code the branch had changed made neutral here (`E1` C8, `E2b` 1.3); `docs/ENGINE.md` |
| DXEngine `xbox360` | `e79a69d9`, `main` merged | the rest of `E1` C8 and `E2b` 1.3 behind `__XSDK__`; the device thread's leftovers dropped at its end (`E2a` S1); the trace started in the device's `try` (`E2b` 1.5); `XENOS` refused with the discard clip or bindless textures (1.6); the comments (`E2a` 2, `E2b` 1.4, MEMSTAT, the depth's); the development switches said kept, by choice |
| deusex-launcher `linux-x86_64`, `linux-aarch64`, `windows-x86_64`, `trimui-smartpro` | `3f49d67`, `4452b3c`, `6db802e`, `8dd1812` | the natives audit given the mod's profile's paths (bugs.md LCORE.45); `test_lan`'s second beacon (X.20) |
| deusex-launcher `xbox360` | `265f3b9` | the same two; the atomic write's temporaries swept, its serial atomic (`L1` C10); a hand-back's end the profile played's (C11); the pad picture let go of at a new family (`L2` S1); a mod gone from `Mods` switched off there (S3); `Game` and `Mods` made at the first start; `shot.request` said kept, by choice; the docs |
| this repository `main` | its head | the releases for players (`scripts/ci.sh publish`: `DX-<port>` alone, [`RELEASE-NOTES.md`](../RELEASE-NOTES.md) over a table of the downloads); a port's engine branch's release made without "Latest"; the docs |

**The push**: DXEngine's two branches and the five launcher branches, then their pins here
(`scripts/engine.sh pin`, `pin xbox360`; `scripts/launcher.sh pin <port>` for each),
`scripts/dx.sh check`, and this repository with the pins. That push builds every port on
GitHub's CI and makes the releases; read `RELEASE-NOTES.md` first, its words the release's.

## What was run

At the heads above:

| Check | Result |
|---|---|
| `scripts/dx.sh test`; `test xbox360`; `test windows-x86_64` under Wine | 65 of 65 (`test_desktop_mime_cache` skipped); 56 of 56; 62 of 62 |
| The five ports built from clean of cache; the merged `xbox360` branch for linux-x86_64 too | no warning in our own code (`scripts/ci.sh warnings`) |
| `scripts/check-docs.sh` | nothing missing |
| Each new launcher test against the code before it | each fails there, passes after |
| Five scripted runs of the engine against `20c76b61`: `MirrorConsole`, `MeshConsole`, `ProxyWallConsole`, `LipConsole`, `SaveConsole` | shots and lines as far apart as two runs of one build; the 120 proxy decisions alike |
| `CameraConsole` at 1280x720 against the original through `D3DDrv` | every viewport window's place and clip rectangle alike; the `E5` 2.1 lead refuted (bugs.md) |
| Test MP3s made by `lame`, cut at 60%, through minimp3 | a tagged one's count the frames that decode, 38,639 where the tag said 66,150 |
| GMDX through `dxl-cli --mods` | "57, all the engine's", where the audit stopped at `HDTPanim` |
| On the console, by UI scripts: a hand-back with `DXLauncher.args` naming another profile, a stale `.dxl-` temporary beside its `LastRun.ini` | the end the profile played's, logged; the temporary gone |
| On the console: a mod's profile whose folder then left `Mods` | its row on Mods, switched off, `default` in use again |
| A dry `scripts/ci.sh publish`, with `RELEASE-NOTES.md` committed and without | the five `DX-` files alone; the notes, the downloads' table, the pins' comparisons |

## Still to run

- **On the console**: the hand-back's fallbacks (lines past the launch data, an end for want
  of memory, an exception off the engine's thread), the launcher's stop said on its window,
  the Mods page while a profile is made, `consolecap.sh` since its fixes, and the game played
  by hand.
- **`main` against the original**, where the runs above do not reach: STAT CACHE's figures, the
  lip sync's lead timed on the console, the SDL3 mix loop, which the console alone builds.
- **Sanitizer runs of a net game**: a listen server's map change, a client's join, a demo's
  playback and an HX travel, the map's collection now within its load (`E5`).
- **On GitHub**: a pull request's run in DXEngine or the launcher into an `xbox360` branch.

## Upstream

The port's vulkan4xenon patch offered as
[vulkan4xenon#2](https://github.com/xenosworks/vulkan4xenon/pull/2), dropped once
[vulkan4xenon#1](https://github.com/xenosworks/vulkan4xenon/issues/1) is taken; xbdm's
screenshot of a title started from the dashboard
([xsdk#6](https://github.com/xenosworks/xsdk/issues/6),
[LUI.25](bugs.md#lui-the-launchers-screens-and-ui-kit)).

## Found and not yet fixed

The launcher's `xbox360` branch:

- **A mod's native code is not checked on the console** (`L1` C1): known and said in the
  branch's `docs/LAUNCHER.md`, the engine's features still naming `audit-natives`.
- **`DXLauncher.args`' words taken again at every hand-back** (`L1` C11): a development file's.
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
