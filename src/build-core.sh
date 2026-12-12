#!/bin/sh
# Builds the RACE libretro core (patched, see patches/race-q2.patch) into one static archive the
# player links: build-core.sh OUT.a
#   RACE      the patched libretro/RACE checkout
#   CORE_CC   the compiler and its target flags (default: the Q2's, needs SYSROOT)
#   AR        llvm-ar by default
# RACE is the Neo Geo Pocket emulator written for handhelds (GP2X, PSP): a TLCS-900H interpreter
# and the portable C Z80 (CZ80; DrZ80 is ARM assembly). It is built for speed: -O3 for MIPS32r2,
# no frame pointer, no stack protector, sections apart so the link keeps only what is called. The
# libretro-common file and string helpers it uses are built in: the player links nothing else of
# libretro-common.
set -eu
: "${RACE:?Set RACE to the patched RACE checkout}"
out=$(realpath -m "${1:-race.a}")
if [ -z "${CORE_CC:-}" ]; then
    : "${SYSROOT:?Set SYSROOT to the Q2 sysroot, or CORE_CC to another compiler}"
    CORE_CC="clang --target=mipsel-linux-gnu --sysroot=$SYSROOT -isystem $SYSROOT/usr/include/mipsel-linux-gnu -march=mips32r2 -mabi=32 -mfp64 -mnan=2008 -mabs=2008"
fi
AR=${AR:-llvm-ar}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
c=$RACE
sources="tlcs900h.c graphics.c main.c flash.c libretro/libretro.c libretro/log.c race-memory.c
 ngpBios.c state.c sound.c neopopsound.c neopop_blip.c deps/blip/Blip_Buffer.c cz80.c cz80_support.c
 libretro-common/compat/compat_posix_string.c libretro-common/compat/compat_strcasestr.c
 libretro-common/compat/compat_strl.c libretro-common/compat/fopen_utf8.c
 libretro-common/encodings/encoding_utf.c libretro-common/file/file_path.c
 libretro-common/file/file_path_io.c libretro-common/streams/file_stream.c
 libretro-common/streams/file_stream_transforms.c libretro-common/string/stdstring.c
 libretro-common/time/rtime.c libretro-common/vfs/vfs_implementation.c"
pids=""
for s in $sources; do
    o="$tmp/$(echo "$s" | tr / _ | sed 's/\.c$/.o/')"
    # shellcheck disable=SC2086
    $CORE_CC -D__LIBRETRO__ -DCZ80 -D_MAX_PATH=2048 -DQ2_RACE -D_GNU_SOURCE -I"$c" -I"$c/libretro" \
        -I"$c/deps/blip" -I"$c/libretro-common/include" -O3 -fomit-frame-pointer -fno-stack-protector \
        -ffunction-sections -fdata-sections -fno-strict-aliasing -w -c "$c/$s" -o "$o" &
    pids="$pids $!"
done
for p in $pids; do wait "$p"; done
rm -f "$out"
$AR rcs "$out" "$tmp"/*.o
echo "built $out"
