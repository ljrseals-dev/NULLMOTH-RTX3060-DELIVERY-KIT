#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
find . -type f ! -path "./.build/*" ! -name SHA256SUMS -print0 | sort -z | xargs -0 shasum -a 256 > SHA256SUMS
rm -f ../NvmCal-source.zip ../NvmCal-source.zip.sha256
zip -X -r ../NvmCal-source.zip . -x "./.build/*"
shasum -a 256 ../NvmCal-source.zip > ../NvmCal-source.zip.sha256
printf 'Created ../NvmCal-source.zip and SHA-256 manifest.\n'
