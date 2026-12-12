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

- **The launcher's tests, left of the audit**: the cut to 31 s is linux-x86_64's
  (`c51b134`), to be cherry-picked to every branch; the shots' 4K size cut to one input mode;
  `test_make_waits`' preset and pad layout checked, `test_recovery`'s renderer on a machine of
  one; the repeated `settings_kept` run gone; `test_ui_scripts` on SDL's offscreen video
  driver, so CI runs it.
- **LPORT.19**: the Windows port's 32-bit times, and `--install-desktop`'s failure said in a box.
- **WIN.57**: Katakana/Hiragana, the keypad's equals and comma named in every window.
- **A net speed option** in DXLauncher (`ConfiguredInternetSpeed`), the To do's.
- **Android's `Touch.*` settings** on a launcher page.
- **REN.104**: Android's shot without the gamma, patterned.
- **The "run due" items** a desktop run proves: WIN.35, WIN.39, WIN.40, WIN.41, WIN.45, WIN.46,
  WIN.49, WIN.50, WIN.52, WIN.56 (the windows' input), LUI.22, LPORT.18 (GNOME's frame);
  AUD.27, ENG.46, LPORT.13, LPORT.14, LPORT.22, LUI.16 (Windows', under Wine where Wine
  can show it, else the owner's machine).
- **For the owner to rule**: ENG.40 (keys held at a focus gain), WIN.54 (Wayland's own
  decorations), REN.92 (EGL 1.4): a feature each, or by choice.

## 2. Mods

- **The ones with no natives**: The Zodiac, Hotel Carone, GMDX, Deus Ex Randomizer and
  Transcended through DXLauncher's Mods, what each meets in DXEngine fixed against the original.
- **HX and HXFix** through DXLauncher's Mods.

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
- **The 1.0 release**: every port's README and the workspace's docs read through, the release
  notes the owner's.
