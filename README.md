# Port Ex Machina

Deus Ex on modern systems, from the desktop to a handheld and a console:
[DXEngine](https://github.com/JuggyMcNutty/DXEngine), an engine made to play the game as the
original does, and
[DXLauncher](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/README.md), a
launcher made for it, on Linux, Windows, Android, PortMaster's handhelds, the TrimUI Smart Pro
and the Xbox 360.

<p align="center">
  <img src="docs/screenshots/lucky-money.jpg" width="100%"
       alt="Hong Kong's Lucky Money club: neon calligraphy, a glass pillar, the patrons">
</p>

**The game is playable on DXEngine.** It is played through end to end by hand, one playthrough,
and every map loads. [Report a bug](#reporting-bugs).

**You need your own copy of Deus Ex, version 1112fm**, GOG's or Steam's
([which copies play](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/docs/LAUNCHER.md#an-install)).
None of the game's files are included. Made with AI assistance.

## Features

- **Deus Ex as the original plays it.** The game's own scripts run on DXEngine, a hard fork of
  [Surreal Engine](https://github.com/dpjudas/SurrealEngine), each feature checked against the
  original by scripted runs of both engines; on Vulkan, OpenGL or OpenGL ES, or on the CPU alone
  where the GPU has no driver, with a gamepad or a keyboard and mouse.
- **A launcher made for it.** DXLauncher finds the game and keeps each way of playing in a
  profile, with its own settings, saves and screenshots; multiplayer, mods with no code of
  their own ([which play](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md#mods)),
  dsgls's DXController for full controller support, recovery after a crash and a big screen
  for the television, all in the game's own look and sound.
- **Linux, Windows, Android, handhelds and a console.** Desktop Linux on x86_64, Linux on
  aarch64, Windows 10 (1903) or newer, Android 11 or newer (a handheld with a pad, or a phone by
  touch), PortMaster's aarch64 handhelds (one package), the TrimUI Smart Pro and the Xbox 360
  (an RGH or JTAG console), each port's launcher tailored to it ([the ports](#engine-ports)).
- **Behaviour, not code.** The original binaries are read for what they do, written down in our
  own words in [dx-reverse-info](https://github.com/JuggyMcNutty/dx-reverse-info), never copied
  as decompiled code.
- **Open source.** Our code is under the zlib licence ([license](#license)); every release is
  built by GitHub's CI from the exact engine and launcher commits this repository pins
  ([CI](docs/DEVELOPMENT.md#ci)).

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/dxlauncher.png" width="100%"
        alt="DXLauncher's Home: the game's logo and buttons, the profile, its latest save"></td>
    <td width="50%"><img src="docs/screenshots/tonnochi-road.jpg" width="100%"
        alt="Hong Kong's Tonnochi Road at night under neon signs, the HUD on screen"></td>
  </tr>
  <tr>
    <td align="center">DXLauncher's Home, on Linux</td>
    <td align="center">Hong Kong's Tonnochi Road, the HUD on</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/conversation.jpg" width="100%"
        alt="A conversation in Paris: two men face each other, the choices below"></td>
    <td width="50%"><img src="docs/screenshots/area-51.jpg" width="100%"
        alt="Area 51: Bob Page in his chamber, seen from the side, his words beneath"></td>
  </tr>
  <tr>
    <td align="center">A conversation and its choices</td>
    <td align="center">Bob Page in his chamber at Area 51</td>
  </tr>
</table>

The game's shots, the club above among them, are DXEngine's own, on Vulkan with 4×
multisampling. More of the game in
[DXEngine's screenshots](https://github.com/JuggyMcNutty/DXEngine/blob/main/README.md#screenshots),
and of the launcher in
[DXLauncher's](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/README.md#screenshots).

## Engine Ports

| Port | Platform | Status |
|---|---|---|
| [`linux-x86_64`](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/README.md) | desktop Linux | runs; played through end to end |
| [`linux-aarch64`](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-aarch64/README.md) | Linux on aarch64 | builds; untried on a device |
| [`windows-x86_64`](https://github.com/JuggyMcNutty/dxlauncher/blob/windows-x86_64/README.md) | Windows 10 (1903) or newer | runs on Windows and under Wine or Proton |
| [`trimui-smartpro`](https://github.com/JuggyMcNutty/dxlauncher/blob/trimui-smartpro/README.md) | the TrimUI Smart Pro | runs on the device |
| [`portmaster`](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/README.md) | PortMaster's aarch64 handhelds, one package | plays on the TrimUI Smart Pro (spruceOS) and the R36H (dArkOS); starts and draws on the TrimUI Brick |
| [`xbox360`](https://github.com/JuggyMcNutty/dxlauncher/blob/xbox360/README.md) | the Xbox 360, an RGH or JTAG console | runs on the console, on Vulkan at 720p |
| [`android`](https://github.com/JuggyMcNutty/dxlauncher/blob/android/README.md) | Android 11 or newer, arm64 | runs on a handheld with a pad and on a phone by touch, on Vulkan |

linux-x86_64 is **the development platform**, where the project is developed and tested. The
ports are at feature parity for the most part: the same engine and DXLauncher on each, but for
what a port's README says its platform leaves out or adds.
[`NATIVES.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md) lists where
the engine differs from the original, on every port. Each port is a branch of the launcher,
its README saying what the port offers and how to install and build it; the Xbox 360's and
Android's engines are branches of DXEngine's too, `xbox360` and `android`, each holding its
platform's own code ([how ports work](docs/PORTING.md)).

## Download

Each port's app, DXLauncher and DXEngine together, with dsgls's
[DXController](https://github.com/dsgls/DXController) for the pad (our
[fork's](https://github.com/JuggyMcNutty/DXController) build, which adds the multiplayer
screens' navigation), from the latest release:

- Linux on x86_64, glibc 2.28 or newer:
  [`DX-linux-x86_64.tar.gz`](https://github.com/JuggyMcNutty/port-ex-machina/releases/latest/download/DX-linux-x86_64.tar.gz)
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/README.md#download))
- Linux on aarch64, glibc 2.28 or newer:
  [`DX-linux-aarch64.tar.gz`](https://github.com/JuggyMcNutty/port-ex-machina/releases/latest/download/DX-linux-aarch64.tar.gz)
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-aarch64/README.md#download))
- Windows 10 (1903) or newer on x86_64:
  [`DX-windows-x86_64.zip`](https://github.com/JuggyMcNutty/port-ex-machina/releases/latest/download/DX-windows-x86_64.zip)
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/windows-x86_64/README.md#download))
- The TrimUI Smart Pro, running spruceOS:
  [`DX-trimui-smartpro.zip`](https://github.com/JuggyMcNutty/port-ex-machina/releases/latest/download/DX-trimui-smartpro.zip)
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/trimui-smartpro/README.md#download))
- PortMaster's aarch64 handhelds with two sticks, unzipped into the firmware's ports folder:
  [`DX-portmaster.zip`](https://github.com/JuggyMcNutty/port-ex-machina/releases/latest/download/DX-portmaster.zip)
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/README.md#download))
- The Xbox 360, an RGH or JTAG console:
  [`DX-xbox360.zip`](https://github.com/JuggyMcNutty/port-ex-machina/releases/latest/download/DX-xbox360.zip)
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/xbox360/README.md#download))
- Android 11 or newer on arm64, one app:
  [`DX-android.apk`](https://github.com/JuggyMcNutty/port-ex-machina/releases/latest/download/DX-android.apk)
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/android/README.md#download))

Every release is on
[the releases page](https://github.com/JuggyMcNutty/port-ex-machina/releases). The engine alone
is in [DXEngine's releases](https://github.com/JuggyMcNutty/DXEngine/releases), and each port's
launcher alone in [dxlauncher's](https://github.com/JuggyMcNutty/dxlauncher/releases).
GitHub's CI builds them all from the exact engine and launcher commits this repository pins
([CI](docs/DEVELOPMENT.md#ci)).

## Reporting bugs

A bug is reported in the GitHub issues of the repository whose code it is in. The game is what
runs from Play until it ends; the rest is the launcher.

| What goes wrong | Where to report it |
|---|---|
| In the game: a crash, or what it draws, plays or does | [DXEngine's issues](https://github.com/JuggyMcNutty/DXEngine/issues) |
| In DXLauncher: finding the game, profiles, settings, saves, its screens | [dxlauncher's issues](https://github.com/JuggyMcNutty/dxlauncher/issues) |
| In building the project: the workspace's scripts, the CI | [this repository's issues](https://github.com/JuggyMcNutty/port-ex-machina/issues) |
| In the reverse engineering: what the original binaries are said to do | [dx-reverse-info's issues](https://github.com/JuggyMcNutty/dx-reverse-info/issues) |

A report says:

1. **The port and the release.** The line under the game's main menu names the engine's commit.
2. **The GPU and the renderer.**
3. **What you did and what happened.**
4. **The last run's log**, `last-run.log`, attached: the launcher's log page opens it. Where it
   lives on
   [Linux](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/docs/LAUNCHER.md#where-everything-lives),
   [Windows](https://github.com/JuggyMcNutty/dxlauncher/blob/windows-x86_64/docs/LAUNCHER.md#where-everything-lives),
   [the Smart Pro](https://github.com/JuggyMcNutty/dxlauncher/blob/trimui-smartpro/docs/LAUNCHER.md#where-everything-lives),
   [PortMaster's handhelds](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/docs/LAUNCHER.md#where-everything-lives),
   [the Xbox 360](https://github.com/JuggyMcNutty/dxlauncher/blob/xbox360/docs/LAUNCHER.md#where-everything-lives) and
   [Android](https://github.com/JuggyMcNutty/dxlauncher/blob/android/docs/LAUNCHER.md#where-everything-lives).

## The repositories

Port Ex Machina is four repositories, each a folder of its own beside the others
([layout](#layout)):

- **[DXEngine](https://github.com/JuggyMcNutty/DXEngine)**, the engine: our hard fork of
  [Surreal Engine](https://github.com/dpjudas/SurrealEngine), an open-source reimplementation of
  Unreal Engine 1, made to play Deus Ex as the original does and to run on our ports. Its branch
  `main` is pinned in `ENGINE-PIN.txt`, and so is the branch of a port whose engine has code of
  its own, the Xbox 360's `xbox360` and Android's `android`.
- **[dxlauncher](https://github.com/JuggyMcNutty/dxlauncher)**, the launcher, in the folder
  `deusex-launcher/` here: DXLauncher, each port a branch of its own, for its platform or
  device, its commit pinned in `LAUNCHER-PIN.txt`. `linux-x86_64` is the repository's default
  branch; `main` keeps the original `DeusEx.exe` recreated, which DXLauncher began from.
- **[dx-reverse-info](https://github.com/JuggyMcNutty/dx-reverse-info)**, the reverse
  engineering: what the original binaries do -- `DeusEx.exe` and the game's DLLs -- in our own
  words, and the IDA scripts that read them. It is not pinned.
- **port-ex-machina**, this one, the workspace. It holds no launcher, engine or game code: its
  scripts fetch the other three beside it, build each port (the launcher, then the engine),
  stage, run, deploy and profile it ([quick start](#quick-start)), pin the exact engine and
  launcher commits the ports build, and check all four repositories' docs, pins, ports, ABI and
  game builds at once (`scripts/dx.sh check`).

How the project is worked on, where it stands and what is open: [`AGENTS.md`](AGENTS.md) and
[`docs/`](docs/) ([documentation](#documentation)).

## Quick start

Clone this repository into an empty folder; `fetch` puts the others beside it.

```sh
mkdir deusex && cd deusex     # the parent folder: a name without a space (no build tried in one)
git clone https://github.com/JuggyMcNutty/port-ex-machina.git && cd port-ex-machina
scripts/dx.sh fetch           # once: the engine, the launcher's main and port branches, the RE
scripts/dx.sh deps    <port>  # toolchains and sysroot, if the port needs them (linux-x86_64's
                              # before any test)
scripts/dx.sh test [<port>]   # unit tests: linux-x86_64's, or another port branch's host
                              # build, then the port's own (Windows' under Wine)
scripts/engine.sh status      # the pin and the engine's branch

scripts/dx.sh build   <port>  # launcher, then engine
scripts/dx.sh stage   <port>  # build/<port>/app: exactly what ships
scripts/dx.sh run     <port>  # native ports, and Windows' under Wine
scripts/dx.sh deploy  <port>  # device ports: builds and stages first
scripts/dx.sh profile <port>  # device ports: a frame-time profile (deploy with the engine's
                              # profiling hooks on first)

scripts/dx.sh check           # drift guards: every repository's docs, the pins, ports, ABI,
                              # game builds
```

The launcher finds the game, or is shown it on its first run. `run` names it the `gamefiles/`
beside the repositories, copying nothing in (`--fresh`: a scratch home for the launcher's
files): on linux-x86_64, on linux-aarch64 built natively, and on windows-x86_64 under Wine, by
Wine's name for them (`Z:\...`). On the Smart Pro it finds the game in spruceOS's
`/mnt/SDCARD/Roms/PORTS/DeusEx`. On the Xbox 360 the game is in the app's `Game` folder on the
console, where `deploy xbox360 --game` sends it once; `run xbox360` starts the engine's title
there and prints its log here. On Android the finder looks first in the device's storage's
Games/DeusEx, where `deploy android --game` sends it once over adb; `run android --launcher`
starts the app and prints its log here.

The original launcher recreated, the launcher's `main`:

```sh
scripts/recreation.sh build                  # the recreation, and the engine
scripts/recreation.sh test                   # the recreation alone, and its tests
scripts/recreation.sh install [<GameDir>]    # into the game's System/, beside DeusEx.exe
scripts/recreation.sh check [<GameDir>]      # run end to end on a copy, on a private display
scripts/recreation.sh run [<args>]           # System/DeusEx, as a player starts it
scripts/recreation.sh uninstall [<GameDir>]  # the four files out again
```

## Documentation

| Doc | Read it for |
|---|---|
| [`AGENTS.md`](AGENTS.md) | the rules, where things stand, the decisions, the to-do list, what is open |
| [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) | how to work here: the repositories, dependencies, commits, docs, drift guards, CI, platform gotchas |
| [`docs/PORTING.md`](docs/PORTING.md) | how ports work -- a branch of the launcher each -- and how to add one |
| [`RELEASE-NOTES.md`](RELEASE-NOTES.md) | the next release's notes for players: what they will notice, in the owner's words |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | what stands between the project and its 1.0 release, in the order it is taken up |
| [`docs/HANDOFF.md`](docs/HANDOFF.md) | where the work stands for the next session: what is committed and waits to be pushed, what is in progress, the Xbox 360 code review's open items |
| [`docs/bugs.md`](docs/bugs.md) | the bugs found and not yet fixed, in the engine, the launchers and the workspace, each with its proof; the differences made on purpose that the owner is to rule on; what no sweep has read |
| the launcher's README on each branch: [linux-x86_64's](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/README.md), the repository's default, each port's from [the ports](#engine-ports), and [`main`'s](https://github.com/JuggyMcNutty/dxlauncher/blob/main/README.md) | DXLauncher on that platform: what it does, its download, its build; on `main`, the original recreated |
| `docs/LAUNCHER.md` on each port branch: [linux-x86_64's](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/docs/LAUNCHER.md), linux-aarch64's the same; [windows-x86_64's](https://github.com/JuggyMcNutty/dxlauncher/blob/windows-x86_64/docs/LAUNCHER.md), on Windows' own calls; [trimui-smartpro's](https://github.com/JuggyMcNutty/dxlauncher/blob/trimui-smartpro/docs/LAUNCHER.md), with the device's changes; [xbox360's](https://github.com/JuggyMcNutty/dxlauncher/blob/xbox360/docs/LAUNCHER.md), with the console's; [android's](https://github.com/JuggyMcNutty/dxlauncher/blob/android/docs/LAUNCHER.md), with the app's | that branch's launcher: the files it writes and the settings the engine really reads, the screens, the game and the launcher, what it changes from the original |
| a port's `ports/<id>/README.md`, on its branch | one device: status, what differs from the branch it started from, measurements, what is verified |
| DXEngine's [`docs/`](https://github.com/JuggyMcNutty/DXEngine/tree/main/docs) | the engine: how it is kept, run, profiled and what it changes from Surreal Engine ([`ENGINE.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/ENGINE.md)); where it differs from the original ([`NATIVES.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md)); working on it, the harness ([`DEVELOPMENT.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md)) |
| [dx-reverse-info](https://github.com/JuggyMcNutty/dx-reverse-info) | the original binaries: `DeusEx.exe`, which `main` recreates, and the game's DLLs -- what they do |

## Layout

Every repository is a folder of its own in one parent folder, none inside another, beside what
none of them owns. The parent is not versioned itself.

```
deusex/                  the parent folder (a name without a space: no build is tried in one)
  port-ex-machina/       this repository:
    AGENTS.md              rules, status, decisions, to do, open items (CLAUDE.md imports it)
    ENGINE-PIN.txt         the engine's version: DXEngine's repository, branch and commit, and a
                           port's engine branch and its commit
    LAUNCHER-PIN.txt       the launcher's: its repository, dxlauncher, and each port's commit
    docs/                  DEVELOPMENT, PORTING, HANDOFF, ROADMAP, bugs, the README's screenshots
    scripts/               dx.sh (the entry point), engine.sh, launcher.sh, recreation.sh,
                           wine.sh, check-docs.sh, ci.sh and ci-apt-install.sh (the CI's),
                           lib/common.sh (shared with the ports' and the engine's own
                           scripts)
    .github/workflows/     the CI: ports.yml, the jobs every repository's build.yml calls,
                           and this repository's build.yml
    tools/probes/          device probes (docs/PORTING.md)
  DXEngine/              the engine, a clone, on main (scripts/engine.sh)
  DXEngine-xbox360/      the engine's xbox360 branch, the Xbox 360's: a worktree of the clone
  DXEngine-android/      the engine's android branch, Android's: a worktree of the clone
  deusex-launcher/       the launcher, dxlauncher's checkouts: main/, the clone, and a
                         worktree per port (scripts/launcher.sh)
  dx-reverse-info/       the RE, a clone (scripts/dx.sh fetch)
  gamefiles/             your Deus Ex install: for running on this machine, test_gamefiles
                         and the IDA databases
  goggamefiles/          GOG's install, for the RE: DeusEx.exe, which Steam's packs, and
                         its IDA database
  reference/             the 1112f SDK, the IDA databases' backups, the wizard's
                         captures once dx-reverse-info's tools/wine/wizard-capture.sh
                         takes them, and mods/, each mod in a folder of its own,
                         DXD3D9 2.0 among them (docs/DEVELOPMENT.md)
  deps/                  fetched toolchains and sysroots
  build/                 build/<port>/{engine,app,profile}, build/main/ (the recreation's
                         launcher and its live check), build/host-tools (the engine's
                         zipdir for its toolchain builds), and the engine tools' own (dxcap)
```

A path in these docs that is not a repository's own is the parent folder's:
`DXEngine/tools`, `gamefiles/System`.

## License

[zlib](LICENSE), for everything in this repository, the launcher and the RE. DXEngine is zlib
too, a hard fork of Surreal Engine: both their licences are in its
[`LICENSE.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/LICENSE.md). What each app
carries of others', its fonts, libraries and DXController (the GNU GPL, version 3 or later), is
under their own terms, listed in its branch's `THIRD-PARTY.md`.

Deus Ex belongs to its owners; this project is not affiliated with or endorsed by them.
