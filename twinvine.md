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

Latest completed [backport run 46960422232](https://github.com/mbligh/apt/actions/runs/46960422232): all 27/27 package jobs successful; plan and publish successful (29/29 overall). Successful jobs include previously published versions skipped by design. Latest successful [R2 publication 46962102155](https://github.com/mbligh/apt/actions/runs/46962102155). FontTools 4.65.0 revision 3, Cryptography 46.0.7 revision 5 and Scrapy 2.19.0 revision 8 all passed packaging and clean upgrade smoke checks and were published.

Requests, urllib3, CFFI and matching native backend, HarfBuzz, uharfbuzz, Skia, PathOps, SPIR-V tools and headers, Cython, Unicode data, backports.zstd, Cryptography test vectors, Brotli, ufoLib2, Protobuf, rlaphoenix.m3u8, appdirs, filelock, PyJWT, jsonpath-ng, rich-click, isodate, aiohttp, MARISA Trie, langcodes/language-data, sphinx-scrapy, Trove classifiers and Swagger compatibility work have succeeded. CFFI: 1,971 tests passed. urllib3: fixed dotted localhost IPv4/IPv6 resolution, no additional exclusions.

### Scrapy: resolved

[Revision 8 job](https://github.com/mbligh/apt/actions/runs/46960422232/job/143746666032) built `2.19.0-3~bpo13+mbligh8`, passed 5,485 tests (254 skipped, 20 deselected, 27 xfailed), clean upgrade and import, Brotli/Zstandard decompression and size-limit smoke checks. Explicit runtime relationships for Brotli >=1.2.0, aiohttp >=3.13.3 and backports.zstd >=1.3.0 resolve earlier installation failures. Separate HTML documentation package omitted; documentation doctests retained. Source and binary artifacts retained; signed publication succeeded.

Scrapy previously stalled twice at 57% for almost six hours. Temporary exclusions explicitly requested: tests/test_commands.py and tests/test_feedexport_storages.py. Exact hanging function remains unknown. Keep verbose output, 60-second stack dumps and 30-minute total build timeout; narrow or restore these exclusions after diagnosis. The CSS documentation patch changes only representation; the TLS patch changes behavior only under Python -E/-I. Both previously failing tests now pass. See https://docs.openssl.org/3.5/man7/openssl-env/.

Cryptography uses pinned Maturin 1.9.4 built with Cargo and the upstream lockfile (PyO3 0.26, ASN.1 0.22 in actual build), not Debian testing's Rust crate adaptations. Full upstream Python tests and native linkage checks passed on system OpenSSL 3.5.9. Debian packaging and clean install passed in revision 5 and the packages were published. Debian source snapshot for 46.x is already configured.

## Dependency audit and remaining work

[TwinVine audit 46775489361, attempt 2](https://github.com/mbligh/apt/actions/runs/46775489361/attempts/2) confirmed exactly seven unresolved direct requirements: pymp4, wasmtime, rnet, subby (Git URL), mediaexport (Git URL), pywidevine (including unmapped serve extra), pyplayready. urllib3, FontTools, Cryptography and Scrapy all resolved. The preview correctly fails closed; no CLI package was produced.

- Original 27-package backport matrix complete; add new subtitle prerequisites without rebuilding published unchanged versions. Revisit Scrapy's two temporary test exclusions separately, using bounded diagnostic runs.
- Completed: package pymp4 1.4.0 (Apache-2.0) and its exact Construct 2.8.8 dependency (MIT) from checksum-pinned PyPI source. Debian stable Construct 2.10.68 is incompatible (e.g. Embedded, String, BoundBytesIO). Do not downgrade the system package. Build a separate python3-construct28 package and rename pymp4 imports/dependency accordingly; retain normal Debian Construct alongside it. Fix collections.Sequence on Python 3.13. Run all upstream pymp4 tests from pinned release commit, plus MP4 file-type box roundtrip and co-install checks. The legacy library is old and its compatibility/maintenance risk needs review; this approach passed CI; no test exclusions added.
- [pymp4 run 46976422800](https://github.com/mbligh/apt/actions/runs/46976422800) passed all 27 upstream tests and coexistence verification after correcting the smoke test's ftyp byte strings. Both packages were [published](https://github.com/mbligh/apt/actions/runs/46976630719). Six requirements now expected unresolved; rerun audit after Wasmtime publication.
- Completed: standalone Wasmtime packaging, packages/wasmtime and .github/workflows/package-wasmtime.yml. Python 48.0.0 bindings pinned to 2ed8d1004d954c86cd722f065eacf595de2a0aa4 and native LTS v48.0.10 pinned to 0a4c15b6890cc1aaa28d97e1a560b2dbd21dbd6d. Same-major patched native runtime selected rather than initial 48.0.0; ABI compatibility must be validated in CI. Build default C API features with signed Debian backports Rust (MSRV 1.95, previously verified 1.97.1), locked and vendored crates, no prebuilt wheel/library download. Package python3-wasmtime amd64 with its private shared library, derive ELF runtime dependencies with dpkg-shlibdeps, retain source/lock/vendor/licences. Run full upstream Python runtime tests (omit optional mypy plugin), standalone WAT execution, fuel limit and clean removal. Publish only after tests pass. Keep native patch level explicit and bump revision on changes. [Wasmtime run 46980158298](https://github.com/mbligh/apt/actions/runs/46980158298) passed 154 upstream Python tests and clean-install/execution-limit checks; [signed publication 46982283439](https://github.com/mbligh/apt/actions/runs/46982283439) succeeded. Five requirements expected unresolved.
- Completed: rnet 2.4.2 (GPL-3.0) from checksum-pinned PyPI source with Maturin 1.9.4 and signed Debian backports Rust. Require release Cargo.lock, vendor locked crates including native TLS dependencies; do not silently resolve unlocked versions. Compile for Python 3.13; derive ELF dependencies. Publish optional python3-rnet-source alongside python3-rnet to provide corresponding source (sdist, lock, vendored crates, build inputs), rather than relying on expiring CI artifacts. Ordinary loopback HTTP/HTTPS and upstream header-map tests only; other upstream tests depend on external services and are not run in this initial package verification. No integration with service access or fingerprint configurations. [Build 46983584568](https://github.com/mbligh/apt/actions/runs/46983584568) passed local HTTP/HTTPS checks, 10 upstream header-map tests and removal/source-package checks; [publication 46985149044](https://github.com/mbligh/apt/actions/runs/46985149044) succeeded. Four direct requirements expected unresolved; refresh signed-index audit.
- In progress: Subby is a standalone GPL-3.0-or-later subtitle converter. Its current upstream 0.5.1 metadata requires pymp4 ~=1.4.0, tinycss >=0.4, click >=8.1.3, srt >=3.5.3, lxml >=6.0.0, langcodes >=3.4.0 and ftfy >=6.3.1,<7.0.0. Stable lxml is 5.4; ftfy is absent from stable. Add lxml and ftfy to the existing signed Debian-source backport matrix with import/API smoke checks and full Debian build tests. Once published, package Subby from an immutable reviewed Git commit using system Python and APT dependencies, include corresponding GPL source, verify offline subtitle conversion and upstream tests, and review how to represent the Git URL in the audit. No Subby binary yet.
- Mediaexport reviewed: MIT licensed but its stated purpose includes transfer of DRM content keys to complete downloads without an account or CDM. Defer alongside the DRM-specific requirements; do not build, wire in or enable that functionality. Keep the preview fail-closed.
- Deferred requirements: pywidevine[serve] >=1.8,<2 and pyplayready >=0.8.3,<0.9. Review lawful/authorized use and redistribution; do not implement DRM circumvention, key extraction or unauthorized access. Assess whether these can be optional for the supported scope.
- Inspect any further failures; publish only passing packages. Repeat audit with signed indices, ensure dependency resolution with normal APT priorities (explicitly select needed backports), test clean installation, offline CLI startup, upgrade and removal. Verify package dependency metadata and avoid any runtime bootstrap downloads.
- CLI preview is not a working application release. Document unsupported features and remaining dependencies before deciding readiness.

## Maintenance

Update this file after each substantive change or verified build, include links to failures and revisions, and distinguish queued changes from confirmed successes.
