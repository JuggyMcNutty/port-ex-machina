# The road to 1.0

What stands between the project and its 1.0 release, the owner's scope (2026-12-12): every
item below done, or ruled by the owner. A plan: each item is deleted as it is done, and the
file with the last ([docs](DEVELOPMENT.md#docs)). The release stays tagged by its date, as
every release is; 1.0 is its title. Its rules are [`../AGENTS.md`](../AGENTS.md)'s: no push,
pin or release without the owner's go-ahead in the session that makes it.

Work in parallel goes in worktrees of its own, one writer each, committed locally and never
pushed; a launcher change is made on `linux-x86_64` and cherry-picked to each branch that has
the code ([the branches](PORTING.md#the-branches)).

## 1. On this machine, the host's

- **REN.104**: Android's shot without the gamma, patterned.
- **The "run due" items** a desktop run proves: WIN.35, WIN.39, WIN.40, WIN.41, WIN.46,
  WIN.49, WIN.50, WIN.56 (the windows' input), LUI.22, LPORT.18 (GNOME's frame);
  AUD.27, ENG.46, LPORT.13, LPORT.14, LPORT.22, LUI.16 (Windows', under Wine where Wine
  can show it, else the owner's machine).

## 2. Mods

- **The ones with no natives**: The Zodiac, Hotel Carone, GMDX, Deus Ex Randomizer and
  Transcended, and HX, each run side by side with the original from its DXLauncher profile
  (DXEngine's `tools/dxcap.sh`, `DXCAP_SOURCE_INI`): the menu's flyby and a new game's first
  map alike but for what NATIVES.md says (NET.52 and HDTP's coronas fixed); next, each played
  further, a mission's length, against the original.
- **HX and HXFix**: done but the original's `HX.exe` joining a DXEngine host started from
  DXLauncher: HXFix built with HX's HCC and laid into HX's folder as its installer does, a
  profile of it hosting HXFix's co-op and a second DXEngine joining it, HXFix sent as a server
  package (DXEngine's `tools/dxcap/mods.sh coop`; deusex-launcher's LAUNCHER.md, HX's co-op).

## 3. The engine

- **D3D11 to parity** with the Vulkan device (REN.81's and REN.96's run among it), then offered
  by windows-x86_64's launcher.
- **One linux-aarch64 engine build** for every aarch64 device, the Smart Pro's among them.

## 4. The devices

- **The Xbox 360**: 30 frames a second at 720p; NET.49, AUD.30, AUD.31, ENG.68, ENG.70, X.19,
  LUI.25; the "owner's play due" items (ENG.62, ENG.67, ENG.69, ENG.71, ENG.72, LUI.23, LUI.24,
  LPORT.25, LPORT.27); [`HANDOFF.md`](HANDOFF.md)'s items.
- **The Smart Pro** brought to the Xbox 360's tailoring; LPORT.17, LPORT.11.
- **Android**: its release key, then its push and pins at the owner's go-ahead.

## 5. Last

- **Cheats with the pad**, the owner's design.
- **The next sweep**: bugs.md's Not yet read, area by area.
- **The 1.0 release**, deferred by the owner (2026-12-12) to a date of his: every port's README
  and the workspace's docs read through, the release notes the owner's.
