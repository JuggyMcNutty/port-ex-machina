# Revision and The Nameless Mod on DXEngine

## Context

A mod with native code of its own does not play on DXEngine but HX: its first call of a native
the engine lacks stops the game, and what its DLLs change in the engine is not there. Revision
and The Nameless Mod (TNM 2.0) are the next two, to full parity with the original. Both start
from a `System` of their own (`--system`, there already) and share one framework of DLLs.

The owner's decisions (2026-12-29):

- **The rule against reading active mods is lifted**, and every mention of it removed: any
  mod's DLLs are read as the game's are, when a need comes up. (GMDX: Augmented Edition stays
  out: that is its licence, not this rule.)
- **Fully** means the single-player campaign, and: achievements and stats kept locally, every
  Revision mode, multiplayer, and RenderExt's picture.
- **The copies**: Steam's Revision, GOG's Revision (1.6.3.0, the installer in `reference/`),
  TNM as Steam's Workshop item 1774011024, and ModDB's standalone TNM (to fetch).
- **Desktop first**: linux-x86_64 and windows-x86_64; the other ports a later item.

What is missing, by the natives audit (`reference/mods/_inventory/audit/{revision,tnm}.txt`;
the engine's own `--audit-natives` agrees: Revision 746 declared, 33 lacking) and
`reference/mods/README.md`'s table of native code:

| DLL | Shipped by | Script natives lacking | Beyond natives |
|---|---|---|---|
| `EngineI.dll` | both | `GamePlatform`'s 25 (1350-1386) | `InputDevice` |
| `DXOgg.dll` | both | 7: the Ogg music player | |
| `ConSys.dll`, rebuilt | both | `ConversationList.BindConversations` 2063 | what else the rebuild changes |
| `RF.dll` | both | none by script | `RFGameEngine`, `RFConsole`, the `*Natives` classes, `LevelPatch`, the demo fix |
| `RenderExt.dll` | both | none | `Render=RenderExt.RenderExt` |
| `Revision.dll`, `Revision.exe` | Revision | none | `RevGameEngine`, `RevConsole`; the exe's `*Substitute` classes |
| `SteamDrv`, `RGalaxy`, `ALAudio`, `WinDrvLite`, `Window`, `D3D9Drv`, `OpenGLDrv` | Revision | none | the ini's platform, audio, client and render classes |
| `TNMNative.dll` | TNM | 25: log file, regex, time, Lisp, sound, renderer change, tests | `tnmCanvas` |
| `TNMFU.dll` | TNM | 6: UI scaling, free disk space, trace texture, unlit surfaces | its hooks |
| `TNMSaveBugHotfix.dll` | TNM | 3 | its hook |
| `Engine.dll` 1 byte, `Extension.dll` 16 bytes, TNM's `Render.dll` rebuilt, `Core.dll` the SDK's | | | what each change does |

Revision's packages are version 69 and it rebuilds eleven of the game's own (`DeusEx.u`,
`Engine.u`, `Extension.u`...); its ini names `GameEngine=Revision.RevGameEngine`,
`Console=Revision.RevConsole`, `Render=RenderExt.RenderExt`,
`GamePlatform=SteamDrv.SteamGamePlatform`, `AudioDevice=RGalaxy.GalaxyAudioSubsystem`.

## Approach

As HX's was done: each DLL read in IDA, its behaviour written in dx-reverse-info in our own
words (never decompiled code, no IDA database committed), then DXEngine's code for it, made
only for the mod's classes and switched on by the ini's class names, each piece proven by a
scripted run of both engines. The shared framework first, then Revision, then TNM. Everything
on DXEngine's `main` and the launcher's `linux-x86_64`, cherry-picked to `windows-x86_64`.

Each phase ends at a gate: the checks of "Done" in AGENTS.md pass, the docs say the new state,
and the owner is told what is ready. Nothing is pushed or pinned without the go-ahead.

## Files to modify

- **port-ex-machina**: `AGENTS.md` (Decided's "Reading the original" and "Mods", To do),
  `docs/ROADMAP.md`, `docs/bugs.md` (findings), `docs/DEVELOPMENT.md` (the mods' runs).
- **reference/mods** (in no repository): `README.md` (the active/abandoned split gone; TNM's
  and GOG Revision's rows), `reference/mods/_inventory/audit/remake.sh`.
- **dx-reverse-info**: `README.md` (the binaries; HX's line reworded), new `enginei-dll.md`,
  `rf-dll.md`, `renderext-dll.md`, `dxogg-dll.md`, `revision-dll.md`, `tnmnative-dll.md`,
  `tnmfu-dll.md`, and sections in `consys-dll.md`, `engine-dll.md`, `extension-dll.md`,
  `render-dll.md`, `launcher.md` for the changed builds.
- **DXEngine**:
  - `DXEngine/Packages/{EngineI,RF,DXOgg,Revision,TNM}/` and `DXEngine/Native/N<Name>.cpp`, as
    `Packages/HX/` and `Native/NHX.cpp`;
  - `Engine.cpp` (the ini's `GameEngine=`, `Console=`, `Render=`, `GamePlatform=`),
    `Package/PackageManager.cpp`, `NativesAudit.cpp`;
  - `Audio/` (Ogg music beside `GalaxyMusic`; `stb_vorbis.h` is there);
  - `Render/` (RenderExt's picture); `Network/` (the mods' net play);
  - `tools/dxcap/mods.sh` (`revision`, `tnm`), `tools/natives_audit.py`;
  - `docs/NATIVES.md` (Mods: a part each, as HX's; "Not needed for single player"'s line on
    Revision), `docs/ENGINE.md`, `docs/DEVELOPMENT.md`.
- **deusex-launcher** (`linux-x86_64`, then `windows-x86_64`): the Mods import for a mod with
  a `System` of its own beside the game's, Steam's Workshop layout, GOG's Revision installer
  through the GOG unpacking; `docs/LAUNCHER.md`.

## Reuse

- `--system`, the paths' `.int` files and `Language=opt`: NATIVES.md, Mods.
- HX's pattern for a mod's classes, natives, game engine, net rules and console words:
  `DXEngine/Packages/HX/UHX.*`, `HXGame.*`, `Native/NHX.cpp`; HX's own
  `BindConversations` for ConSys's 2063.
- The property-tag skipping and version tests already proven on Revision's version 69
  packages (bugs.md, line 287).
- `tools/natives_audit.py --mod`, `--audit-natives`, `tools/dxcap.sh` with `DXCAP_SOURCE_INI`,
  `tools/dxcap/mods.sh side|coop`, `tools/dxcap/vfb.sh` (no window on the desktop).
- DXLauncher's GOG installer unpacking and its Mods import with the natives audit.
- The `ida-re` skill and `reference/idb-backup`'s databases of the game's DLLs, to diff the
  mods' changed builds against.

## Found

- **GOG's installer holds no Revision**: `revision_1.6.3.0` is in its file's name alone. Steam's
  is the one copy here.
- **ModDB** answers a download with a browser's challenge: the standalone TNM is the owner's to
  fetch.
- **TNM's ini names the game's own** `GameEngine`, `Render`, `ViewportManager` and audio: `RF.dll`
  and `RenderExt.dll` lie in its folder, and nothing in the ini loads them.
- **RF's `LoadMap`** (10 KB) is the game engine's written again, as are its `Browse`, `SaveGame`
  and ten natives (1000, 1050, 1051, 1410, 2051, 3001, 3011, 3012, 3016, 3093): read against the
  game's for what differs.

## Done

Each piece, how it was proven and what differs by choice is
[NATIVES.md's Mods](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md#mods);
what the DLLs do, dx-reverse-info's docs. In short: both mods' natives (the audit at 0), RF's
game engine, RenderExt, the achievements and Ogg music, every mode and option of Revision, 219
maps, menus, saves both ways, travel, Revision's net play both ways, and the import into
DXLauncher on linux-x86_64 and windows-x86_64.

## Steps left

- [ ] **The owner's play by hand**: each mod's campaign, or a mission's length of it, on
      linux-x86_64: the conversations, the fights and the sound by ear, which no scripted run
      judges.
- [ ] **The Nameless Mod standalone**, from ModDB, fetched by the owner: inventoried beside the
      Workshop's, imported, its first map run.
- [ ] **On Windows itself**: each mod's menu and first map in the virtual machine.
- [ ] **The other ports** (handhelds, Android, the Xbox 360): the launcher's change
      cherry-picked, memory and speed with HDTP and New Vision measured first.
- [ ] **`ALAudio.dll`**, an audio device Revision ships and its ini does not name: its lip sync
      and reverb settings read if the owner wants them.

## Verification

- `tools/natives_audit.py --mod` and `--audit-natives` for both mods: 0 lacking.
- `tools/dxcap/mods.sh side IntroConsole|ModStartConsole revision tnm`: the shots' pairs
  alike; a probe per native or hook, its values alike in both engines, cited in NATIVES.md.
- Logs of a mission's length clean of script errors on DXEngine.
- `scripts/dx.sh test`, `scripts/dx.sh check`, every shipping cross port warning-free,
  `scripts/dx.sh test windows-x86_64`.
- The stock game and the six mods that play today unchanged (`mods.sh side`, the engine's
  scripted runs).

## Risks

- **Size**: RF and RenderExt are engine-wide; each is cut into pieces of a session's length
  once read, the plan's steps refined then.
- **The original as reference**: Steam's `Revision.exe` may not run without Steam under Wine;
  GOG's copy is the fallback.
- **Version skew**: Steam's and GOG's Revision, the Workshop's and ModDB's TNM may differ in
  DLLs; each difference documented, the newest the target.
