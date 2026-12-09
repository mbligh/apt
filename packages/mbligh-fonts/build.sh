#!/bin/sh
set -eu
umask 022
cd "$(dirname "$0")"
sha256sum -c SHA256SUMS
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
pkg="$tmp/pkg"
font="$pkg/usr/share/fonts/opentype/mbligh/myfixed.otb"
doc="$pkg/usr/share/doc/mbligh-fonts"
mkdir -p "$pkg/DEBIAN" "$(dirname "$font")" "$doc"
sed 's/^FAMILY_NAME.*/FAMILY_NAME "MyFixed"/' 6x13.bdf > "$tmp/6x13.bdf"
export SOURCE_DATE_EPOCH=1633496612
fonttosfnt -b -c -g 2 -m 2 -o "$font" "$tmp/6x13.bdf"
# fonttosfnt writes the wall clock into the SFNT head table.
# Normalize only the timestamps so immutable package rebuilds match.
python3 - "$font" <<'PYTHON'
import os, sys
from fontTools.ttLib import TTFont
path = sys.argv[1]
font = TTFont(path, recalcTimestamp=False, recalcBBoxes=False)
font["head"].created = font["head"].modified = int(os.environ["SOURCE_DATE_EPOCH"]) + 2082844800
font.save(path, reorderTables=False)
PYTHON
test "$(fc-scan --format '%{family}|%{style}|%{pixelsize}|%{scalable}' "$font")" = 'MyFixed|SemiCondensed|13|False'
python3 verify-glyphs 6x13.bdf "$font"
cat > "$pkg/DEBIAN/control" <<'CONTROL'
Package: mbligh-fonts
Version: 1.1.2-1
Architecture: all
Section: fonts
Priority: optional
Maintainer: mbligh <apt@mbligh.org>
Depends: fontconfig
Description: Classic X11 MyFixed 6x13 bitmap font
 Original X.Org Fixed font wrapped in an OpenType bitmap container,
 with the family renamed to MyFixed for modern GTK applications.
CONTROL
printf '%s\n' 'Public domain font.  Share and enjoy.' > "$doc/copyright"
install -m 644 README.md "$doc/README.Debian"
find "$pkg" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
mkdir -p ../../dist
dpkg-deb --build --root-owner-group "$pkg" ../../dist/mbligh-fonts_1.1.2-1_all.deb
