# Working on the project

How to work here, whatever the task. The rules, where things stand and what is open:
[`../AGENTS.md`](../AGENTS.md). Working on the engine itself -- scripted runs of both engines,
temporary debug hooks, its gotchas -- is DXEngine's
[`docs/DEVELOPMENT.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md).

## The development platform: linux-x86_64

Development happens on
[linux-x86_64](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/ports/linux-x86_64/README.md).
A change is clean when it builds and tests there *and* builds warning-free for each cross port
that ships. Each of those compiles code linux-x86_64 does not:

| Port | Compiler | Code linux-x86_64 does not build |
|---|---|---|
| portmaster, linux-aarch64 | the same GCC 13.2 | the engine's SDL2 backend, the software device's NEON lanes, each port's own files |
| windows-x86_64 | Clang | `src/platform/win32/`, the engine's Win32 window and D3D11; its tests pass under Wine |
| xbox360 | xsdk's GCC 15.3, for a big-endian PowerPC | `src/platform/xbox360/`, the engine's `xbox360` branch; its console code is tested on the host by `test_xbox360` |
| android | the NDK's Clang, for arm64 at API 30 | `src/platform/android/`, the engine's `android` branch |

The engine builds with `-Wall` on DXCommon, DXEngine, DXWidgets and DXGPU, the third-party code
in them too where it builds clean: glslang and VMA at the compilers' defaults, picoPNG without
its one `maybe-uninitialized`. OpenMPT and OpenAL Soft are projects of their own.

`scripts/dx.sh test` runs a branch's host tests and fails on any that skipped:

- A test exits 77 where the machine lacks what it needs (a display, `gamefiles/`, Mesa's GPU
  OpenGL ES), which ctest passes. This machine has them all.
- `DX_TEST_SKIPS` names the tests a run may skip (`scripts/ci.sh skips`, as CI names its own).
- Its log is `build/<port>/test.log`.

**No test and no scripted run opens a window on the desktop** (the owner's, 2026-12-12 and
2026-12-27). Where each draws:

| What runs | Where it draws |
|---|---|
| `scripts/dx.sh test <port>`: a launcher branch's host tests | nowhere: the UI scripts on SDL's offscreen window, the rest with no window ([how it is tested](https://github.com/JuggyMcNutty/dxlauncher/blob/linux-x86_64/docs/LAUNCHER.md#how-it-is-tested)). `DXL_UI_ON_DESK=1` puts a UI script's run on the desktop, to watch it |
| `scripts/dx.sh test windows-x86_64`: the same tests cross-built, under Wine | on an Xvfb of their own, which the port's `port_test` starts and ends, here and on CI's runner alike ([how it is tested](https://github.com/JuggyMcNutty/dxlauncher/blob/windows-x86_64/docs/LAUNCHER.md#how-it-is-tested)) |
| `scripts/recreation.sh check`: the recreation's live check | on an Xvfb of its own |
| the engines' scripted runs, DXEngine's `tools/dxcap.sh` | on an Xvfb of their own, by its `tools/dxcap/vfb.sh`. The desktop's display is for the GPU's own picture and frame rate or a Wayland backend, each such run the owner's to allow ([the display](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#the-display)) |

## The repositories

Each is a folder of its own in one parent folder ([the layout](../README.md#layout)). This one
is the workspace: its scripts find the others as its siblings (`DX_ROOT` in
`scripts/lib/common.sh` is the parent), and `dx.sh fetch` clones them there.

| Repository | Pinned by | Its script |
|---|---|---|
| the engine's `main` | one commit in `ENGINE-PIN.txt` | `scripts/engine.sh` fetches, checks, builds and pins it |
| a port's engine branch | a line of its own in `ENGINE-PIN.txt`; its worktree is `DXEngine-<branch>/`, beside the clone ([an engine branch](PORTING.md#an-engine-branch)) | `scripts/engine.sh` |
| each port of the launcher | its commit in `LAUNCHER-PIN.txt` | `scripts/launcher.sh` |
| the RE | not pinned | `scripts/dx.sh fetch` |

**The launcher's checkouts.** `deusex-launcher/main` is the clone of the launcher's repository,
dxlauncher on GitHub. Each port is a worktree of it, on the branch of its name, with `deps/`,
`gamefiles/` and `reference/` linked in. The worktrees link to the clone by relative paths (git
2.48 or later), so the parent folder can move; a worktree with absolute links breaks when it
does (`git -C deusex-launcher/main worktree repair --relative-paths` mends it).

**Where a build goes.** A port's launcher builds inside its worktree
(`deusex-launcher/<port>/build/`); the engine and the staged app go to `build/<port>/`.

**A change** to the launcher or the engine is committed in its repository, pushed, then pinned
here (`launcher.sh pin <port>`, `engine.sh pin`), and the pin committed with whatever depends on
it. Each push and each pin happens only at the owner's go-ahead for it, never by an agent's own
decision ([the rule](../AGENTS.md#rules)).

**Beside the repositories**, in no repository ([the layout](../README.md#layout)):

| Folder | Holds |
|---|---|
| `gamefiles/` | the game, and the IDA databases beside its binaries (`System/*.i64`), never committed; a fresh one is given its types, strings and names by dx-reverse-info's scripts ([working on the binaries](https://github.com/JuggyMcNutty/dx-reverse-info/blob/main/README.md#working-on-the-binaries)) |
| `goggamefiles/` | GOG's install: its `DeusEx.exe`, which Steam's packs |
| `reference/` | GOG's offline installer of the game (`setup_deus_ex_goty_*.exe`, the owner's), which the launcher's `test_installer_gog` unpacks |
| `reference/mods/` | the mods ([the rule on them](../AGENTS.md#decided)), each extracted to a folder of its own beside its installer; its `README.md` says what each is, how it installs and what native code it carries |
| `reference/mods/DXD3D9_2.0` | a third-party Direct3D 9 renderer for the original, a closed DLL built on Chris Dohnal's UTD3D9 1.3, whose source carries Epic's copyright and no licence: its ideas may be taken, never its code |
| `deps/`, `build/` | what the scripts remake; for engine work `DXEngine/tools/host-tools.sh` unpacks `perf` and the Vulkan validation layer into `deps/` |

**The recreation.** The launcher's `main` is the original `DeusEx.exe` recreated, not a port:

- `scripts/recreation.sh` builds, installs, checks and runs it (its header has the commands),
  into the game's `System/`, with the engine linux-x86_64 builds. While it is there the original
  does not start under Wine or Proton
  ([installing](https://github.com/JuggyMcNutty/dxlauncher/blob/main/README.md#installing)).
- `main` is not pinned: it is the clone, and no port branch takes it by merging
  ([the branches](PORTING.md#the-branches)).
- The repository's default branch is `linux-x86_64`; `launcher.sh fetch` clones `main` by its
  name.

## Dependencies

Development runs in an Arch Linux container (a distrobox, with a home of its own) that holds all
of these; the original game, the harness and IDA run inside it, never on the host outside it.
Its packages, with pacman's multilib repository enabled:

| For | Packages |
|---|---|
| building | `base-devel`, CMake, Ninja, `pkgconf`, `sdl2-compat` (with `sdl3` under it), `sdl2_ttf`, `sdl3_ttf` and `libxmp` (the desktop launcher's window), OpenAL, `waylandpp`, `vulkan-headers`, `vulkan-tools`; `desktop-file-utils` for the launcher's `test_desktop_mime_cache`; for the Xbox 360's toolchain, which `scripts/dx.sh deps xbox360` builds, `base-devel`'s `bison`, `flex` and `texinfo`, and GCC's `gmp`, `mpfr` and `libmpc` |
| running | Mesa with the GPU's Vulkan driver, `libpulse` and `libpipewire` (the desktop's audio), `ttf-dejavu` |
| the harness and `recreation.sh check` | `xdotool`, ImageMagick, gdb, Python 3 (pyenv's, below) |
| the harness's `DXCAP_FPS` | MangoHud (`mangohud`, `lib32-mangohud`) |
| the software device against Mesa's CPU drivers | `vulkan-swrast`, Mesa's lavapipe ([the software device](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#the-software-device)) |
| the recreation's private display, the harness's, and the one Windows' tests under Wine draw on | `xorg-server-xvfb` ([the display](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#the-display)) |
| the harness's runs under a Wayland compositor | `sway`, `weston`, `cage` and `mutter` |
| the harness's runs under an input method | `fcitx5` with its Chinese addons and Mozc |
| deploying | `sshpass` |
| packaging PortMaster's | `shellcheck`, which the package's check runs on its script (`tools/pm-check.sh`, the port's) |
| the original under Proton | the 32-bit X11, Mesa, Vulkan, PulseAudio, FreeType, fontconfig, GLib and GnuTLS libraries |
| the RE | `uv`, which runs Hex-Rays' IDA MCP server ([the tools](https://github.com/JuggyMcNutty/dx-reverse-info/blob/main/README.md#the-tools)) |

Besides:

- **Proton**, to run the original and a Windows port's programs and tests (`scripts/wine.sh`).
- **`~/.config/DXEngine/Settings.json`**, which the harness's dxe runs take their renderer from
  where `DXCAP_SETTINGS` names no other
  ([scripted runs](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#scripted-runs-of-both-engines)),
  as the recreation's runs do, its `Type` before the Renderer page's choice
  ([which device draws](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/ENGINE.md#rendering)).
  The desktop launcher never writes it: it gives the engine a folder of its own for each
  profile (`--userdir`), and refuses an engine that has none.
- **pyenv's Python** (`~/.pyenv`), the `python3` on the path, for every Python need: the
  harness's, the tools', IDA's
  ([the tools](https://github.com/JuggyMcNutty/dx-reverse-info/blob/main/README.md#the-tools)).
  Never the container's own `/usr/bin/python3`, which is there for its packages.
- **IDA Pro for Linux** with Hex-Rays' MCP plugin `ida-mcp@HexRaysSA`, for the RE
  ([setting it up](https://github.com/JuggyMcNutty/dx-reverse-info/blob/main/README.md#the-tools)).
- **The owner's SSH key, for pushing**: pushing takes `git@github.com:` remotes and an SSH key
  on the owner's account. The fetches' HTTPS clones need no credentials: all four repositories
  are public.

A device is needed only to deploy to it, run on it and profile it. Every port's `deps`, build,
stage, tests and package need none.

| Device | Reached | For |
|---|---|---|
| a PortMaster handheld | awake on the network, its SSH on | portmaster's `deploy` (the Smart Pro unless `DEVICE` names another) and `profile` (the Smart Pro alone) |
| the Xbox 360 | on the network, its xbdm answering | its `deploy`, `run` and `profile` |
| an Android device | paired over Wi-Fi (Developer options, Wireless debugging, `adb pair` once) | android's `deploy`, `run` and `profile` ([the port](https://github.com/JuggyMcNutty/dxlauncher/blob/android/ports/android/README.md#build-and-run)) |

**A Windows 11 virtual machine** shows what Wine does not show as Windows does: a program
Windows refuses to start, the Recycle Bin's settings, an elevated launcher beside another. It is
on the development machine alone, `~/vm/win11`: Microsoft's evaluation image under KVM (OVMF, no
TPM; no GPU, so the engine draws with the software device).

- `start.sh` starts it.
- `win.sh` runs PowerShell in it over SSH and copies files in and out.
- `Start-InSession` (`dx.ps1`, in its `xfer` folder) starts a program on its desktop, which
  SSH's session has not.

## Commits

- **As JuggyMcNutty** ([the rule](../AGENTS.md#rules)), never the machine's global git identity,
  which is a personal address: every checkout here sets it in its local git config. The fetches
  copy this repository's local identity into a fresh clone (`dx.sh fetch`, `engine.sh fetch`,
  `launcher.sh fetch`) and set none where it has none, so anyone else's clones keep their own;
  this clone, and a clone made any other way, needs it before its first commit.
- **No game files** ([the rule](../AGENTS.md#rules)): the launcher's `tests/fixtures` are
  written stand-ins, and `test_gamefiles` reads the real ones from `gamefiles/` in place.
- A change and the docs it affects go in the same commit, in the repository the change is in;
  the pin that follows it here, with the docs of this one.

## Docs

Each fact lives in one place, and everything else links to it; which doc holds what is the
[table in the README](../README.md#documentation). Every doc in the four repositories is
written this way:

1. **The current state, in the present tense.** No dates on facts; no "was", "once", "since" or
   "no longer"; no story of how something was found; no run IDs; no superseded numbers. Git and
   the commit messages are the record.
2. **A why only where it stops someone undoing a deliberate choice.**
3. **Short sentences, lists and tables.** Plain words over chains of possessives.
4. **Between repositories a link is absolute**, to a branch's copy on GitHub
   (`blob/<branch>/<path>`): `main` of this repository, the RE and the engine, the launcher's
   `main` or the port branch that holds the fact.
5. **No volatile details** that the pins' checks and git already know, such as commit counts and
   lists.
6. **A plan is deleted when its work is done**; what lasts of it moves to the doc that owns it,
   in the same commit.
7. **`AGENTS.md` is edited in place**, never appended to, and kept small: every session loads
   it.
8. **A heading other docs link to keeps its words**; renaming one means fixing every link to it.
9. **A measurement lives in a table that names the engine commit it was taken at**, never in
   prose.
10. **One wrap width per file, 100 at most**; a bare link may run over.
11. **A README's screenshots** are in its repository's `docs/screenshots/`, an exception
    to the rule against committing the game's files ([the rule](../AGENTS.md#rules)):
    - the game's scenes as JPEG, the launcher's screens as PNG, each a few hundred KB at most;
    - from real runs: DXEngine's `shot` on a harness timeline
      ([timelines](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#timelines)),
      a launcher's `shot` in a `DXL_UI_SCRIPT`;
    - taken again when what they show changes, with every copy: this repository's README shows
      copies of DXEngine's and the launcher's, and shots of its own;
    - PortMaster's listing has one of its own, the package's `screenshot.jpg` (the launcher's
      `ports/portmaster/package/`, where PortMaster wants it): 640x480 under 100 KB, from a
      device's screen.
12. **No stage label** in a README ("alpha", "beta"): its status says what plays.

Editing docs with string replacement fails silently when the pattern does not match: prefer full
rewrites, or scripted replacements that assert the pattern was found.

## Drift guards

Docs and scripts that describe the tree are checked against it, so a move or a rename fails
loudly instead of leaving stale instructions. `scripts/dx.sh check` runs the first three and
then its own checks.

**`scripts/check-docs.sh`**, across the workspace's repositories:

- every path a doc names in backticks, a name with a `/`, must exist (a `path:line` by its
  path; a bare file name goes unchecked), and so must every link's target, in its doc's folder
  as GitHub has it;
- every link to a heading (`#anchor`) must find one;
- every link into another of the repositories must name a branch the workspace has -- the
  launcher's `main` and the ports `LAUNCHER-PIN.txt` pins, `main` elsewhere, and in DXEngine the
  engine branches `ENGINE-PIN.txt` pins -- and resolve in that repository's checkout here, a
  commit link to one the checkout has;
- the launcher's repository is named as GitHub names it, dxlauncher, or by its folder's name
  here, which GitHub redirects;
- an engine branch's docs resolve against its own worktree first; a folder `DXEngine-<name>`
  that is no worktree of the engine clone is passed over;
- a checkout git cannot read fails rather than going unchecked, and so does a missing
  `AGENTS.md`.

**`scripts/engine.sh check`**: the engine clone is at the commit `ENGINE-PIN.txt` names, on its
branch, and each port's engine branch's worktree at its own.

**`scripts/launcher.sh check`**: each port's worktree is at the commit `LAUNCHER-PIN.txt` names,
on its branch (and git can read it).

**`scripts/dx.sh check`'s own**:

- every port has its required files;
- the glibc ceiling of whatever is staged: a Windows port's floor and the DLLs its programs
  import; Android's APK's libraries aligned for pages of 16 KiB; a port with nothing staged is
  said skipped;
- a staged engine is whole (its `PORT_ENGINE_FILES`), and a staged launcher's DXController
  folder too (`data/dxcontroller`: `DXController.u`, its `COPYING` and `README`, the patch, and
  no other file of the mod's release, no `DeusEx.u` above all);
- a port's list of the game's builds, by `DeusEx.exe`'s SHA1, and of 1112fm's packages, by
  their GUIDs (`src/core/gamedb.c`, DXLauncher's), is the engine's (`UE1GameDatabase.h`).

Three tests of the launcher's guard a port's own ground:

| Test | On | Guards |
|---|---|---|
| `test_xbox360` | xbox360 | the console's code built for the host with the port's macros and a stand-in for xsdk's launch calls: the hand-over's note and the hand-back, its end recorded for the profile played, the launch data and its 1,020 bytes, a profile's id within FATX's 42 characters, the game and the mods in their fixed folders, made at the first start, DXController always on, anti-aliasing Off |
| `test_pmscript` | portmaster | PortMaster's entry, `Deus Ex.sh`, run as PortMaster runs it, against a ports folder of the test's own and a `control.txt` whose helpers (`get_controls`, `pm_message`, `pm_platform_helper`, `pm_finish`), gptokeyb2 and the launcher are stand-ins that write down what they were asked; and PortMaster-New's rules for the file: its standard header, LF endings, committed 644 |
| `tools/pm-check.sh` | portmaster | which `scripts/ci.sh package portmaster` runs on the package's tree: PortMaster-New's checks for a pull request -- the programs, `shellcheck -S error` and LF endings for the script, no symlinks, nothing over 90 MB, no nested folder or `.gitkeep`, the licences, `gameinfo.xml`'s paths, a 640x480 screenshot under 100 KB, and `port.json`'s `min_glibc` against what the programs need |

## CI

GitHub's CI builds the ports where the pins move: a push to this repository's `main` builds
every port at the commits its pins name, when code changed, and publishes them as a release.
DXEngine and the launcher's branches run the same jobs on a pull request, or by hand from their
Actions tab, never on a push: a round pushes them before the pins, and a run of theirs would
build against the old ones.

| Workflow | Runs on | Builds |
|---|---|---|
| this repository's `.github/workflows/build.yml` | a push to `main`, a pull request into it, by hand | every pinned port, then the release |
| DXEngine's `.github/workflows/build.yml`, the same file on every branch | a pull request into `main` or a port's engine branch (`xbox360`, `android`), by hand | into `main`: every pinned port, `main` at the pull request's commit, a port's engine branch at its pin; into a port's engine branch: that port alone, the branch at the pull request's commit |
| each launcher branch's `.github/workflows/build.yml`, the same file on every branch | a pull request into the branch, by hand | the branch's port; on `main`, the recreation |

Each calls this repository's `.github/workflows/ports.yml`, every step of which is a script
here, so a run can be repeated on this machine.

**The plan.** `scripts/ci.sh plan` decides once what a run builds, and at which commits: the
caller's own repository at the event's, the others at the pins. A port whose engine is a branch
of its own gets that branch's commit and its folder, `DXEngine-<branch>`, checked out beside
`DXEngine/`.

**A port's job** checks the repositories out as the [layout](../README.md#layout) has them,
installs what the runner lacks (`scripts/ci-apt-install.sh`, apt bounded in time), makes a
locale whose decimal point is a comma (`de_DE.UTF-8`, for the launcher's tests of numbers read
and written under one, which pass over where there is none), runs `scripts/dx.sh deps`,
`build`, `stage` and `test`, and packs the staged app (`scripts/ci.sh package`). What a port
adds:

| Port | Its job's own |
|---|---|
| windows-x86_64 | its tests run under the Proton build this machine's Steam has, pinned in `scripts/ci.sh`, on an Xvfb display |
| portmaster | the package's sysroot comes from TrimUI's SDK and pinned packages, no device ([the toolchains](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/ports/portmaster/README.md#the-toolchains)) |
| xbox360 | it installs what xsdk's toolchain build needs and builds the toolchain from source on its first run, its limits longer for it (90 minutes for `deps`, 150 for the job); later runs restore the toolchain from the runner's cache, keyed on the port's `port.sh` and `scripts/lib/common.sh` |
| android | it restores the SDK, the NDK and the JDK from the runner's cache, keyed on the port's `port.sh`, which pins them; it signs the APK with the owner's release key where this repository's secrets hold it (`ANDROID_KEYSTORE`, base64, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, which the workflow hands to `apksigner` by the environment alone), else with a debug key and a warning; `scripts/ci.sh package` checks the APK as Android installs it (signed, aligned for pages of 16 KiB, its libraries and activities there) |

**What fails a port's job**:

- a compiler or linker warning in our own code (`scripts/ci.sh warnings`); third-party code is
  exempt, a console's toolchain and libraries' headers with it;
- a failed test, named on the run's page by an annotation, without its log opened
  (`scripts/ci.sh failed`);
- a skipped test, but for the test step's `DX_TEST_SKIPS` (`scripts/ci.sh skips`):

  | Test | Skipped on a runner for want of |
  |---|---|
  | `test_gamefiles`, `test_gamefiles_saves` | the game; the second a numbered save in its `Save` too (`Save0001`), a quick save not enough |
  | `test_ui_audio` | the game: its title music |
  | `test_installer_gog` | GOG's installer of the game |
  | `test_inno_corpus` | Inno Setup's own installers, which CI does not fetch |
  | `test_gpu_probe` | a GPU's Mesa driver: skipped where an OpenGL ES context the test makes itself is no GPU's of Mesa's; a probe that fails is a failure |

`test_desktop_mime_cache` runs on the runner's `update-desktop-database`
(`desktop-file-utils`). The recreation's job is `scripts/recreation.sh test`: its build, with
the runner's compiler and SDL2, and its tests.

**What builds nothing.** A change to docs alone starts no run: `*.md` and `docs/`, but not the
notices an app carries, the launcher's `THIRD-PARTY.md` and the engine's `LICENSE.md`. Nor does a
change to what no build reads: the engine's harness, its `tools/perf/`, `tools/calcvel/`,
`tools/host-tools.sh` and `tools/natives_audit.py`; the workspace's `LICENSE`, `tools/probes/`
and `scripts/check-docs.sh`. A push of pins whose commits change only those builds nothing. The
list is `scripts/ci.sh`'s `is_code`; each workflow's `paths` filter says the same.

A push to `main` is compared with the last release, not with the commit before it: a run still
pending is cancelled by the next push's, and a failed run releases nothing, so the next run
builds what they would have.

**Releases** (`scripts/ci.sh publish`). This repository's are for players. Their notes are
[`RELEASE-NOTES.md`](../RELEASE-NOTES.md), the owner's own words on what a player will notice,
written for each release and pushed with its pins; then a table of the downloads and their
install steps; then a link to the comparison of each engine and launcher pin that moved.
DXEngine's and dxlauncher's name the commits built and list what changed since the release
before them, commit by commit.

The notes (the owner's, 2027-01-01) end with **Thanks**: each contributor since the last
release, named as they name themselves, and what each gave, a pull request or a finding; the
testers' own part of it is to come. On mods they stay general, naming none.

A release always has words of its own (the owner's, 2026-12-20): `scripts/dx.sh check` fails,
and CI's plan refuses the pins' push, where the pins bring code since the last release and
`RELEASE-NOTES.md` has not changed since it (`scripts/ci.sh notes`). A run started by hand only
warns, and its notes open with a line that the builds are the latest's.

| Repository | Tagged | Holds, for each port | When |
|---|---|---|---|
| this one | `<date>-<sha8>`, its commit | `DX-<port>` of each port: the app, launcher and engine together | every run of the pins that builds |
| DXEngine | `<date>-<sha8>`, the engine's commit; a rebuild of one commit the same day `<date>-<sha8>.2` and on | `DXEngine-<port>`: the engine alone, its notices with it, of each port that builds `main` | when its code changed since its last, or its build did since this repository's last: a port branch's `engine.cmake`, toolchain, `port.sh` or `cmake/deps.lock` (SDL3's version), the workspace's build scripts or `ports.yml` |
| DXEngine, one per port whose engine is a branch of its own | `<port>-<date>-<sha8>`, the branch's commit | `DXEngine-<port>`: that port's engine alone | when the branch's code changed since its last, or its build did |
| dxlauncher, one per port | `<port>-<date>-<sha8>`, the branch's commit | `DXLauncher-<port>`: the launcher alone | when that branch's code changed since its last |

What each file is:

- **A tarball**, its files root's (owner and group 0), for the Linux ports.
- **A zip** for the Windows port and the Xbox 360: the console's app folder `DeusEx`, as its
  `Apps\DeusEx` is, and its engine-alone zip with the `DXEngine.args` its title takes its words
  from.
- **PortMaster's one zip**, `DX-portmaster.zip`, as PortMaster's own packages are (`Deus Ex.sh`
  and `deusex/` at its top, laid out and checked by the port's `port_package`), and
  **Android's one APK**, `DX-android.apk`: the launcher and the engine in each, no file of
  either alone, and no DXEngine or dxlauncher release of their own.

`scripts/ci.sh package` makes all three of a port's files from the staged app (PortMaster's and
Android's one). They are each run's artifact too, kept two days (the releases keep the files),
a pull request's among them.

**`RELEASES_TOKEN`** makes DXEngine's and dxlauncher's releases from this repository's runs,
which GitHub's own token cannot:

- it is a fine-grained token of the owner's with Contents read and write on both, a secret of
  this repository alone, which its runs also read the others with;
- without it a run publishes this repository's release alone, with a warning;
- when it expires (in October 2027), a new one replaces the secret.

The repositories being public, everything else reads them without a token: DXEngine's and the
launcher's own runs, and here `scripts/ci.sh`'s `plan` and `publish`, over HTTPS, or over SSH as
`DX_OWNER_GIT=git@github.com:JuggyMcNutty` names them.

## Gotchas that cost time

Device-specific ones are in each port's README, the engine's in its
[`docs/DEVELOPMENT.md`](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/DEVELOPMENT.md#gotchas).
These apply everywhere:

- **A binary built against a newer glibc than the device's will not load.** glibc 2.34
  re-versioned the startup symbols; one `GLIBC_2.34` reference is enough.
  - Every Linux port sets a ceiling (`DXL_PORT_GLIBC_MAX`) that its branch's
    `scripts/check-abi.sh` enforces after each build.
  - Each is built with a toolchain whose own glibc is at most the ceiling: every port's 2.28 by
    Godot's Buildroot SDKs (`dx_fetch_buildroot`); Bootlin's (`dx_fetch_bootlin`) for a device
    older than that.
  - A device's own libraries may need more than the ceiling, which GNU ld rejects: the link
    then ignores what shared libraries leave undefined, as PortMaster's package's engine does
    against TrimUI's SDK
    ([its toolchain file](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/ports/portmaster/toolchain-cxx.cmake)).
- **Started without `--ini`, as an engine run by hand is, DXEngine
  reads `DXE-DeusEx.ini`/`DXE-User.ini` in the game's `System` once it has first written them**
  (a setting saved, the window resized, or its exit),
  not `DeusEx.ini`/`User.ini`, and of the keys the original launcher writes it reads few; a stub
  `DeusEx.ini` kills it. The launchers start it with `--ini` and `--userini`: DXLauncher the
  profile's, `main` the game's `<Package>.ini` and `User.ini`
  ([running it](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/ENGINE.md#running-it)).
- **Never `pkill -f` or `pgrep -f <pattern>`** in a command whose own text contains the pattern:
  it matches the shell running it. Use `pidof`, `pgrep -x`, or bracket a letter
  (`pgrep -f "[D]XEngine --no-launcher"`), and bracket it everywhere the command names it.
- **The launcher's tests want a short `TMPDIR`.** They make the runtime folder each launcher
  runs in (`XDG_RUNTIME_DIR`, `tests/test.h`) under it, and a socket's path holds 107 bytes
  (`sun_path`): a `TMPDIR` of more than some 45 characters fails every hand-over
  (`test_runtime`, `test_play`, `test_gamefiles`). Give such a shell
  `TMPDIR=/run/user/$(id -u)/dxt`, the folder made first.
- **Deus Ex's UnrealScript source is embedded in `System/DeusEx.u`**: search it before guessing
  what the game's script does
  ([working on the binaries](https://github.com/JuggyMcNutty/dx-reverse-info/blob/main/README.md#working-on-the-binaries)).
- **CMake build directories cannot move.** Their caches hold absolute paths; after moving a
  tree, delete its build directory and rebuild. So do `build/dxcap`'s links and the validation
  layer's manifest in `deps/`: after moving the parent folder, run `dxcap.sh setup` (then
  `compile`) and `host-tools.sh` again.
- **`build` does not restage.** The staged app keeps whatever binary the last `stage` copied, so
  a run after `build` alone tests the old engine (its log shows `Unimplemented` lines the
  current engine does not log). Stage before running -- and never copy over an engine that still
  runs (`stage` into the app it runs from; `recreation.sh install` into `gamefiles/System`): the
  copy fails with `Text file busy` and the old binary stays.
- **Every port's engine builds from the one tree** (`scripts/engine.sh build <port>`), but a port
  whose engine is a branch of its own, from that branch's worktree: an edit made while a build
  runs goes into that build. Builds, harness runs and the Wine tests share that tree and the
  Wine prefix, and the launchers' tests and the harness the game's files: run them one at a
  time.
