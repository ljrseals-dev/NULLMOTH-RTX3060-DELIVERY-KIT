#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
swift build -c release --product NvmCalApp
APP="$PWD/.build/NvmCal.app"
mkdir -p "$APP/Contents/MacOS"
cp "$PWD/.build/release/NvmCalApp" "$APP/Contents/MacOS/NvmCalApp"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>NvmCalApp</string>
<key>CFBundleIdentifier</key><string>com.ljrseals.nvmcal</string>
<key>CFBundleName</key><string>NvmCal</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
plutil -lint "$APP/Contents/Info.plist"
codesign --force --deep --sign - "$APP"
