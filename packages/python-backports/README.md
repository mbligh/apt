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
