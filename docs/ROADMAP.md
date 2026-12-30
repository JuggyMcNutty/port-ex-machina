# The road to 1.0

What stands between the project and its 1.0 release, the owner's scope (2026-12-12): every
item below done, or ruled by the owner. A plan: each item is deleted as it is done, and the
file with the last ([docs](DEVELOPMENT.md#docs)). The release stays tagged by its date, as
every release is; 1.0 is its title. Its rules are [`../AGENTS.md`](../AGENTS.md)'s: no push,
pin or release without the owner's go-ahead in the session that makes it.

Work in parallel goes in worktrees of its own, one writer each, committed locally and never
pushed; a launcher change is made on `linux-x86_64` and cherry-picked to each branch that has
the code ([the branches](PORTING.md#the-branches)).

An ID is an open item of [`bugs.md`](bugs.md).

## 1. On this machine, the host's

- **The "run due" item** a desktop run proves: REN.79 (a machine with two GPUs).
- **The launchers' core**: LCORE.46 (a number of 128 bytes or more in an ini, read short under a
  locale with a decimal comma).
- **CI's runner**: X.25, Windows' tests under Wine that hang there now and then; X.28, the
  controller wizard's timed UI script, which a stall of the runner fails.

## 2. Mods

- **The ones with no natives**: The Zodiac, Hotel Carone, GMDX, Deus Ex Randomizer and
  Transcended, and HX, each run side by side with the original from its DXLauncher profile
  (DXEngine's `tools/dxcap.sh`, `DXCAP_SOURCE_INI`): the menu's flyby and a new game's first
  map alike but for what NATIVES.md says. Next: each played further, a mission's length,
  against the original.
- **Revision and The Nameless Mod** play on the desktops, their maps, saves, menus and net play
  as the original's by scripted runs. Next: each played by hand, then the other ports
  ([`plans/revision-tnm.md`](../plans/revision-tnm.md)).

## 3. The engine

- **ENG.78**: DXController's wheels take the wrong slot when the stick is let go first: fixed in
  the fork, its release and the pin in every launcher branch due.
- **D3D11 to parity** with the Vulkan device (REN.96's run among it), then offered
  by windows-x86_64's launcher.
- **One linux-aarch64 engine build** for every aarch64 device, PortMaster's package's among them.

## 4. The devices

- **The Xbox 360**:
  - 30 frames a second at 720p;
  - NET.49, AUD.30, ENG.68, ENG.70, ENG.76, X.19, LUI.25;
  - LPORT.27's run on the console;
  - the "owner's play due" items: ENG.62, ENG.67, ENG.69, ENG.71, ENG.72, LUI.23, LUI.24;
  - [`HANDOFF.md`](HANDOFF.md)'s items.
- **PortMaster's package** brought to the Xbox 360's tailoring.
- **Android**: LPORT.34; LPORT.35 (linux-aarch64's port left on the branch); LPORT.43 (its
  launcher asks the engine for SDL2's window, which the app has none of); ENG.77
  (DXController's fork, or a dead zone past the stick's rest).
- **PortMaster** (the launcher's `portmaster`, [`HANDOFF.md`](HANDOFF.md)):
  - the PortMaster-New pull request, the owner's;
  - LPORT.36 (Select+Start);
  - LPORT.37 (spruceOS's shutdown);
  - LPORT.38 (the spruceOS app's game folder is the port's);
  - LPORT.40 (the picture tears with VSync off; the owner's, later);
  - LPORT.41 (8 to 15 frames a second on a tester's RG40XX-H under muOS, its renderer and
    clocks not known);
  - LPORT.42 (the right stick too quick there; a new profile begins at half the mod's speed,
    not yet judged by hand);
  - LPORT.45 (the game's screens cut at the sides on a square panel: Performance's scale, the
    owner's to rule);
  - LUI.26 (the launcher's pages reflowed for 640x480 screens; the owner's, later);
  - WIN.65 (the game's UI past a 640x480 screen's edges).

## 5. Last

- **Cheats with the pad**, the owner's design.
- **The next sweep**: bugs.md's Not yet read, area by area.
- **The 1.0 release**, deferred by the owner (2026-12-12) to a date of his: every port's README
  and the workspace's docs read through, the release notes the owner's.
