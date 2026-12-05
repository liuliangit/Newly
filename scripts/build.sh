#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tests/validate_pptx.py MacNewFileFinderExtension/Templates/Blank.pptx
xcrun clang -fobjc-arc -framework Cocoa -framework FinderSync -I MacNewFileFinderExtension \
  tests/MonitoringPolicy.m MacNewFileFinderExtension/FinderSync.m -o /tmp/newly-monitoring-policy-test
/tmp/newly-monitoring-policy-test
xcodebuild -project MacNewFile.xcodeproj -scheme MacNewFile -configuration Release   -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES DEVELOPMENT_TEAM= ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO build
codesign --verify --deep --strict build/Build/Products/Release/Newly.app
mkdir -p build/release
ditto -c -k --keepParent build/Build/Products/Release/Newly.app build/release/Newly-3.2.6-macOS.zip
