#!/bin/bash
# Builds the PortMaster port folder and an installable dusklight-starlet.zip from a build
# directory of platforms/portmaster/build.sh.
#
# The game loads libSDL3.so.0 from libs.aarch64: the SDL3 build of PortMaster-MV-New's Dusklight
# port, whose "sdl2" drivers pass video, audio and input to the firmware's SDL2.
# SDL3_SHIM=FILE names a copy of that library, or PORTMASTER_MV_DIR a PortMaster-MV-New checkout
# that has commit $SHIM_COMMIT. The library's SHA-256 must match $SHIM_SHA256.
# CATALOGUE_DIR=DIR adds cover.png and screenshot.png from DIR.
# Usage: [SDL3_SHIM=FILE | PORTMASTER_MV_DIR=DIR] platforms/portmaster/package.sh BUILD_DIR OUTPUT_DIR
set -euo pipefail

SHIM_COMMIT=81edfadc97ef2620ca0dd7a8fe25cd1d2172be60
SHIM_PATH=ports/dusklight/dusklight/libs.aarch64/libSDL3.so.0
SHIM_SHA256=a4e016fcf82e2f3f4479f69c8c0ef8af559e3ad818e077014958e00fbbe8215d

if [ $# -ne 2 ]; then
    echo "usage: [SDL3_SHIM=FILE | PORTMASTER_MV_DIR=DIR] $0 BUILD_DIR OUTPUT_DIR" >&2
    exit 2
fi
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
build=$(cd "$1" && pwd)
mkdir -p "$2"
out=$(cd "$2" && pwd)
name=dusklight-starlet
launcher="Dusklight (Starlet).sh"
port="$out/$name"

[ -f "$build/dusklight.ship" ] || { echo "missing $build/dusklight.ship; build the dusklight-ship target" >&2; exit 1; }
profile=none
if grep -q '^DUSK_PROFILE_GENERATE:BOOL=ON' "$build/CMakeCache.txt"; then
    [ "${PROFILE_TRAINING:-}" = 1 ] || { echo "$build is an instrumented build; set PROFILE_TRAINING=1 to package it for a training run" >&2; exit 1; }
    profile=instrumented
elif grep -q '^DUSK_PROFILE_USE:FILEPATH=.' "$build/CMakeCache.txt"; then
    profile=pgo
fi

stage=$(mktemp -d)
trap 'rm -rf "${stage:?}"' EXIT
shim="$stage/libSDL3.so.0"
if [ -n "${SDL3_SHIM:-}" ]; then
    cp "$SDL3_SHIM" "$shim"
elif [ -n "${PORTMASTER_MV_DIR:-}" ]; then
    git -C "$PORTMASTER_MV_DIR" show "$SHIM_COMMIT:$SHIM_PATH" > "$shim"
else
    echo "set SDL3_SHIM or PORTMASTER_MV_DIR" >&2
    exit 1
fi
actual=$(shasum -a 256 "$shim" | cut -d' ' -f1)
[ "$actual" = "$SHIM_SHA256" ] || { echo "libSDL3.so.0 has SHA-256 $actual, expected $SHIM_SHA256" >&2; exit 1; }

rm -rf "${port:?}" "${out:?}/$name.zip"
mkdir -p "$port/$name"
cp "$here/$launcher" "$port/"
# PortMaster ships scripts without the executable bit; the launcher sets it at run time.
chmod 644 "$port/$launcher"
cp "$here/port.json" "$here/gameinfo.xml" "$here/README.md" "$port/"
cp "$here/$name/"* "$port/$name/"
cp "$build/dusklight.ship" "$port/$name/dusklight.aarch64"
cp -R "$build/res" "$port/$name/res"
mkdir "$port/$name/libs.aarch64" "$port/$name/assets" "$port/$name/licenses"
cp "$shim" "$port/$name/libs.aarch64/libSDL3.so.0"
printf 'Copy your own Twilight Princess GameCube or Wii disc image here: .iso, .gcm or .rvz.\n' \
    > "$port/$name/assets/README.txt"

aurora="$root/extern/aurora"
version=$(git -C "$root" describe --tags --always --dirty)
case "$profile" in
    pgo) build_kind="PGO" ;;
    instrumented) build_kind="instrumented for PGO training" ;;
    *) build_kind="no PGO" ;;
