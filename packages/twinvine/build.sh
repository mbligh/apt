#!/bin/sh
# Build Envied from source with Debian-managed Python dependencies only.
set -eu
umask 022
cd "$(dirname "$0")/../.."
test "$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')" = 3.13
test "$(dpkg --print-architecture)" = amd64
test "$(id -u)" != 0
. packages/twinvine/version
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p dist
git init -q "$tmp/source"
git -C "$tmp/source" fetch --depth 1 https://github.com/vinefeeder/TwinVine.git "$SOURCE_COMMIT"
git -C "$tmp/source" checkout -q --detach FETCH_HEAD
test "$(git -C "$tmp/source" rev-parse HEAD)" = "$SOURCE_COMMIT"
export SOURCE_DATE_EPOCH=$(git -C "$tmp/source" show -s --format=%ct HEAD)
project="$tmp/source/packages/envied"
# Audit all requirements before building. The report is retained even on failure.
if ! dependencies=$(python3 packages/twinvine/apt-dependencies \
    "$project/pyproject.toml" dist/twinvine-apt-dependencies.tsv); then
    cat dist/twinvine-apt-dependencies.tsv
    exit 1
fi
cat dist/twinvine-apt-dependencies.tsv
python3 packages/twinvine/prepare-source "$tmp/source"
pkg="$tmp/pkg"
lib="$pkg/usr/lib/twinvine"
doc="$pkg/usr/share/doc/twinvine"
mkdir -p "$lib" "$doc" "$pkg/usr/bin" "$pkg/DEBIAN"
cp -a "$project/src/envied" "$lib/"
find "$lib" -type d -name __pycache__ -prune -exec rm -rf {} +
install -m 644 "$tmp/source/LICENSE" "$doc/LICENSE.upstream"
install -m 644 packages/twinvine/README.md "$doc/README.Debian"
install -m 644 "$project/pyproject.toml" "$doc/pyproject.upstream.toml"
install -m 644 dist/twinvine-apt-dependencies.tsv "$doc/apt-dependencies.tsv"
install -m 755 packages/twinvine/envied "$pkg/usr/bin/envied"
cat > "$pkg/DEBIAN/control" <<EOF
Package: twinvine
Version: $VERSION
Section: video
Priority: optional
Architecture: amd64
Maintainer: mbligh <noreply@github.com>
Depends: python3 (>= 3.13), python3 (<< 3.14), ca-certificates, ffmpeg, mkvtoolnix, libmediainfo0v5, $dependencies
Description: TwinVine Envied command-line framework (development preview)
 Uses Debian's interpreter and individually installed APT Python libraries.
 No virtualenv, runtime installer or bundled dependency wheels.
 Service plugins and graphical frontend are not included in this preview.
EOF
find "$pkg" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
dpkg-deb --build --root-owner-group "$pkg" "dist/twinvine_${VERSION}_amd64.deb"
