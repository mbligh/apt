# Patched Jellyfin server 12.4 (Debian 13 amd64)

Source: https://github.com/mbligh/jellyfin/tree/d6a14d6567f44a4a9e4cabe3a1d91f04a5f2eb4f
Branch: mbligh-v12.4 (based on v12.4).
Packaging: upstream jellyfin-packaging at 12a5fb713de032ee311b5ec9c2639293aa329665.
The NFO reader accepts both configured date formats and explicit ISO 8601
timestamps, with UTC normalization; the saver preserves time precision.
The full upstream NFO test suite runs before building the self-contained
server. The independently maintained jellyfin-web package is not rebuilt.

The pinned .NET SDK compiles and tests on the Actions host; Debian 13 CI
containers assemble the package and validate installation. Installed
servers are native Debian packages, not containers. Upstream Debian install
paths, control fields, maintainer scripts, service and conffiles are retained.
CI tests both a clean install and upgrade from official 12.4+deb13, preserves
local configuration/data markers and starts an isolated server. Only after
all validation succeeds does the shared R2 publisher stage the package.
Published versions skip rebuilding; bump the Debian revision for packaging
changes, and change the source pin and source-derived version on fork changes.
Keep SDK pin in the shared workflow and version file synchronized.

Before installing on a real server, back up /var/lib/jellyfin and /etc/jellyfin
while Jellyfin is stopped. Restore original NFO files until the patched
server is installed. Then test a timestamp NFO by refreshing just one episode.

The Debian package version is passed explicitly to the packaging container,
not exported to the .NET compiler: MSBuild treats VERSION as its own version
property, and Debian versions with multiple plus signs are invalid in NuGet.
