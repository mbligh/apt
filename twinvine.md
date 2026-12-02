# TwinVine / Envied Debian packaging

Last updated: 2026-12-02. This is the current handover and plan; older entries in project.md are historical.

## Goal and constraints

- Package the Envied CLI from the pinned TwinVine source for Debian 13 amd64, system Python 3.13, with /usr/bin/envied. No VineFeeder GUI.
- Use normal APT dependencies derived from upstream version ranges, not exact Python pins. Avoid pip, uv, virtualenvs and runtime dependency downloads. Omit development-only mypy and bandit.
- Build missing libraries and backports from authenticated Debian sources where practical. Use stable plus signed official/private trixie-backports, never testing binary packages. Publish only verified packages to the opt-in suite on apt.mbligh.org (R2).
- Cargo build-time vendoring and statically linked Rust crates are acceptable; use upstream Cargo.lock, retain source and license notices, link system OpenSSL dynamically. No Rust compiler or Cargo needed at runtime.
- Keep upstream service retrieval, update/install bootstrap disabled in the preview. No service integration or end-to-end downloads have been demonstrated. Review redistribution and service authorization before enabling any integrations.
- Rebuild only for changed upstream versions or changed packaging revisions. Keep tests enabled except the explicitly documented temporary Scrapy exclusions.

## Code and CI

- packages/twinvine/: version, prepare-source, apt-dependencies, build.sh, apt-sources and envied launcher.
- packages/python-backports/: packages manifest, resolve, per-library build scripts and smoke scripts.
- .github/workflows/package-twinvine.yml: dependency audit and preview, currently failing closed.
- .github/workflows/package-python-backports.yml: independent backport build matrix and verified artifact staging.
- .github/workflows/package-python-libraries.yml: missing libraries; successful.
- .github/workflows/publish-r2.yml: signed repository publication; successful.

## Verified state

Latest completed [backport run 46891723875](https://github.com/mbligh/apt/actions/runs/46891723875): 24/27 package jobs successful, 3 failed; plan and publish successful. Successful jobs include previously published versions skipped by design. Latest successful [R2 publication](https://github.com/mbligh/apt/actions/runs/46890033300).

Requests, urllib3, CFFI and matching native backend, HarfBuzz, uharfbuzz, Skia, PathOps, SPIR-V tools and headers, Cython, Unicode data, backports.zstd, Cryptography test vectors, Brotli, ufoLib2, Protobuf, rlaphoenix.m3u8, appdirs, filelock, PyJWT, jsonpath-ng, rich-click, isodate, aiohttp, MARISA Trie, langcodes/language-data, sphinx-scrapy, Trove classifiers and Swagger compatibility work have succeeded. CFFI: 1,971 tests passed. urllib3: fixed dotted localhost IPv4/IPv6 resolution, no additional exclusions.

### Remaining failed jobs and fixes in this commit

| Package | Observed failure | Change (not verified yet) |
| --- | --- | --- |
| FontTools 4.65.0 | Compiled with newer Cython; install smoke failed because stable unicode-data 15.1 was selected rather than required >=16 | Select published unicode-data 17 in the local upgrade transaction; revision 3 |
| Cryptography 46.0.7 | Locked Rust crates compiled, linker failed to find -lzstd | Install libzstd-dev; select matching published CFFI packages in smoke; revision 4 |
| Scrapy 2.19.0 | Excluding two hanging modules allowed suite to finish: 5,483 passed, 2 failed, 254 skipped, 20 deselected, 27 xfailed | Match the tutorial doctest's CSS selector representation to stable cssselect; suppress SSLKEYLOGFILE before importing TLS modules under Python -E (native OpenSSL may read it directly). Keep both failing tests enabled; revision 5 |

Scrapy previously stalled twice at 57% for almost six hours. Temporary exclusions explicitly requested: tests/test_commands.py and tests/test_feedexport_storages.py. Exact hanging function remains unknown. Keep verbose output, 60-second stack dumps and 30-minute total build timeout; narrow or restore these exclusions after diagnosis. The CSS documentation patch changes only representation; the TLS patch changes behavior only under Python -E/-I and needs regression validation. See https://docs.openssl.org/3.5/man7/openssl-env/.

Cryptography uses pinned Maturin 1.9.4 built with Cargo and the upstream lockfile (PyO3 0.26, ASN.1 0.22 in actual build), not Debian testing's Rust crate adaptations. Full upstream Python tests, native linkage checks, Debian packaging and clean install are still outstanding. Debian source snapshot for 46.x is already configured.

## Dependency audit and remaining work

Last actual [TwinVine audit 46775489361](https://github.com/mbligh/apt/actions/runs/46775489361) had 11 unresolved direct requirements. urllib3 has since passed/published, leaving an estimated 10; rerun the audit after publishing fixes to establish the exact count.

- Existing backports to finish: fonttools >=4.60.2,<5; cryptography >=45,<47; scrapy >=2.14,<3.
- Other general libraries to assess/package: pymp4 >=1.4,<2; wasmtime >=41; rnet >=2.4.2; separately reviewed Git dependencies subby and mediaexport.
- Deferred requirements: pywidevine[serve] >=1.8,<2 and pyplayready >=0.8.3,<0.9. Review lawful/authorized use and redistribution; do not implement DRM circumvention, key extraction or unauthorized access. Assess whether these can be optional for the supported scope.
- Inspect any further failures; publish only passing packages. Repeat audit with signed indices, ensure dependency resolution with normal APT priorities (explicitly select needed backports), test clean installation, offline CLI startup, upgrade and removal. Verify package dependency metadata and avoid any runtime bootstrap downloads.
- CLI preview is not a working application release. Document unsupported features and remaining dependencies before deciding readiness.

## Maintenance

Update this file after each substantive change or verified build, include links to failures and revisions, and distinguish queued changes from confirmed successes.
