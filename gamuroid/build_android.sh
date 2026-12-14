#!/bin/bash
# Builds libblastem_libretro_android.so for Android arm64-v8a, the way the Gamuroid app ships it.
#
# Usage: bash gamuroid/build_android.sh [OUT_DIR]        (OUT_DIR defaults to ./out)
# Env:   ANDROID_NDK_HOME  Android NDK, r27 (27.0.12077973) is what the released binaries are built with
#
# Writes OUT_DIR/libblastem_libretro_android.so (stripped) and the same name + .<BuildId>.unstripped. Takes about
# 5 minutes: the 68000 core is one generated file of two million lines. Z80_DISPATCH=goto, the default, makes NDK clang
# spend more than 20 minutes on the Z80 core, and LTO moves that into the link: hence call and NOLTO.
set -euo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$SRC/out}"
mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
NDK="${ANDROID_NDK_HOME:-$HOME/Library/Android/sdk/ndk/27.0.12077973}"
NAME=libblastem_libretro_android.so
[ -x "$NDK/ndk-build" ] || { echo "ERROR: NDK not found at $NDK (set ANDROID_NDK_HOME)" >&2; exit 1; }
BIN="$(ls -d "$NDK"/toolchains/llvm/prebuilt/*/bin | head -1)"

# The makefile generates C files next to the sources, so build a copy.
export PYTHONHASHSEED=0    # the generator iterates over sets: this keeps its output, and so the binary, the same
rm -rf "$OUT/src"; mkdir -p "$OUT/src"
tar -C "$SRC" --exclude ./out --exclude ./.git -cf - . | tar -C "$OUT/src" -xf -

# android24 is the app's minSdk; max-page-size gives the 16 KB alignment Google Play requires.
make -C "$OUT/src" -f Makefile.libretro platform=android-arm64 ANDROID_NDK_LLVM="$(dirname "$BIN")" ANDROID_API=24 \
  Z80_DISPATCH=call NOLTO=1 \
  CC="$BIN/aarch64-linux-android24-clang -Wl,-z,max-page-size=16384 -Wl,--build-id=sha1 -Wno-unused-command-line-argument" \
  -j"$(sysctl -n hw.ncpu 2>/dev/null || nproc)"

UNSTRIPPED="$OUT/src/blastem_libretro_android.so"
"$BIN/llvm-strip" --strip-all -o "$OUT/$NAME" "$UNSTRIPPED"

# Check the artifact, not the build log.
NOTES="$("$BIN/llvm-readelf" -n "$UNSTRIPPED")"
ID="$(sed -n 's/.*Build ID: //p' <<<"$NOTES" | head -1)"
[ -n "$ID" ] || { echo "ERROR: no BuildId" >&2; exit 1; }
LOADS="$("$BIN/llvm-readelf" -lW "$OUT/$NAME" | grep ' LOAD ')"
if grep -qv '0x4000$' <<<"$LOADS"; then echo "ERROR: a LOAD segment is not 16 KB aligned" >&2; exit 1; fi
SYMS="$("$BIN/llvm-readelf" --dyn-syms "$OUT/$NAME")"
grep -q ' retro_load_game$' <<<"$SYMS" || { echo "ERROR: the libretro API is not exported" >&2; exit 1; }
cp "$UNSTRIPPED" "$OUT/$NAME.$ID.unstripped"
echo "BuildId $ID"
echo "Built   $OUT/$NAME"
