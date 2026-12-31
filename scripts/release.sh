#!/bin/bash
# Builds UVCMate and packages it as a DMG. Run from the project folder: ./scripts/release.sh
#   Free (not notarized):  ./scripts/release.sh
#   Notarized:             SIGN_ID="Developer ID Application: Name (TEAMID)" ./scripts/release.sh
set -euo pipefail

[ -d UVCMate.xcodeproj ] || { echo "Run this from the UVCMate project folder"; exit 1; }
SIGN_ID="${SIGN_ID:-}"
NOTARY_PROFILE="${NOTARY_PROFILE:-uvcmate}"
WORK="$(mktemp -d /tmp/uvcmate.XXXXXX)"
OUT="$PWD/dist"
mkdir -p "$OUT"

if [ -n "$SIGN_ID" ]; then
    TEAM="$(echo "$SIGN_ID" | sed -E 's/.*\(([A-Z0-9]+)\)$/\1/')"
    SIGNING=(CODE_SIGN_IDENTITY="$SIGN_ID" DEVELOPMENT_TEAM="$TEAM" ENABLE_HARDENED_RUNTIME=YES
             OTHER_CODE_SIGN_FLAGS=--timestamp CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO)
else
    # Ad hoc signature: holds no name or email. The hardened runtime would block the UVC framework.
    SIGNING=(CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= ENABLE_HARDENED_RUNTIME=NO)
fi

# Build a copy outside the home folder, so no username ends up in the app
rsync -a --exclude .git --exclude dist --exclude .DS_Store --exclude xcuserdata ./ "$WORK/src/"

xcodebuild -project "$WORK/src/UVCMate.xcodeproj" -scheme UVCMate -configuration Release \
    -destination 'generic/platform=macOS' -derivedDataPath "$WORK/build" \
    ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO CODE_SIGN_STYLE=Manual "${SIGNING[@]}" \
    ENABLE_DEBUG_DYLIB=NO CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
    DEPLOYMENT_POSTPROCESSING=YES STRIP_INSTALLED_PRODUCT=YES \
    OTHER_SWIFT_FLAGS="\$(inherited) -file-prefix-map $PWD=." \
    clean build > "$OUT/build.log" 2>&1 || { grep -E "error:" "$OUT/build.log" | head -20; exit 1; }

APP="$WORK/build/Build/Products/Release/UVCMate.app"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
# Remove debugging symbols, which hold source paths, then sign again from the inside out
strip -S "$APP/Contents/Frameworks/UVC.framework/Versions/A/UVC" "$APP/Contents/MacOS/UVCMate"
codesign --force --sign "${SIGN_ID:--}" --preserve-metadata=entitlements,flags \
    ${SIGN_ID:+--timestamp} "$APP/Contents/Frameworks/UVC.framework"
codesign --force --sign "${SIGN_ID:--}" --preserve-metadata=entitlements,flags \
    ${SIGN_ID:+--timestamp} "$APP"
codesign --verify --deep --strict "$APP"

# Refuse to package a test build or one that reveals the home folder
fail() { echo "Not packaged: $1"; exit 1; }
[ -z "$(find "$APP" -name '*.debug.dylib')" ] || fail "this is a debug build"
! grep -rqa "$HOME" "$APP" || fail "the app contains $HOME"
if codesign -d --entitlements - "$APP" 2>/dev/null | grep -q get-task-allow; then fail "debugging is allowed"; fi

mkdir "$WORK/dmg"
ditto "$APP" "$WORK/dmg/UVCMate.app"
ln -s /Applications "$WORK/dmg/Applications"
cp LICENSE "$WORK/dmg/LICENSE.txt"
DMG="$OUT/UVCMate-$VERSION.dmg"
hdiutil create -volname "UVCMate $VERSION" -srcfolder "$WORK/dmg" -ov -format UDZO "$DMG" > /dev/null

if [ -n "$SIGN_ID" ]; then
    codesign --sign "$SIGN_ID" --timestamp "$DMG"
    xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait | tee "$OUT/notary.log"
    grep -q "status: Accepted" "$OUT/notary.log" || { echo "Notarization failed"; exit 1; }
    xcrun stapler staple "$DMG"
fi

(cd "$OUT" && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256")
rm -rf "$WORK"
echo "Done: $DMG"
