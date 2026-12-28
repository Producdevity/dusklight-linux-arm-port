#!/bin/bash
# build.sh [--bench] [--pgo-generate | --pgo-use FILE.profdata] BUILD_NAME
# --bench adds the A/B bench tools; never for release. JOBS (default 5) limits parallel jobs.
set -euo pipefail

SDL_REPO=https://github.com/bmdhacks/SDL.git
SDL_COMMIT=6057d79ba
IMAGE=dusklight-portmaster:bullseye

profile=(-DDUSK_PROFILE_GENERATE=OFF -DDUSK_PROFILE_USE=)
bench=OFF
while [ $# -gt 0 ]; do
    case "$1" in
        --bench)
            bench=ON
            shift
            ;;
        --pgo-generate)
            profile=(-DDUSK_PROFILE_GENERATE=ON -DDUSK_PROFILE_USE=)
            shift
            ;;
        --pgo-use)
            [ -f "${2:-}" ] || {
                echo "--pgo-use needs a .profdata file" >&2
                exit 2
            }
            mkdir -p "$(dirname "$0")/../../build"
            # Ninja ignores the profile's content; a new path forces the rebuild.
            profdata=pgo-$(shasum -a 256 "$2" | cut -c1-12).profdata
            cp "$2" "$(dirname "$0")/../../build/$profdata"
            profile=(-DDUSK_PROFILE_GENERATE=OFF "-DDUSK_PROFILE_USE=/work/REPO/build/$profdata")
            shift 2
            ;;
        *) break ;;
    esac
done
name=${1:?usage: build.sh [--bench] [--pgo-generate | --pgo-use FILE.profdata] BUILD_NAME}
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
repo=$(basename "$root")
parent=$(dirname "$root")
profile=("${profile[@]//REPO/$repo}")

docker build -q -t "$IMAGE" "$here" > /dev/null
# Submodule worktrees record absolute host paths, which git describe reads.
run() {
    docker run --rm -v "$parent:/work" -v "$parent:$parent" -w "/work/$repo" -e CARGO_HOME="/work/$repo/build/cargo-home" \
        "$IMAGE" bash -euo pipefail -c "$1"
}
if [ ! -f "$root/build/sdl3-install/lib/libSDL3.so.0" ]; then
    run "rm -rf build/sdl3-src build/sdl3-build && git clone -q --filter=blob:none $SDL_REPO build/sdl3-src \
      && git -C build/sdl3-src checkout -q $SDL_COMMIT \
      && cmake -S build/sdl3-src -B build/sdl3-build -G Ninja -DCMAKE_BUILD_TYPE=Release \
           -DCMAKE_INSTALL_PREFIX=/work/$repo/build/sdl3-install \
           -DSDL_SDL2_BACKEND=ON -DSDL_GPU=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF -DSDL_VULKAN=OFF \
           -DSDL_PIPEWIRE=OFF -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=OFF -DSDL_JACK=OFF -DSDL_SNDIO=OFF -DSDL_IBUS=OFF \
           -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF -DSDL_STATIC=OFF -DSDL_SHARED=ON >/dev/null \
      && cmake --build build/sdl3-build && cmake --install build/sdl3-build >/dev/null"
fi
# Starlet draws; Dawn is linked but never initialised.
llvm_lib=/usr/lib/llvm-19/lib
run "cmake -S . -B build/$name -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DBUILD_SHARED_LIBS=OFF \
       -DDUSK_ENABLE_CODE_MODS=ON -DDUSK_NINTENDO_FACE_BUTTONS=ON -DCMAKE_C_COMPILER=clang-19 -DCMAKE_CXX_COMPILER=clang++-19 \
       -DCMAKE_CXX_FLAGS='-stdlib=libc++ -fexperimental-library' -DCMAKE_EXE_LINKER_FLAGS=-nostdlib++ \
       -DCMAKE_CXX_STANDARD_LIBRARIES='$llvm_lib/libc++.a $llvm_lib/libc++experimental.a $llvm_lib/libc++abi.a' \
       -DCMAKE_LINKER_TYPE=LLD -DAURORA_SDL3_PROVIDER=system -DCMAKE_PREFIX_PATH=/work/$repo/build/sdl3-install \
       -DAURORA_DAWN_PROVIDER=vendor -DAURORA_DAWN_LINKAGE=static -DDAWN_ENABLE_VULKAN=OFF \
       -DDAWN_ENABLE_DESKTOP_GL=OFF -DDAWN_ENABLE_OPENGLES=OFF -DDAWN_ENABLE_NULL=ON -DDAWN_USE_X11=OFF \
       -DBOREALIS_HTTP_BACKEND=none \
       -DAURORA_STARLET_DIR=/work/$repo/extern/aurora/extern/starlet \
       -DSTARLET_OVERLAY_DIR=/work/$repo/extern/aurora/extern/sbc-port-overlay \
       -DAURORA_STARLET_BENCH=$bench \
       ${profile[*]} >/dev/null \
     && cmake --build build/$name --target dusklight-ship --parallel ${JOBS:-5}"
run "readelf -lW build/$name/dusklight.ship | awk '/PHDR/ { exit \$2 != \$3 }'" ||
    {
        echo "dusklight.ship: PT_PHDR offset differs from its address" >&2
        exit 1
    }
echo "$root/build/$name/dusklight.ship"
