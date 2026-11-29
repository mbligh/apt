# Jellyfin server 12.4: NFO release timestamps

Source base: [v12.4](https://github.com/jellyfin/jellyfin/tree/83d0d0e7f76e23e2e085c8ff67d28b772d35967d).

The patch accepts the existing configured NFO release-date format and explicit
ISO 8601 UTC/offset timestamps for aired, premiered, releasedate and formed.
It retains ordinary date-only values, and saves full UTC timestamps when the
configured format would lose precision. End dates and unrelated fields are
unchanged. Invalid inputs are still rejected. Existing release-date sorting
already supports timestamps.

The validation workflow applies the patch to the pinned upstream commit and
runs the upstream NFO test suite, including new timestamp tests. No production
server package is published yet. Before enabling publication, build the full
server using the matching official Debian packaging, preserve its dependencies,
conffiles and service lifecycle, and test installation/upgrade on Debian 13
with an isolated data directory. The web package is independent.

If maintaining a dedicated fork, create mbligh/jellyfin, branch from v12.4,
apply this patch (git apply --unidiff-zero), and commit it there. Then pin the
fork commit in the apt packaging recipe.
