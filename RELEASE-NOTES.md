## Every platform

- **The game's performance figures, from the launcher**: Settings, Display, Performance figures
  shows them over the game: the frame rate, where a frame's time goes, or everything the
  renderer counts. They are off until asked for.
- **A memory card that takes no links** no longer stops the launcher at "The profile was not
  made: cannot link", which a tester met on an RG552 under AmberELEC with an exFAT card.

## On OpenGL ES

- **Faster**, the picture the same: the game sends a frame to the graphics driver in one go.
  Frames a second from a level's start, the handhelds at their full clocks:

  | Device | Liberty Island | Hong Kong's market | Area 51 |
  |---|---|---|---|
  | R36H | 20 to 24 | 22 to 25 | 55 to 70 |
  | TrimUI Smart Pro | 27 to 29 | 32 to 35 | 58 to 59 |
  | Mangmi Air X (Android) | 17 to 29 | not measured | not measured |

  The game on Vulkan runs as before. Thanks to
  [Ganimoth](https://github.com/Ganimoth), who found what slowed these handhelds and sent
  [patches](https://github.com/Ganimoth/port-ex-machina/tree/performance-patches/patches)
  measured on an Anbernic RG CubeXX: this is the first of them, its frame queue, reworked for
  every device.
- **Some 10 MB less memory** on the R36H and the Smart Pro.

## PortMaster's handhelds

- **The launcher looks further for OpenGL ES** where a firmware draws straight to the screen, so
  that it is found and chosen without being set by hand. It is written for AmberELEC, whose
  RG552 reported no graphics driver, and not yet run there.
