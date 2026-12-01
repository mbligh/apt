# Debian Python library backports

The manifest records Debian binary/source names, upstream version ranges,
import names and local revisions. CI resolves compatible official forky
sources from the signed APT index, checks published backports, and rebuilds
on trixie only if needed. No testing binaries, pip, virtual environments,
or disabled package tests. Independent matrix jobs verify a clean stable
upgrade/import/API test. Only successful binary artifacts from this attempt
are staged together to the opt-in trixie-backports suite. A failing job
remains red but does not discard successful independent packages.
Original source inputs and the amended changelog are retained for review.

A source requiring newer build dependencies or failing tests is not
published. Increment the revision when packaging changes. The first batch
is seven existing Debian source packages. More invasive native/security
upgrades and packages absent in Debian remain separate work.

## Build dependency fixes

Use the official trixie-backports binary repository at its ordinary priority,
not testing binaries. PyJWT explicitly installs debhelper 14 from official
backports in the disposable build image. jsonpath-ng installs PyInstaller
from stable for its frozen-application integration test. For filelock
only, add the authenticated Debian snapshot source index of July 20, 2026
(3.29.7 was in testing then); disable expiry checking only for that dated
source index, not signature verification. The resolver still requires a
version in the upstream 3.x range. Older source must be reviewed for
security fixes before use; the snapshot is not a substitute for security
maintenance. No blanket test exclusions.
