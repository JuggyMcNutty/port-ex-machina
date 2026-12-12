## Android

- **Deus Ex on Android**, one app, `DX-android.apk`: Android 11 or newer on an arm64 device, a
  handheld with a pad or a phone by touch. Copy your game's folder to the device (Games/DeusEx),
  install the app, allow it to read your files, and play
  ([installing it](https://github.com/JuggyMcNutty/deusex-launcher/blob/android/README.md#download)).
- **A pad or touch**: with a pad, DXController drives the game as on the other handhelds; with
  none, an on-screen pad -- a move stick, a drag to look, the buttons as a phone shooter lays
  them out -- and the launcher by taps and drags.
- **Saves cross**: a save made on the device loads on a PC, and a PC's on the device.

## Fixes from a code review

- **Mods made of several folders** (GMDX with its HDTP folder, for one) are now checked for
  native code before their profile is made, as single-folder mods already were.
- **A mod's speech cut short** no longer plays on in silence past its end.
- **Xbox 360**: the game's end is always recorded for the profile you played, a mod whose folder
  you removed from `Mods` can be switched off on the Mods page, and the first start makes the
  `Game` and `Mods` folders for you.
- **Screenshots** are taken as the screen shows them, brightness and all, by default.
