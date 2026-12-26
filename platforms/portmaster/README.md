## Notes

Thanks to everyone who worked on [Dusklight](https://github.com/TwilitRealm/dusklight) and the
[zeldaret/tp](https://github.com/zeldaret/tp) decompilation it is based on, and to
[bmdhacks](https://github.com/bmdhacks/dusklight) for the changes for handhelds. The game is drawn by
[Starlet](https://github.com/Producdevity/starlet) (GPL-3.0). `dusklight-starlet/licenses/NOTICE.txt`
lists every component and its license.

This is an unofficial fan project, not affiliated with Nintendo. When you report a problem, attach
`dusklight-starlet/log.txt` from the run where it happened.

The port needs OpenGL ES 3.1 and glibc 2.31 or newer.

## Installation

1. Dump your own Twilight Princess disc (GameCube or Wii) as `.iso`, `.gcm` or `.rvz`. The
   [Dolphin guide](https://wiki.dolphin-emu.org/index.php?title=Ripping_Games) explains how.
2. Install the port, then copy the disc image into `dusklight-starlet/assets/`. Any filename works.
3. Start **Dusklight (Starlet)** from the Ports list. Keep the disc image: the game reads it while you
   play. The first launch after an install or update prepares the game's shaders, which takes a minute or
   two.

The port installs next to PortMaster's Dusklight (folder `dusklight`) and doesn't change it. If
PortMaster's Dusklight is installed, the port uses its disc image when `dusklight-starlet/assets/` has
none, and copies its saves on the first launch.

## Saves

Saves and shader caches are in `dusklight-starlet/runtime/TwilitRealm/Dusklight/`. Copy the folder to back
them up.

## Controls

Buttons follow the Nintendo layout: A is the right face button, B the bottom, X the top and Y the left.
Select + Start exits. Menu (Guide) opens the settings menu and performance overlay.

## Options

The settings menu has a Game page. Everything on it is off by default:

- **Free camera**: the right stick moves the camera freely. Up at rest still opens first person.
- **Invert camera X** and **Invert camera Y**: the right stick moves the camera the other way. Invert
  camera Y only works with Free camera on.
- **Invert aiming Y**: the left stick aims the other way up and down in first person.
- **Hold B for instant text**: holding B shows and skips messages at once.
- **Faster climbing**: climb ladders and vines faster.
- **Hold to mash**: hold the button instead of pressing it again and again.
- **Quick transform**: R2 and Y change between human and wolf, once Midna can do it.

The game's other settings are in `dusklight-starlet/runtime/TwilitRealm/Dusklight/config.json`. Delete the file
to go back to the defaults.

To lower the GPU load, set `"game.internalResolutionScale": 0.5`. The game then draws 304x224 pixels
instead of 608x448, so the picture is softer. The settings menu stays sharp. `0` is the full resolution. A
change takes effect at the next launch.

## Compile

Source and build instructions:
[dusklight-linux-arm-port](https://github.com/Producdevity/dusklight-linux-arm-port) (GPL-3.0).
