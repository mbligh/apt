#!/bin/sh
# Build the patched server using upstream Debian packaging on Debian 13.
set -eu
cd "$(dirname "$0")/../.."
. packages/jellyfin-server/version
export SOURCE_COMMIT PACKAGING_COMMIT SOURCE_DATE_EPOCH SDK_VERSION VERSION
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p dist
fetch_commit() {
    git init -q "$1"
    git -C "$1" remote add origin "$2"
    git -C "$1" fetch --depth 1 origin "$3"
    git -C "$1" checkout --detach FETCH_HEAD
    test "$(git -C "$1" rev-parse HEAD)" = "$3"
}
fetch_commit "$tmp/packaging" https://github.com/jellyfin/jellyfin-packaging.git "$PACKAGING_COMMIT"
fetch_commit "$tmp/packaging/jellyfin-server" https://github.com/mbligh/jellyfin.git "$SOURCE_COMMIT"
test "$(git -C "$tmp/packaging/jellyfin-server" show -s --format=%ct HEAD)" = "$SOURCE_DATE_EPOCH"
sdk_root="$(dirname "$(readlink -f "$(command -v dotnet)")")"
test -d "$sdk_root/sdk/$SDK_VERSION"
docker run --rm --platform linux/amd64 \
    -e VERSION -e SOURCE_DATE_EPOCH -e SDK_VERSION \
    -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
    -v "$sdk_root:/opt/dotnet:ro" \
    -v "$tmp:/work" -v "$PWD/dist:/dist" \
    -v "$PWD/packages/jellyfin-server/build-debian:/build-debian:ro" \
    debian:trixie /bin/bash /build-debian
test -s "dist/jellyfin-server_${VERSION}_amd64.deb"
