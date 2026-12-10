## Dusklight (Starlet)

The Legend of Zelda: Twilight Princess on Linux ARM handhelds. This is
[Dusklight](https://github.com/TwilitRealm/dusklight), the native port built on the
[zeldaret/tp](https://github.com/zeldaret/tp) decompilation, with
[bmdhacks](https://github.com/bmdhacks/dusklight)' handheld changes, drawn by Starlet, a GameCube
and Wii graphics layer for OpenGL ES.

The port installs next to PortMaster's Dusklight (folder `dusklight`) and does not change it.

## Install

1. Dump your own Twilight Princess disc (GameCube or Wii) following the
   [Dolphin guide](https://wiki.dolphin-emu.org/index.php?title=Ripping_Games). `.iso`, `.gcm` and
   `.rvz` work.
2. Copy the disc image to `dusklight-starlet/assets/`. If PortMaster's Dusklight is installed with
   a disc in `dusklight/assets/`, the port uses that one.
3. Launch **Dusklight (Starlet)** from the Ports menu.

On the first launch the port copies the memory card saves of PortMaster's Dusklight, if present.
Saves, settings and shader caches live in `dusklight-starlet/runtime/TwilitRealm/Dusklight/`.
The first launch after an install or update builds the game's shaders behind a progress bar, which
takes a minute or two.

## Controls

The game's GameCube controls, on the handheld's buttons. Start+Select quits. Menu (Guide) opens the
overlay menu: performance HUD and port options.

## Settings

`runtime/TwilitRealm/Dusklight/config.json` holds the game settings. Delete it to return to the
defaults (`config.json.default`).

To lower the GPU load, set `"game.internalResolutionScale": 0.5`. The game then draws 304x224 pixels
instead of 608x448, so the picture is softer. The overlay menu stays sharp. Set it back to `0` for
the full resolution. The change takes effect at the next launch.

## Reporting problems

Send `dusklight-starlet/log.txt` from the launch that failed. Its first line names the package
and the device.

## Licenses

`dusklight-starlet/licenses/NOTICE.txt` lists every component and its license. Game data is
user supplied and is not part of this package.
