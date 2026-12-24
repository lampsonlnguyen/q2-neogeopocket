#!/usr/bin/env bash
# The release build, as CI runs it: SYSROOT=... bash tools/ci-build.sh
# Makes dist/q2-neogeopocket.zip (the card folder .neogeopocket) and dist/q2-neogeopocket-source.tar.gz.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${SYSROOT:?Q2 firmware sysroot required}"
export SYSROOT
bash tools/fetch-core.sh
export RACE="$PWD/deps/race"
mkdir -p build
sh src/build-core.sh build/race.a
rm -rf dist
mkdir -p dist
cp -a package/Copy-to-SD/. dist/
CORE="$PWD/build/race.a" sh src/build.sh dist/.neogeopocket/q2-neogeopocket
chmod 755 dist/.neogeopocket/q2-neogeopocket
# The cartridge-insert scene (tools/make-slot-scene.py) and the icons (tools/icon.py).
cp art/slot-ngp.q2s art/icon.png art/icon-40.png dist/.neogeopocket/
# The languages Q2 Pod can be set to (tools/langpack.py).
python3 tools/langpack.py check
mkdir -p dist/.neogeopocket/lang
cp lang/*.q2l dist/.neogeopocket/lang/
mkdir -p dist/.neogeopocket/licenses
cp COPYING dist/.neogeopocket/licenses/Q2-NeoGeoPocket-COPYING
cp deps/race/license.txt dist/.neogeopocket/licenses/RACE-license.txt
cp src/FONT-LICENSE dist/.neogeopocket/licenses/FONT-LICENSE
cp fonts/OFL-Exo2.txt dist/.neogeopocket/licenses/Exo2-OFL.txt
# The exact patched core and the frontend, as the corresponding source.
mkdir -p build/source
git archive HEAD | tar -x -C build/source
mkdir -p build/source/deps/race
tar -C deps/race --exclude=.git -cf - . | tar -xf - -C build/source/deps/race
git -C deps/race rev-parse HEAD > build/source/deps/race/UPSTREAM_COMMIT
tar -czf dist/q2-neogeopocket-source.tar.gz -C build/source .
(cd dist && zip -qrX q2-neogeopocket.zip .neogeopocket)
ls -l dist
