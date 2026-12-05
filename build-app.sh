#!/bin/sh
# Builds Curtain.app (release) in the project directory.
set -e
cd "$(dirname "$0")"

# Hash the contents (and paths) of Icon/ and Sources/. Only when that hash
# differs from VERSION_HASH is the patch number in VERSION bumped
# (1.0.4 -> 1.0.5) and the new hash stored.
HASH=$(find Icon Sources -type f ! -name .DS_Store | LC_ALL=C sort \
    | while IFS= read -r f; do shasum -a 256 "$f"; done \
    | shasum -a 256 | cut -d' ' -f1)
if [ "$HASH" != "$(cat VERSION_HASH 2>/dev/null)" ]; then
    VERSION=$(awk -F. '{ printf "%d.%d.%d", $1, $2, $3 + 1 }' VERSION)
    echo "$VERSION" > VERSION
    echo "$HASH" > VERSION_HASH
else
    VERSION=$(cat VERSION)
fi

swift build -c release
APP=Curtain.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/Curtain "$APP/Contents/MacOS/Curtain"
cp Icon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>Curtain</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleIdentifier</key><string>de.moritzpetersen.curtain</string>
    <key>CFBundleName</key><string>Curtain</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>$VERSION</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "$APP"
echo "Built $(pwd)/$APP (version $VERSION)"
