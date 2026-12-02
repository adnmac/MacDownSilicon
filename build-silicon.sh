#!/bin/bash
# Compile MacDown en arm64 natif (Apple Silicon).
set -euo pipefail
cd "$(dirname "$0")"
export LANG=en_US.UTF-8

git submodule update --init
make -C Dependency/peg-markdown-highlight
pod install

xcodebuild -workspace MacDown.xcworkspace -scheme MacDown -configuration Release \
  -derivedDataPath build ARCHS=arm64 ONLY_ACTIVE_ARCH=NO \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO build

echo "OK : build/Build/Products/Release/MacDownSilicon.app"
