#!/bin/bash
# Usage: appimage.sh  (run after build.sh: wraps dist/photosheet-v<ver> into an AppImage)
set -euo pipefail
version=$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+' src/__init__.py | head -1)
exe="photosheet-v$version"

appdir=$(mktemp -d)/photosheet.AppDir
mkdir -p "$appdir/usr/bin"
cp "dist/$exe" "$appdir/usr/bin/photosheet"
cp src/icons/photosheet.png "$appdir/photosheet.png"
cat > "$appdir/photosheet.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=PhotoSheet
Exec=photosheet %f
Icon=photosheet
StartupWMClass=photosheet
MimeType=application/x-photosheet-preset;
Categories=Graphics;Photography;
Comment=Print many photos per sheet, with ICC colour management
DESKTOP
printf '#!/bin/sh\nexec "$(dirname "$(readlink -f "$0")")/usr/bin/photosheet" "$@"\n' > "$appdir/AppRun"
chmod +x "$appdir/AppRun"

curl -fsSL https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage -o appimagetool
chmod +x appimagetool
# --appimage-extract-and-run: CI runners have no FUSE
ARCH=x86_64 ./appimagetool --appimage-extract-and-run -u "gh-releases-zsync|javadr|PhotoSheet|latest|photosheet-v*-x86_64.AppImage.zsync" "$appdir" "dist/$exe-x86_64.AppImage"
rm -f appimagetool
