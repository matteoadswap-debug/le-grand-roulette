#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -d Builds/iOS/Unity-iPhone.xcodeproj ]; then
  ln -s Builds/iOS xcode
elif [ -d Unity-iPhone.xcodeproj ]; then
  ln -s . xcode
else
  mkdir -p xcode
  zip="$(mktemp -t legrand)"
  trap 'rm -f "$zip"' EXIT
  cat archive/part-* > "$zip"
  if [ -f archive/SHA256 ]; then
    test "$(shasum -a 256 "$zip" | cut -d' ' -f1)" = "$(cat archive/SHA256)"
  fi
  ditto -x -k "$zip" xcode
fi
cd xcode
test -f Unity-iPhone.xcodeproj/project.pbxproj
if [ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleVersion' Info.plist)" = 0 ]; then
  /usr/libexec/PlistBuddy -c 'Set :CFBundleVersion 1' Info.plist
fi
perl -0pi -e 's/--usymtool-path=\\"[A-Za-z]:[^"]*?\\"\\n//g' Unity-iPhone.xcodeproj/project.pbxproj
find . -type f \( -name il2cpp -o -name bee_backend -o -name UnityLinker -o -name clang++ \) -exec chmod +x {} +
if [ -f Podfile ] && grep -Eq '^[[:space:]]*pod[[:space:]]' Podfile; then
  pod install --repo-update
fi
