## TrimUI Smart Pro

- **Smart Pro players: switch to `DX-portmaster.zip`.** The spruceOS app,
  `DX-trimui-smartpro.zip`, is retired, and this release has none: the PortMaster package plays
  on the Smart Pro in its place. Unzip the package into `Roms/PORTS` on the SD card. The card
  ignores letter case, so the app's game folder, `Roms/PORTS/DeusEx`, is the package's own:
  before its first start, move the game's six folders (System, Maps, Music, Sounds, Textures,
  Help) into its `gamedata`, and copy what is in `Saves/DXLauncher` into its `conf`, and your
  profiles and saves come along. Then refresh the Ports list and start Deus Ex from it
  ([installing it](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/README.md#download)).
- **The game's speed is spruceOS's**: its CPU Mode for Ports (Performance unless you change it;
  Overclock is faster), where the app had CPU modes of its own.
- **Quit from the game's menu**: in the package, Select+Start, PortMaster's exit, and spruceOS's
  shutdown -- the battery at 1%, the power key held, a restart -- end the game at once, as a
  crash would: what you saved in the game is kept, the settings changed since it started are
  not, where the app's shutdown saved them.
- **Uninstalling Deus Ex in PortMaster** deletes its folder whole, the game and your saves in
  it: copy its `conf` elsewhere first to keep your profiles and saves.

## PortMaster's handhelds

- **Handhelds with one stick or none**, the TrimUI Brick among them: the package no longer asks
  for two sticks. On such a handheld, L2 is a shift and the d-pad moves and turns (with one
  stick, the stick moves and the d-pad looks and turns), a tap turning the view a little and a
  hold faster; with L2 held, the buttons crouch, toggle the scope and the laser sight, lean and
  quick save
  ([the controls](https://github.com/JuggyMcNutty/dxlauncher/blob/portmaster/ports/portmaster/package/README.md#controls)).
  On the Brick every map of the game draws at 30 frames a second or more at its start with the
  package's settings; it is not yet played by hand.
- **The weapon and augmentation wheels by the d-pad** there: hold L1 or R1, pick a slot with the
  d-pad, let go.
- **The launcher's Controller page** shows each button's role there, and its role with L2 held.
- **The package's README shows the game's controls**, DXController's, where it showed the
  launcher's own layout, which plays only with DXController off; and how to leave DXLauncher:
  Quit, on Home.

## Every platform

- **The ports' pages, rewritten for players**: the READMEs for Linux, Windows, Android and the
  Xbox 360 now say what each needs, how to install, update and remove it, the first run, the
  controls, where your files are, and each platform's gotchas
  ([the ports](https://github.com/JuggyMcNutty/port-ex-machina#engine-ports)).
