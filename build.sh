#!/bin/bash
# Builds "Uni Task Schedule.app" and puts it in the Applications folder in your home folder.
# Run it again any time you get a new index.html: your data is stored separately and is kept.
set -e
cd "$(dirname "$0")"

NAME="Uni Task Schedule"
DEST_DIR="$HOME/Applications"
APP="$DEST_DIR/$NAME.app"
BUILD="build/$NAME.app"

if ! command -v swiftc >/dev/null 2>&1; then
  echo "Apple's command line tools are needed to build the app."
  echo "A window will open to install them. When it has finished, run this script again."
  xcode-select --install || true
  exit 1
fi

echo "Building…"
rm -rf build
mkdir -p "$BUILD/Contents/MacOS" "$BUILD/Contents/Resources"
swiftc -O main.swift -o "$BUILD/Contents/MacOS/UniTaskSchedule" -framework Cocoa -framework WebKit
cp Info.plist "$BUILD/Contents/Info.plist"
cp index.html "$BUILD/Contents/Resources/index.html"
cp -R fonts "$BUILD/Contents/Resources/fonts"

echo "Making the icon…"
ICONSET="build/AppIcon.iconset"
mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s icon-1024.png --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  d=$((s * 2))
  sips -z $d $d icon-1024.png --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$BUILD/Contents/Resources/AppIcon.icns"

echo "Installing to $APP…"
mkdir -p "$DEST_DIR"
rm -rf "$APP"
cp -R "$BUILD" "$APP"
xattr -cr "$APP" 2>/dev/null || true
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
touch "$APP"

echo "Done. Opening $NAME…"
open "$APP"
