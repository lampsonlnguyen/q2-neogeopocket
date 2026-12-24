# q2-neogeopocket

A Neo Geo Pocket and Neo Geo Pocket Color emulator for the Shanling Q2 running
[Q2 Pod](https://github.com/DiamondBond/q2-pod). It appears as **Neo Geo Pocket** in
**Library → Games**.

The emulator is [RACE](https://github.com/libretro/RACE) (GPLv2), linked in as a static libretro
core. RACE was written for handhelds (GP2X, PSP), and it is several times faster than the
NeoPop/Mednafen line, which matters on the Q2's X2000. The frontend is PokeMini's, which comes from
[Pocket Boy](https://github.com/lampsonlnguyen/q2-boy) and uses the same look as q2-n64. That
covers Cover Flow, the emulator menu, save states, touch overlays, Bluetooth controllers through
Devices, Q2 Music and Now Playing.

> **Status: beta, not yet run on a physical Q2.** It passes the full smoke test on a PC with
> homebrew games, and CI runs the same test on the MIPS build under QEMU. CI also checks the
> panel under QEMU: Cover Flow, the insert, then the game drawn, with every pixel the player
> shows opaque (the Q2's display controller shows a pixel whose top byte is 0 as black).

The archive includes no ROMs and no BIOS. RACE emulates the BIOS itself, so none is needed.

## Install on the Q2

**From EmuHub:** scroll to the Neo Geo Pocket in EmuHub's row and press Centre, then GET. EmuHub
lists it as Experimental until it has been tested on a Q2.

**By hand:**

1. Download `q2-neogeopocket.zip` from
   [Releases](https://github.com/lampsonlnguyen/q2-neogeopocket/releases). Extract it and copy the
   hidden `.neogeopocket` folder to the root of the SD card.
2. Open **Library → Games → Neo Geo Pocket** once to create its folders.
3. Copy your ROMs (`.ngp`, `.ngc`, `.ngpc` or `.npc`) to `.emuhub/ROMs/ngp`. Cover art goes beside
   each ROM with the same name, as `.png`, `.jpg` or `.jpeg`.

| What | Where on the card |
| --- | --- |
| ROMs and covers | `.emuhub/ROMs/ngp` |
| In-game saves (the cartridge's flash) | `.emuhub/q2-neogeopocket/Saves/ngp/<game>.ngf` |
| Save states (10 slots) | `.emuhub/q2-neogeopocket/Saves/ngp/<game>.ngc.stateNN` |
| Settings and log | `.emuhub/q2-neogeopocket` |

The layout follows EmuHub's shared library: `.emuhub/ROMs/<system>` for games, and
`.emuhub/<emulator>` for each emulator's data.

## Controls

| Neo Geo Pocket | Q2 buttons | Touch | Controller |
| --- | --- | --- | --- |
| Stick | Return (Up), Play/Pause (Down), Previous (Left), Next (Right) | optional D-pad overlays | D-pad or left stick |
| A | Centre | optional A | A, X or LB |
| B | — | B | B, Y or RB |
| Option | — | Option | Menu or View |
| Emulator menu | — | Menu | right stick press |

The touch buttons are laid out as in Pocket Boy and Arduboy: Menu in from the bottom-left
corner's curve, A and B side by side at the bottom right (round, as on the console), and Option
where Start is, at the bottom centre. The picture fills the panel's height, so they sit over it,
faded. Every Q2 button and
touch overlay can be remapped, moved, resized and faded under **Menu → Display and controls**. Two
spare touch buttons (L and R) can be given any of the console's buttons. Swipe in from the left or
right edge to hide or show the overlays.

## Picture and sound

- **Picture**: Original aspect (336 × 320, the LCD's 160 × 152 at its own shape) is the default.
  Crop to fill, Stretch to fill and Integer Scale (2x, 320 × 304) are also available.
- **Filter**: Sharp Bilinear is the default. Nearest is also available.
- **Game language**: English or Japanese. The Neo Geo Pocket keeps its language in its own
  settings, and games with both read it at start, so a change takes effect at the next start.
- The clock follows the Q2's, so games with a calendar show the date.
- The core runs at 60.25 Hz at 44.1 kHz. Emulation is paced by the sound queue, as Carbon-66's PSX
  Emu paces its emulator, within ±0.5%.

## Cover Flow

The library opens on your games: **NeoGeo Pocket**, **Favorites**, then **Recently Played**. Use
the wheel, swipe sideways, or press Previous/Next to browse. Press Centre or tap the centre cover
to play. Return and Play/Pause switch shelves. Tap the heart to add a favorite. Touch and hold a
game to delete it.

Each game is shown as a Neo Geo Pocket cartridge with its cover as the label. Picking one plays
q2-n64's insert: the cartridge turns round, drops into the top of a silver Neo Geo Pocket Color,
the power light comes on and the screen lights with the game's name. The backdrop follows the Q2
Pod theme. Any press skips it.

## Compatibility

RACE trades some accuracy for speed, and some modern homebrew
behaves differently than on NeoPop/Mednafen: in testing, *Asteroids NEO* stayed on a blank screen
under RACE but runs under Beetle NGP. *Sunset Run*, *Bomberman*, *Pocket Race* and the *Mode 7*
demo run.

## Build

See [docs/BUILD.md](docs/BUILD.md). In short:

```sh
bash tools/fetch-core.sh                              # RACE at the pinned commit, patched
SYSROOT=/path/to/q2-sysroot bash tools/ci-build.sh    # dist/q2-neogeopocket.zip
sh tests/host/build.sh build/host                     # the same player for this PC, for tests
build/host/q2-neogeopocket --smoke game.ngc /tmp/ngp-data
```

GitHub Actions builds every push and runs the smoke test on the PC and under QEMU (MIPS) with a
homebrew game. Releases are made on request: run the workflow by hand on main, or push the tag in
`VERSION`. Physical Q2 testing is done separately.

## Licence

RACE is GPLv2 (`deps/race/license.txt`), and the frontend's own code is GPL-2.0-or-later
(`COPYING`), so the built player is distributed under GPLv2. The Exo 2 font is under the SIL Open
Font License (`fonts/OFL-Exo2.txt`). The release includes the matching source archive.

## Languages

The menus show the language Q2 Pod is set to, in 33 languages. The translations are part of the app; see
[lang/README.md](lang/README.md) to correct one.
