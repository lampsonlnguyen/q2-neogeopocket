#!/usr/bin/env bash
# Fetches RACE (libretro/RACE at the pinned commit) into deps/race and applies the Q2 patch
# (patches/race-q2.patch): bash tools/fetch-core.sh
set -euo pipefail
cd "$(dirname "$0")/.."
RACE_REV=c660d9ab5aafb47aefff90182ca90d319ad9b077   # libretro/RACE, 2026-11-16
if [ ! -d deps/race/.git ]; then
    git init -q deps/race
    git -C deps/race fetch -q --depth 1 https://github.com/libretro/RACE.git "$RACE_REV"
    git -C deps/race checkout -q --detach FETCH_HEAD
    git -C deps/race apply "$PWD/patches/race-q2.patch"
fi
echo "deps/race ready"
