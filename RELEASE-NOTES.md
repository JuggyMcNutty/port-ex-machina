## Every platform

- **Closer to the original game**: how people, doors, lifts, projectiles and falling things
  move, what characters hear, and what mirrors show were compared with the original moment by
  moment over its whole campaign, and the differences found were put right. Characters no
  longer hear noises from twice as far as they should.

## Linux and Windows

- **Mods play better, and more of them**: the aim is every mod. Those with native code of their
  own are not tried on the other platforms yet.
- **A mod that keeps its own settings file** keeps its own brightness and volumes.

## On OpenGL ES

- **Faster on handhelds whose graphics driver is slow to change a lit surface**, the picture the
  same. An Anbernic RG CubeXX, from a level's start, by the contributor's own measurements: 23 to
  29 frames a second on Liberty Island, 34 to 40 in Hong Kong's market, 30 to 44 in Battery Park.
  On a TrimUI Smart Pro, Liberty Island goes from 29 to 31; an R36H gains nothing from it.

## PortMaster's handhelds

- **Square screens**: a new profile no longer cuts the game's text off at the left and right
  edges. A profile made before keeps its render scale: make a new one, or raise it in Settings.

## Thanks

- [Knifethrower](https://github.com/Knifethrower) wrote this release's OpenGL ES speed-up and
  measured it on three handhelds
  ([DXEngine's pull request 3](https://github.com/JuggyMcNutty/DXEngine/pull/3)).
- [Ganimoth](https://github.com/Ganimoth) first found the slow lit surfaces behind it.
