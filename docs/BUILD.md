# Building

## Tools

LLVM Clang and LLD, Python 3 with Pillow (and NumPy and SciPy for the insert scene), git and zip. To build for the Q2, you
need a sysroot made from the Shanling Q2 firmware: its MIPS glibc 2.28 (o32, FR=1, NaN2008), ALSA
and kernel headers. Pocket Boy, PokeMini and this repo's CI make it with DiamondBond's
`q2-rockbox/tools/shanlingq2/mksysroot.sh` from the pinned Q2 V1.36 firmware. See
`.github/workflows/build.yml` for the exact steps. The loader is `/lib/ld-linux-mipsn8.so.1`.

## The core

`tools/fetch-core.sh` checks out [libretro/RACE](https://github.com/libretro/RACE) at a pinned
commit into `deps/race` and applies `patches/race-q2.patch`, which makes two changes:

- `race_q2_flush_save()` writes the cartridge's flash save (`<game>.ngf`) when the game has written
  flash since the last save. The player calls it every 20 seconds, so an in-game save survives the
  card app being closed or killed.
- Closing a game writes the `.ngf` only when the game has changed it, so games that never save
  leave no empty save file.

`src/build-core.sh OUT.a` compiles the core (the TLCS-900H interpreter, the portable C Z80 `cz80`,
the graphics, sound and flash) and the libretro-common helpers it uses at -O3 into a static
archive. It uses the Q2 target with `SYSROOT`, or another compiler with `CORE_CC`. DrZ80, RACE's
ARM-assembly Z80, is not used.

## The player

```sh
export SYSROOT=/abs/path/to/q2-sysroot
bash tools/ci-build.sh
```

This builds the core, links the player (`src/build.sh`), lays out `dist/.neogeopocket` (the
player, `q2app`, the insert scene, the icons and the licences), and writes `dist/q2-neogeopocket.zip` and the
corresponding source archive `dist/q2-neogeopocket-source.tar.gz`.

## Tests

`tests/host/build.sh` builds the same player for the PC. It uses a fake sound card
(`tests/host/alsa_fake.c`, real-time, so the sound pacing is exercised) and a fake panel to preload
(`tests/host/fbshim.c`).

- `q2-neogeopocket --smoke GAME.ngc DATA_DIR [GAME...]` runs the full check with no panel. It loads
  the game, then checks the video (160 x 152), the sound rate, save states, the Q2's buttons, the
  A/B swap RACE expects, the touch overlays, the controller, the menus, settings persistence,
  remapping, the library toolbar, ROM deletion, fast-forward's video budget and muting. CI runs it
  on the PC and on the MIPS build under `qemu-mipsel -cpu P5600` with a homebrew game.
- `python3 tests/host/play.py BUILD DATA SCRIPT OUT` drives the real player through Q2 Pod's input
  socket from a script and saves the frames it shows as PNGs.

## The insert scene and the icons

```sh
python3 tools/make-slot-scene.py ngp art/render-ngp.gif art/slot-ngp.q2s --preview /tmp/scene
python3 tools/icon.py
```

The scene comes from the insert render (`art/render-ngp.gif`): the console from its frame 0, its
lettering blanked, the cartridge's front from frame 0 and its back from frame 14. The seated
cartridge, the slot, the power light and the screen are measured in `SYSTEMS['ngp']` in the
tool, in frame 0's pixels. The render crops the console's ends at its sides, so the tool rounds
them again (`round`) and turns the floor under its foot into shadow.
