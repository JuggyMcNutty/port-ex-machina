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
- **The "run due" items** a desktop run proves: REN.79 (a machine with two GPUs); LUI.16
  (Windows with two displays at two scales).

## 2. Mods

- **The ones with no natives**: The Zodiac, Hotel Carone, GMDX, Deus Ex Randomizer and
  Transcended, and HX, each run side by side with the original from its DXLauncher profile
  (DXEngine's `tools/dxcap.sh`, `DXCAP_SOURCE_INI`): the menu's flyby and a new game's first
  map alike but for what NATIVES.md says (NET.52 and HDTP's coronas fixed); next, each played
  further, a mission's length, against the original.

## 3. The engine

- **D3D11 to parity** with the Vulkan device (REN.81's and REN.96's run among it), then offered
  by windows-x86_64's launcher.
- **One linux-aarch64 engine build** for every aarch64 device, the Smart Pro's among them.

## 4. The devices

- **The Xbox 360**: 30 frames a second at 720p; NET.49, AUD.30, ENG.68, ENG.70, ENG.76,
  X.19, LUI.25; ENG.63's runs on the console; the "owner's play due" items (ENG.62, ENG.67,
  ENG.69, ENG.71, ENG.72, LUI.23, LUI.24, LPORT.25, LPORT.27); [`HANDOFF.md`](HANDOFF.md)'s items.
- **The Smart Pro** brought to the Xbox 360's tailoring; LPORT.17's sleep, the owner's run.
- **Android**: its push and pins at the owner's go-ahead, its release key in the secrets.

## 5. Last

- **Cheats with the pad**, the owner's design.
- **The next sweep**: bugs.md's Not yet read, area by area.
- **The 1.0 release**, deferred by the owner (2026-12-12) to a date of his: every port's README
  and the workspace's docs read through, the release notes the owner's.
