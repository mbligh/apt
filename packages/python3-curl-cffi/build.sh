#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
version=0.14.0
revision=1
wheel=curl_cffi-0.14.0-cp39-abi3-manylinux_2_26_x86_64.manylinux_2_28_x86_64.whl
sha=060fe2c99c41d3cb7f894de318ddf4b0301b08dca70453d769bd4e74b36b8483
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 "https://files.pythonhosted.org/packages/7c/d2/ce907c9b37b5caf76ac08db40cc4ce3d9f94c5500db68a195af3513eacbc/$wheel" -o "$tmp/$wheel"
printf '%s  %s\n' "$sha" "$tmp/$wheel" | sha256sum -c -
pkg="$tmp/pkg"
lib="$pkg/usr/lib/python3/dist-packages"
mkdir -p "$lib" "$pkg/DEBIAN" "$pkg/usr/share/doc/python3-curl-cffi"
unzip -q "$tmp/$wheel" -d "$lib"
cp "$lib/curl_cffi-$version.dist-info/licenses/LICENSE" "$pkg/usr/share/doc/python3-curl-cffi/copyright"
cat > "$pkg/DEBIAN/control" <<CONTROL
Package: python3-curl-cffi
Version: $version-$revision
Architecture: amd64
Section: python
Priority: optional
Maintainer: mbligh <apt@mbligh.org>
Depends: python3 (>= 3.13), python3 (<< 3.14), python3-cffi (>= 1.12), python3-certifi (>= 2024.2.2), libc6 (>= 2.28), ca-certificates
Description: Python bindings for browser-compatible curl
 Provides curl_cffi with the upstream bundled native curl implementation.
CONTROL
export SOURCE_DATE_EPOCH=1765853760
find "$pkg" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
mkdir -p dist
dpkg-deb --build --root-owner-group "$pkg" "dist/python3-curl-cffi_${version}-${revision}_amd64.deb"
