#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
xcodebuild -project MacNewFile.xcodeproj -scheme MacNewFile -configuration Release   -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES DEVELOPMENT_TEAM= build
codesign --verify --deep --strict build/Build/Products/Release/Newly.app
mkdir -p build/release
ditto -c -k --keepParent build/Build/Products/Release/Newly.app build/release/Newly-3.2.4-macOS.zip
