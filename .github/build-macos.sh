#!/bin/bash
# Builds PhotoSheet.app and packs it into a DMG into dist/. Needs `pip install . pyinstaller` first (a regular install).
# PyInstaller's one-file mode is deprecated for macOS apps, so this builds a normal .app bundle.
set -euo pipefail

version=$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+' src/__init__.py | head -1)
export CURRENT_VERSION="$version"

pyinstaller --windowed --clean --noupx -i src/icons/photosheet.icns \
	--osx-bundle-identifier io.github.photosheet \
	--collect-data photosheet .github/launcher.py -n PhotoSheet

# Declare .phs so Finder opens it with PhotoSheet (the app handles the file-open event).
plist=dist/PhotoSheet.app/Contents/Info.plist
/usr/libexec/PlistBuddy -c "Add :CFBundleDocumentTypes array" \
	-c "Add :CFBundleDocumentTypes:0 dict" \
	-c "Add :CFBundleDocumentTypes:0:CFBundleTypeName string PhotoSheet preset" \
	-c "Add :CFBundleDocumentTypes:0:CFBundleTypeRole string Editor" \
	-c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions array" \
	-c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions:0 string phs" "$plist"
codesign --force --deep --sign - dist/PhotoSheet.app   # the plist edit invalidates PyInstaller's ad-hoc signature

# A DMG with an Applications shortcut: the user drags the app across. ditto keeps the bundle's symlinks and permissions.
stage=$(mktemp -d)
ditto dist/PhotoSheet.app "$stage/PhotoSheet.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname PhotoSheet -srcfolder "$stage" -ov -format UDZO "dist/photosheet-v$version-macos-$(uname -m).dmg"
rm -rf "$stage"
