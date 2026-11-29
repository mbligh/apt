#!/bin/sh
# Build the patched server using upstream Debian packaging on Debian 13.
set -eu
cd "$(dirname "$0")/../.."
. packages/jellyfin-server/version
export SOURCE_DATE_EPOCH
# Do not export Debian VERSION: MSBuild treats it as the NuGet Version property.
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
# Compile on the GitHub Actions host, using the same SDK and environment
# that successfully ran the upstream NFO tests. The output is self-contained
# for linux-x64; Debian 13 still handles packaging and runtime validation.
(
    cd "$tmp/packaging/jellyfin-server"
    test "$(dotnet --version)" = "$SDK_VERSION"
    export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
    # Clear inherited packaging variables before running MSBuild. Debian's
    # version has multiple '+' characters and is not a NuGet version.
    unset VERSION
    dotnet test tests/Jellyfin.XbmcMetadata.Tests/Jellyfin.XbmcMetadata.Tests.csproj \
        --configuration Release --verbosity normal || {
        # NuGet sometimes reports only MSB4181; retain per-project errors.
        find . -name project.assets.json -exec python3 -c 'import json,sys; p=sys.argv[1]; d=json.load(open(p)); print(p, json.dumps(d.get("logs", [])))' {} \;
        exit 1
    }
    dotnet publish -maxcpucount:1 --configuration Release \
        --output="$tmp/packaging/build/usr/lib/jellyfin/bin" \
        --self-contained --runtime linux-x64 \
        -p:DebugSymbols=false -p:DebugType=none Jellyfin.Server
)
rm -f "$tmp/packaging/build/usr/lib/jellyfin/bin/libcoreclrtraceptprovider.so"
test -x "$tmp/packaging/build/usr/lib/jellyfin/bin/jellyfin"
test -s "$tmp/packaging/build/usr/lib/jellyfin/bin/MediaBrowser.XbmcMetadata.dll"
docker run --rm --platform linux/amd64 \
    -e VERSION="$VERSION" -e SOURCE_DATE_EPOCH \
    -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
    -v "$tmp:/work" -v "$PWD/dist:/dist" \
    -v "$PWD/packages/jellyfin-server/build-debian:/build-debian:ro" \
    debian:trixie /bin/bash /build-debian
test -s "dist/jellyfin-server_${VERSION}_amd64.deb"
