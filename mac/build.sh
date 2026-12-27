#!/bin/bash
# Build LearnovaAirPlay.app (Apple Silicon + Intel Universal)
set -euo pipefail
cd "$(dirname "$0")"
APP="dist/LearnovaAirPlay.app"
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

python3 CFairPlay/generate.py
for arch in arm64 x86_64; do
    echo "Building $arch ..."
    clang -O2 -fwrapv -target "$arch-apple-macos13.0" -c CFairPlay/fairplay.c -o "$BUILD/fairplay-$arch.o"
    swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" -module-name LearnovaAirPlay -I CFairPlay \
        Sources/*.swift "$BUILD/fairplay-$arch.o" -o "$BUILD/app-$arch"
done

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
lipo -create "$BUILD/app-arm64" "$BUILD/app-x86_64" -output "$APP/Contents/MacOS/LearnovaAirPlay"
cp Info.plist "$APP/Contents/Info.plist"

mkdir "$BUILD/AppIcon.iconset"
for s in 16 32 128 256 512; do
    sips -z $s $s ../Assets/app.png --out "$BUILD/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
    [ $s -eq 512 ] || sips -z $((s * 2)) $((s * 2)) ../Assets/app.png --out "$BUILD/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$BUILD/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"

if [ -n "${SIGN_ID:-}" ]; then
    codesign --force --options runtime --timestamp --sign "$SIGN_ID" "$APP"
else
    codesign --force --sign - "$APP"
fi
codesign --verify --strict "$APP"

rm -f dist/LearnovaAirPlay-macOS.zip
(cd dist && ditto -c -k --sequesterRsrc --keepParent "LearnovaAirPlay.app" "LearnovaAirPlay-macOS.zip")
echo "Done: $PWD/dist/LearnovaAirPlay-macOS.zip"
