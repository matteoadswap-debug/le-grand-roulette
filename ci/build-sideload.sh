set -euo pipefail
cd xcode
target=(-project Unity-iPhone.xcodeproj)
if [ -d Unity-iPhone.xcworkspace ]; then
  target=(-workspace Unity-iPhone.xcworkspace)
fi
xcodebuild "${target[@]}" -scheme Unity-iPhone -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath "$CM_BUILD_DIR/derived" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO ENABLE_USER_SCRIPT_SANDBOXING=NO build
app="$CM_BUILD_DIR/derived/Build/Products/Release-iphoneos/LeGrandRoulette.app"
exe="$(/usr/libexec/PlistBuddy -c 'Print CFBundleExecutable' "$app/Info.plist")"
test -x "$app/$exe"
test "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")" = com.PrestigeGames.LeGrandRoulette
mkdir -p "$CM_BUILD_DIR/ipa/Payload" "$CM_BUILD_DIR/out"
ditto "$app" "$CM_BUILD_DIR/ipa/Payload/LeGrandRoulette.app"
ditto -c -k --keepParent "$CM_BUILD_DIR/ipa/Payload" "$CM_BUILD_DIR/out/LeGrandRoulette.ipa"
