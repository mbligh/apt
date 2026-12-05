#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
recipe="$PWD/packages/open-webui"
. "$recipe/version"
test "$(dpkg --print-architecture)" = amd64
PYTHON=${PYTHON:-/usr/bin/python3}
"$PYTHON" -c 'import sys; assert sys.version_info[:2] == (3,13)'
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
pkg="$tmp/pkg"
mkdir -p "$pkg/DEBIAN" "$pkg/usr/lib/open-webui/app" "$pkg/usr/lib/open-webui/python" \
    "$pkg/usr/bin" "$pkg/usr/lib/systemd/system" "$pkg/etc/open-webui" "$pkg/usr/share/doc/open-webui"
fetch() {
    curl -fLsS --retry 3 "$1" -o "$2"
    printf '%s  %s\n' "$3" "$2" | sha256sum -c -
}
fetch "$WHEEL_URL" "$tmp/open_webui-$VERSION-py3-none-any.whl" "$WHEEL_SHA256"
fetch "$SOURCE_URL" "$tmp/source.tar.gz" "$SOURCE_SHA256"
mkdir "$tmp/source"
tar -xzf "$tmp/source.tar.gz" -C "$tmp/source" --strip-components=1
# Upstream's wheel has the compiled frontend, but its metadata caps Python at
# 3.12. Extract it without invoking pip's version gate; don't rewrite branding
# or metadata. The locked backend and the installed service must pass 3.13 tests.
unzip -q "$tmp/open_webui-$VERSION-py3-none-any.whl" -d "$pkg/usr/lib/open-webui/app"
test -s "$pkg/usr/lib/open-webui/app/open_webui/frontend/index.html"
test -s "$pkg/usr/lib/open-webui/app/open_webui-$VERSION.dist-info/METADATA"
# uv is a build tool only. No venv, installer, or dependency resolution on
# installed hosts. Keep upstream's full CPU lock and separate CPU torch wheels.
# --no-deps is upstream's lockfile installation method.
uv pip install --python "$PYTHON" --target "$pkg/usr/lib/open-webui/python" \
    --no-deps --require-hashes --link-mode copy --no-cache \
    -r "$tmp/source/backend/requirements.lock" -r "$recipe/cpu.lock"
# Remove build-path entry-point wrappers; the package owns the only exposed CLI.
rm -rf "$pkg/usr/lib/open-webui/python/bin"
find "$pkg/usr/lib/open-webui" -type d -name __pycache__ -prune -exec rm -rf '{}' +
cp "$tmp/source/LICENSE" "$pkg/usr/share/doc/open-webui/copyright"
cp "$tmp/source/LICENSE_HISTORY" "$tmp/source/LICENSE_NOTICE" "$recipe/README.md" \
    "$tmp/source/backend/requirements.lock" "$recipe/cpu.lock" "$pkg/usr/share/doc/open-webui/"
install -m 755 "$recipe/open-webui" "$pkg/usr/bin/open-webui"
install -m 644 "$recipe/open-webui.service" "$pkg/usr/lib/systemd/system/open-webui.service"
install -m 644 "$recipe/open-webui.conf" "$pkg/etc/open-webui/open-webui.conf"
for script in postinst prerm postrm; do
    install -m 755 "$recipe/$script" "$pkg/DEBIAN/$script"
done
printf '%s\n' /etc/open-webui/open-webui.conf > "$pkg/DEBIAN/conffiles"
size=$(du -sk "$pkg" | cut -f1)
cat > "$pkg/DEBIAN/control" <<CONTROL
Package: open-webui
Version: $VERSION-$REVISION
Architecture: amd64
Section: web
Priority: optional
Maintainer: mbligh <noreply@github.com>
Installed-Size: $size
Depends: python3 (>= 3.13), python3 (<< 3.14), python3-audioop-lts, ca-certificates, curl, libgcc-s1, libstdc++6, libgomp1, libgl1, libglib2.0-0t64, libsm6, libxext6, libmagic1t64, libsndfile1, ffmpeg, pandoc
Description: Open WebUI, native Debian CPU edition
 Web interface for local and remote AI services, with bundled application
 dependencies and a systemd service using Debian's Python 3.13.
CONTROL
mkdir -p dist
dpkg-deb --build --root-owner-group -Zzstd -z10 "$pkg" "dist/open-webui_${VERSION}-${REVISION}_amd64.deb"
