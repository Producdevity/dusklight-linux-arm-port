#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/dusklight-starlet"
# The PortMaster Dusklight port; its disc and saves are reused when this port has none.
PM_GAMEDIR="/$directory/ports/dusklight"
cd "$GAMEDIR" || exit 1
cp -f log.txt log.prev.txt 2>/dev/null
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
# Testers send log.txt; this names the package and device even when the game never starts.
echo "Package $(cat VERSION), $DEVICE_NAME ($DEVICE_CPU, ${DEVICE_RAM} GB), $CFW_NAME $CFW_VERSION, kernel $(uname -r)"

mkdir -p assets
shopt -s nullglob nocaseglob
discs=(assets/*.iso assets/*.gcm assets/*.rvz "$PM_GAMEDIR"/assets/*.iso "$PM_GAMEDIR"/assets/*.gcm "$PM_GAMEDIR"/assets/*.rvz)
shopt -u nocaseglob
if [ ${#discs[@]} -eq 0 ]; then
  pm_message "No Twilight Princess disc image found in dusklight-starlet/assets."
  sleep 5
  pm_finish
  exit 1
fi
echo "Disc: ${discs[0]}"

# Settings, saves and shader caches stay inside the port folder (SDL pref path TwilitRealm/Dusklight).
export XDG_DATA_HOME="$GAMEDIR/runtime"
user_dir="$XDG_DATA_HOME/TwilitRealm/Dusklight"
cache="$user_dir/starlet"
mkdir -p "$cache" conf
[ -f "$user_dir/config.json" ] || cp config.json.default "$user_dir/config.json"
# First launch: copy the memory cards of an installed PortMaster Dusklight; the originals stay.
if ! compgen -G "$user_dir/*/Card A" > /dev/null; then
  for card in "$PM_GAMEDIR"/runtime/TwilitRealm/Dusklight/*/"Card A"; do
    [ -d "$card" ] || continue
    region=$(basename "$(dirname "$card")")
    echo "Copying saves from $PM_GAMEDIR ($region)."
    mkdir -p "$user_dir/$region"
    cp -R "$card" "$user_dir/$region/"
  done
fi
# A new binary may build different shaders: drop the compiled ones, keep the program list.
if [ -f "$XDG_DATA_HOME/.binary-stamp" ] && [ "dusklight.${DEVICE_ARCH}" -nt "$XDG_DATA_HOME/.binary-stamp" ]; then
  echo "New build: clearing the shader caches."
  find "$cache" -mindepth 1 -maxdepth 1 ! -name programs.list -exec rm -rf {} +
  rm -f "$user_dir"/pipeline_cache.db* "$user_dir"/program_binary_cache.db*
fi
touch "$XDG_DATA_HOME/.binary-stamp"
# The packaged list names the shaders to build before they are first drawn; the game adds to it.
[ -f "$cache/programs.list" ] || cp programs.list "$cache/programs.list"
# The overlay menu opens with Menu (Guide); its settings are saved in conf/overlay.ini.
[ -f conf/overlay.ini ] || cp overlay.default.ini conf/overlay.ini

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"
# The bundled SDL3 passes video, audio and input to the firmware's SDL2 through its "sdl2" driver.
export SDL_VIDEODRIVER=sdl2
[ "$CFW_NAME" = ROCKNIX ] && export SDL3SHIM_SDL2_VIDEODRIVER=wayland
export AURORA_RENDERER=starlet

$ESUDO chmod +x "$GAMEDIR/dusklight.${DEVICE_ARCH}"
$GPTOKEYB "dusklight.${DEVICE_ARCH}" &
pm_platform_helper "$GAMEDIR/dusklight.${DEVICE_ARCH}"
# --backend stays on the command line: a missing or broken config.json would pick Vulkan and fail.
./dusklight.${DEVICE_ARCH} --backend opengles --log-level info --dvd "${discs[0]}"

pm_finish
