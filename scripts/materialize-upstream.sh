#!/bin/sh
set -eu

DEST=${1:-"$PWD"}
REPO_URL=https://github.com/nullmoth/nvidia-macos-driver.git
PIN=9b26f2568be635f99f492371d9d409112d43a1a7
NAME=nvidia-macos-driver
TARGET="$DEST/$NAME"
OVERLAY=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

if [ -e "$TARGET" ]; then
  echo "Refusing to overwrite existing path: $TARGET" >&2
  exit 2
fi
mkdir -p "$DEST"
git clone --no-checkout "$REPO_URL" "$TARGET"
git -C "$TARGET" fetch --depth 1 origin "$PIN"
git -C "$TARGET" checkout --detach "$PIN"
ACTUAL=$(git -C "$TARGET" rev-parse HEAD)
[ "$ACTUAL" = "$PIN" ] || { echo "Pinned SHA mismatch: $ACTUAL" >&2; exit 3; }
mkdir -p "$TARGET/RTX3060-DELIVERY-KIT"
cp -R "$OVERLAY"/. "$TARGET/RTX3060-DELIVERY-KIT/"
printf 'Materialized %s at %s\n' "$TARGET" "$ACTUAL"
printf 'This is source materialization only; no macOS kext build or hardware test was run.\n'
