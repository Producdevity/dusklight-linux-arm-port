# Dusklight for Linux ARM handhelds

This fork of Dusklight runs on Linux ARM handhelds with [PortMaster](https://portmaster.games). It draws
with [Starlet](https://github.com/Producdevity/starlet), a GameCube and Wii compatibility layer, and
builds on [bmdhacks/dusklight](https://github.com/bmdhacks/dusklight) and
[bmdhacks/aurora](https://github.com/bmdhacks/aurora), the OpenGL ES ports that PortMaster's Dusklight
uses. The Aurora fork is [Producdevity/aurora](https://github.com/Producdevity/aurora).

- Install: download `dusklight-starlet.zip` from the
  [releases](https://github.com/Producdevity/dusklight-linux-arm-port/releases) and follow the
  [package README](platforms/portmaster/README.md).
- Build: `platforms/portmaster/build.sh NAME` builds `build/NAME/dusklight.ship` in Docker. Add
  `--pgo-generate` or `--pgo-use FILE.profdata` for profile-guided optimization.
- Package: `platforms/portmaster/package.sh build/NAME OUTPUT_DIR` makes the PortMaster zip. Set
  `PORTMASTER_MV_DIR` or `SDL3_SHIM` as the script describes.
- Contribute: install [pre-commit](https://pre-commit.com) and run `pre-commit install` once.
  `pre-commit run --all-files` checks the files this fork adds; upstream files keep their own style.
- License: the binary contains Starlet and is distributed under GPL-3.0.
  [NOTICE.txt](platforms/portmaster/licenses/NOTICE.txt) lists every component.

The rest of this README is upstream's.

<div align="center">
  <img src="res/logo.png" alt="Logo" width="640">

  <p align="center">
    <a href="https://twilitrealm.dev">Official Website</a>
    •
    <a href="https://discord.gg/6NpMhefCK9">Discord</a>
  </p>
</div>

# Overview

Dusklight is a reverse-engineered reimplementation of Twilight Princess.

It aims to be as accurate as possible to the original while also providing new options, enhancements, and tools to customize your experience.

> [!IMPORTANT]
> Dusklight's official website is https://twilitrealm.dev/, any other website is not affiliated and may be promoting AI-generated misinformation.

# Setup

> [!IMPORTANT]
> Dusklight does *not* provide any copyrighted assets. You must provide your own copy of the original game.

> [!IMPORTANT]
> At a minimum, Dusklight requires a GPU with support for D3D12, Vulkan 1.1+, or Metal. For older devices, best-effort support is provided for D3D11 and OpenGL ES (Android), but will not achieve full accuracy or performance. Your experience with specific hardware, operating systems, and drivers may vary.

### 1. Dump your game

You must dump your own copy of the game. Please see [this article](https://wiki.dolphin-emu.org/index.php?title=Ripping_Games) for instructions. After dumping, you can use a program like [Dolphin](https://dolphin-emu.org/) or [nodtool](https://github.com/encounter/nod/releases) to convert the `.iso` to `.rvz` to save space.

Dusklight currently supports all commercial discs except for Wii's Korean release.

> [!NOTE]
> Dusklight is based on the [Twilight Princess decompilation](https://github.com/zeldaret/tp), which is currently only matching for GameCube. As a result, even when playing Dusklight with a Wii disc, you will be presented with the GameCube version's HUD and certain other specificities.

### 2. Install Dusklight

Visit the [official installation guide](https://twilitrealm.dev/install/) for full instructions.

# Building

If you'd like to build Dusklight from source, please read the [build instructions](docs/building.md).

Pull requests are welcomed! Note that we do not accept contributions that are primarily AI-generated and will close your PR if we suspect as much. Please also see the [code conventions](docs/code-conventions.md).

# Credits

Special thanks to the [TP decompilation](https://github.com/zeldaret/tp) team, the GC/Wii decompilation community, the [Aurora](https://github.com/encounter/aurora) developers, the [TP speedrunning community](https://zsrtp.link), and all [contributors](https://github.com/TwilitRealm/dusklight/graphs/contributors).

<br/>
<div align="center">
    <a href="https://github.com/encounter/aurora">
        <img src="assets/aurora-powered.png" alt="Powered by Aurora" width="800">
    </a>
</div>