esac
# The launcher prints this, so a log names the package even when the game never ran.
echo "$version (Aurora $(git -C "$aurora" rev-parse --short=7 HEAD), Starlet $(git -C "$aurora/extern/starlet" rev-parse --short=7 HEAD), sbc-port-overlay $(git -C "$aurora/extern/sbc-port-overlay" rev-parse --short=7 HEAD), $build_kind)" \
    > "$port/$name/VERSION"

licenses="$port/$name/licenses"
deps="$build/_deps"
cp "$root/LICENSE.md" "$licenses/LICENSE.dusklight.md"
cp "$aurora/LICENSE" "$licenses/LICENSE.aurora.txt"
cp "$root/extern/borealis/LICENSE" "$licenses/LICENSE.borealis.txt"
cp "$aurora/extern/starlet/LICENSE" "$licenses/LICENSE.starlet.txt"
cp "$aurora/extern/sbc-port-overlay/LICENSE" "$licenses/LICENSE.sbc-port-overlay.txt"
cp "$aurora/extern/sbc-port-overlay/vendor/spleen/LICENSE" "$licenses/LICENSE.spleen.txt"
cp "$deps/dawn-src/LICENSE" "$licenses/LICENSE.dawn.txt"
cp "$deps/dawn-src/third_party/abseil-cpp/LICENSE" "$licenses/LICENSE.abseil.txt"
cat "$deps/aurora_nod-src/LICENSE-MIT" "$deps/aurora_nod-src/LICENSE-APACHE" > "$licenses/LICENSE.nod.txt"
cp "$deps/cxxopts-src/LICENSE" "$licenses/LICENSE.cxxopts.txt"
cp "$deps/fmt-src/LICENSE" "$licenses/LICENSE.fmt.txt"
cp "$deps/funchook-src/LICENSE" "$licenses/LICENSE.funchook.txt"
cp "$deps/funchook-build/capstone-src/LICENSE.TXT" "$licenses/LICENSE.capstone.txt"
cp "$deps/imgui-src/LICENSE.txt" "$licenses/LICENSE.imgui.txt"
cp "$deps/miniz-src/LICENSE" "$licenses/LICENSE.miniz.txt"
cp "$deps/nlohmann_json-src/LICENSE.MIT" "$licenses/LICENSE.nlohmann_json.txt"
cp "$deps/picosha2-src/LICENSE" "$licenses/LICENSE.picosha2.txt"
cp "$deps/rmlui-src/LICENSE.txt" "$licenses/LICENSE.rmlui.txt"
cp "$deps/tracy-src/LICENSE" "$licenses/LICENSE.tracy.txt"
cp "$deps/xxhash-src/LICENSE" "$licenses/LICENSE.xxhash.txt"
cp "$deps/zstd-src/LICENSE" "$licenses/LICENSE.zstd.txt"
cp "$here/licenses/LICENSE.SDL.txt" "$here/licenses/LICENSE.libc++.txt" "$licenses/"
cp "$here/licenses/NOTICE.txt" "$licenses/"

for image in cover.png screenshot.png; do
    if [ -n "${CATALOGUE_DIR:-}" ] && [ -f "$CATALOGUE_DIR/$image" ]; then
        cp "$CATALOGUE_DIR/$image" "$port/$name/"
    else
        echo "note: no $image; the package has no catalogue image" >&2
    fi
done

# PortMaster's release zips keep the launcher at the root and the catalogue files in the port
# folder, with the README renamed after the port.
zip_root="$stage/zip"
mkdir "$zip_root"
cp "$port/$launcher" "$zip_root/"
cp -R "$port/$name" "$zip_root/$name"
cp "$port/port.json" "$port/gameinfo.xml" "$zip_root/$name/"
cp "$port/README.md" "$zip_root/$name/$name.md"
(cd "$zip_root" && COPYFILE_DISABLE=1 zip -qrX9 "$out/$name.zip" "$launcher" "$name")
echo "$port"
echo "$out/$name.zip"
