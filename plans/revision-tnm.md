# Revision and The Nameless Mod on DXEngine

Revision (2.0.0, Steam's) and The Nameless Mod (2.0, Steam's Workshop item 1774011024), to full
parity with the original: the single-player campaign, achievements and stats kept locally, every
Revision mode, multiplayer, and RenderExt's picture (the owner's, 2026-12-29). The desktops
first, linux-x86_64 and windows-x86_64; the other ports after.

Both play on the desktops. What DXEngine carries for each, how it was proven and what differs by
choice is
[NATIVES.md's Mods](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md#mods);
what their DLLs do, dx-reverse-info's docs. A plan: each step is deleted as it is done, and the
file with the last ([docs](../docs/DEVELOPMENT.md#docs)).

## Steps left

- [ ] **The owner's play by hand**: each mod's campaign, or a mission's length of it, on
      linux-x86_64: the conversations, the fights and the sound by ear, which no scripted run
      judges.
- [ ] **On Windows itself**: each mod's menu and first map in the virtual machine.
- [ ] **The other ports** (handhelds, Android, the Xbox 360): the launcher's change
      cherry-picked, memory and speed with HDTP and New Vision measured first. The engine's
      part is in every port's engine.
- [ ] **REN.106** ([bugs.md](../docs/bugs.md#ren-the-renderer)): three actors `RenderExt.dll`
      counts as drawn otherwise, its `OccludeBsp` to be read against `Render.dll`'s.
- [ ] **`ALAudio.dll`**, an audio device Revision ships and its ini does not name: its lip sync
      and reverb settings read if the owner wants them.

## What to know

- **Only Steam's Revision is here**: GOG's installer names `revision_1.6.3.0` in its file's name
  alone. ModDB's standalone Nameless Mod is not updated, the Workshop's the one matched.
- **Revision updates itself through Steam**: 2.0.0 changed scripts, maps and music, no DLL. A new
  version is toured again (`TourConsole`), its menus, saves, modes and net play with it.
- **Steam's `Revision.exe` starts only under Steam**: `TNM.exe`, the same build, runs in its place.
