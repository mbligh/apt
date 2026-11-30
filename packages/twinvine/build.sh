#!/bin/sh
# Preview builder, run in a Debian 13 / Python 3.13 build container.
# Never run the upstream installer. No package installation scripts.
set -eu
umask 022
cd "$(dirname "$0")/../.."
test "$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')" = 3.13
test "$(dpkg --print-architecture)" = amd64
test "$(id -u)" != 0
. packages/twinvine/version
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
git init -q "$tmp/source"
git -C "$tmp/source" fetch --depth 1 https://github.com/vinefeeder/TwinVine.git "$SOURCE_COMMIT"
git -C "$tmp/source" checkout -q --detach FETCH_HEAD
test "$(git -C "$tmp/source" rev-parse HEAD)" = "$SOURCE_COMMIT"
export SOURCE_DATE_EPOCH=$(git -C "$tmp/source" show -s --format=%ct HEAD)
python3 packages/twinvine/prepare-source "$tmp/source"
mkdir -p "$tmp/wheels" dist
# Upstream has no committed lock. This first-stage build is intentionally
# NOT publishable. Capture exact wheel digests for review and future locking.
python3 -m pip --disable-pip-version-check wheel \
    --wheel-dir "$tmp/wheels" "$tmp/source/packages/envied"
(cd "$tmp/wheels" && sha256sum -- *.whl) > dist/twinvine-wheel-sha256.txt
pkg="$tmp/pkg"
lib="$pkg/usr/lib/twinvine"
doc="$pkg/usr/share/doc/twinvine"
mkdir -p "$lib" "$doc" "$pkg/usr/bin" "$pkg/DEBIAN"
python3 -m pip --disable-pip-version-check install \
    --no-index --no-deps --no-compile --target "$lib" "$tmp/wheels/"*.whl
# Only the package's own launcher is exposed; never expose generated pip scripts.
rm -rf "$lib/bin"
find "$lib" -type d -name __pycache__ -prune -exec rm -rf {} +
install -m 644 "$tmp/source/LICENSE" "$doc/LICENSE.upstream"
install -m 644 packages/twinvine/README.md "$doc/README.Debian"
install -m 644 dist/twinvine-wheel-sha256.txt "$doc/wheel-sha256.txt"
install -m 755 packages/twinvine/envied "$pkg/usr/bin/envied"
cat > "$pkg/DEBIAN/control" <<EOF
Package: twinvine
Version: $VERSION
Section: video
Priority: optional
Architecture: amd64
Maintainer: mbligh <noreply@github.com>
Depends: python3 (>= 3.13), python3 (<< 3.14), ca-certificates, ffmpeg, mkvtoolnix, libmediainfo0v5, libstdc++6, libgcc-s1
Description: TwinVine Envied command-line framework (development preview)
 Private Python module tree using Debian's interpreter. No virtualenv,
 runtime package manager, remote service cloning or bundled service binaries.
 Service plugins and graphical frontend are not included in this preview.
EOF
find "$pkg" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
dpkg-deb --build --root-owner-group "$pkg" "dist/twinvine_${VERSION}_amd64.deb"
