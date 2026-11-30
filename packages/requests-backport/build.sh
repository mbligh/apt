#!/bin/sh
# Rebuild official Debian source against stable, never install testing binaries.
set -eu
umask 022
test "$(id -u)" != 0
cd "$(dirname "$0")/../.."
. packages/requests-backport/version
mkdir -p dist
out="$PWD/dist"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
cd "$tmp"
# APT authenticates the source index and verifies the source archive hashes.
apt-get source --download-only "requests=$SOURCE_VERSION"
dsc="requests_$SOURCE_VERSION.dsc"
test -s "$dsc"
dpkg-source -x "$dsc" source
cd source
test "$(dpkg-parsechangelog -SVersion)" = "$SOURCE_VERSION"
# Deterministic local changelog entry, based on the upstream changelog date.
epoch=$(dpkg-parsechangelog -STimestamp)
date=$(date -u -d "@$epoch" -R)
{
    printf 'requests (%s) trixie-backports; urgency=medium\n\n' "$VERSION"
    printf '  * Rebuild for Debian 13 using stable build dependencies.\n\n'
    printf ' -- mbligh APT <apt@mbligh.org>  %s\n\n' "$date"
    cat debian/changelog
} > debian/changelog.new
mv debian/changelog.new debian/changelog
export SOURCE_DATE_EPOCH="$epoch"
# Do not bypass the Debian package's tests or dependency checks.
dpkg-buildpackage -us -uc -b
cd ..
deb="python3-requests_${VERSION}_all.deb"
test -f "$deb"
test "$(dpkg-deb -f "$deb" Package)" = python3-requests
test "$(dpkg-deb -f "$deb" Version)" = "$VERSION"
install -m 644 "$deb" "$out/$deb"
# Preserve corresponding source inputs for review and redistribution.
mkdir -p "$out/source"
cp requests_*.dsc requests_*.tar.* "$out/source/"
