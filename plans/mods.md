# Mods on DXEngine

Every mod is to play as it does in the original, none targeted (the owner's, 2027-01-01):
campaign, menus, saves and net play; achievements and stats kept locally. The desktops first,
linux-x86_64 and windows-x86_64; the other ports after.

What DXEngine carries of mods' DLLs, how each was proven and what differs by choice is
[NATIVES.md's Mods](https://github.com/JuggyMcNutty/DXEngine/blob/main/docs/NATIVES.md#mods);
what those DLLs do, dx-reverse-info's docs. A plan: each step is deleted as it is done, and the
file with the last ([docs](../docs/DEVELOPMENT.md#docs)).

## Steps left

- [ ] **Play by hand**, the owner's: a mission's length of each mod run so far, on linux-x86_64:
      the conversations, the fights and the sound by ear, which no scripted run judges.
- [ ] **On Windows itself**: the menu and first map of a mod with a `System` of its own, in the
      virtual machine.
- [ ] **The other ports** (handhelds, Android, the Xbox 360): the launcher's handling of a mod's
      own `System` and modes cherry-picked, memory and speed with high-resolution models and
      textures measured first. The engine's part is in every port's engine.
- [ ] **The mods not yet run**: each one's natives listed (`tools/natives_audit.py --mod`), its
      DLLs read, its licence first, and carried.
- [ ] **REN.106** ([bugs.md](../docs/bugs.md#ren-the-renderer)): three actors `RenderExt.dll`
      counts as drawn otherwise, its `OccludeBsp` to be read against `Render.dll`'s.
- [ ] **`ALAudio.dll`**, an audio device a mod ships and its ini does not name: its lip sync and
      reverb settings read if the owner wants them.

## What to know

- **A mod updates itself through Steam**: a new version is toured again (`TourConsole`), its
  menus, saves, modes and net play with it.
- **A mod's launcher may start only under Steam** (`Revision.exe`): one of the same build runs in
  its place (`TNM.exe`).
