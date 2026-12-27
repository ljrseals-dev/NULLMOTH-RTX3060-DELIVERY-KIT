#!/bin/sh
set -eu
ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"
find . -type f ! -path "./.git/*" ! -path "./NvmCal/.build/*" ! -name SHA256SUMS ! -name "NvmCal-delivery-kit.zip*" -print0 | sort -z | xargs -0 shasum -a 256 > SHA256SUMS
rm -f NvmCal-delivery-kit.zip NvmCal-delivery-kit.zip.sha256 NvmCal.app.zip NvmCal.app.zip.sha256
zip -X -r NvmCal-delivery-kit.zip . -x "./.git/*" "./NvmCal/.build/*" "./NvmCal-delivery-kit.zip*" "./NvmCal.app.zip*"
shasum -a 256 NvmCal-delivery-kit.zip > NvmCal-delivery-kit.zip.sha256
if [ -d NvmCal/.build/NvmCal.app ]; then
  ditto -c -k --sequesterRsrc --keepParent NvmCal/.build/NvmCal.app NvmCal.app.zip
  shasum -a 256 NvmCal.app.zip > NvmCal.app.zip.sha256
fi
printf 'Created full repository ZIP, SHA-256 manifest, and app bundle archive when available.\n'
