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

## Prerequisite batch

The next batch adds Brotli and all four of its coordinated binary packages,
plus ufoLib2, Skia PathOps, uharfbuzz and Unicode 17 data. Keep Brotli's shared
library, development files, CLI and Python extension at the same version.
Test compression round trips and curl compatibility. Clean build/test images
now enable the published signed backports at their ordinary low priority,
so they can use prior successful backports to satisfy newer requirements.
The first run may still fail urllib3 or fonttools because their prerequisites
are not yet published. Retry those only after the dependency batch is indexed.
Native dependencies may require additional review; no testing binaries or
blanket test exclusions.

## Next dependency batch

Brotli and ufoLib2 published successfully. Unicode data built successfully
but did not install Python (correctly); its test now verifies UnicodeData.txt
with shell commands. Retry urllib3 using the published Brotli. Add Cython,
aiohttp and Scrapy from current testing and appdirs from oldstable source.
The latter is an unmaintained upstream project; prefer a tested migration to
platformdirs if upstream permits it. Native Skia and HarfBuzz backports
remain unresolved; do not silently substitute incompatible versions.

## APT version selection

Install explicitly required backport packages using package/suite syntax.
Do not use a suite-wide target for the entire build environment: that
pulled a newer libelf without its matching libdw/libdebuginfod in Cython.
Choose the backported debhelper and libdebhelper-perl only. Select Brotli
and its matching runtime for urllib3/Scrapy; Cython for native bindings;
and ufoLib2/Unicode data for FontTools. Scrapy also needs the Debian
python-sphinx-scrapy documentation extension. These changes preserve the
normal priority-100 setting and all package tests. Dependent builds can
still fail until the prerequisite packages are published.

## System Skia

Debian's libskia source builds libskia146 and libskia-dev together. The
Skia-specific builder retains both matching binary packages; a clean
Debian 13 installation checks headers, shared library dependencies and
loads the library with RTLD_NOW. Debian's normal tests remain enabled.
The signed backports suite receives both packages together only after
verification. The PathOps build explicitly selects those packages and
Cython from backports, and its smoke test exercises path intersection and
union areas. No static copy of Skia is bundled into the extension. The
first PathOps attempt may precede publication of its prerequisites.

## Classifier database and documentation build fixes

urllib3 now resolves the Brotli dependency but its Hatchling build backend
rejects the upstream Python 3.15 classifier. Backport trove-classifiers
from Debian testing, verify that classifier exists, and select it explicitly
in the urllib3 build image after publication. Select the already available
backported debhelper 14 for python-sphinx-scrapy. No changes to upstream
runtime version constraints or package tests.

## HarfBuzz

uharfbuzz needs HarfBuzz >=14.3.0. Build Debian harfbuzz source within
major 14 against stable dependencies, keeping the matching runtime,
Cairo, ICU, GObject, subset, introspection, development and CLI packages
in one batch. Documentation is retained when built; installer udebs and
debug symbols are not published. The clean upgrade test installs Debian's
stable HarfBuzz and Pango first, disallows removals, verifies matching
versions, compiles a C program against installed headers, shapes and
subsets a font, and checks the installed Pango libraries for unresolved
symbols. The uharfbuzz builder explicitly selects the new development
and runtime family once published. No bypass of upstream package tests.

## Native library and smoke-test corrections

Cython is published. HarfBuzz compiled successfully; include its three new GPU, raster and vector shared libraries in the matching package batch. The previous shared smoke script was corrupted; restore its Python tests, separate native smoke tests, and syntax-check all scripts before starting matrix jobs. MARISA's malformed-file tests accept the exact older libmarisa header rejection message in addition to the newer error text. Keep all tests enabled. Skia requires the split SPIR-V tools/dev/headers family; add that and its prerequisite spirv-headers from Debian source, and smoke-test assembly and validation of a minimal shader.

## December 1 follow-up

MARISA Trie, sphinx-scrapy, trove-classifiers and SPIR-V headers are published.
HarfBuzz 14.4.0 builds and installs, but the smoke test expected ffi while
DejaVu Sans emitted uniFB03 (the same ligature). Accept both glyph names,
retain the shaping assertion, test the subset and then Pango linkage.
The remaining seven failed backport jobs waited for unpublished prerequisites;
retry them now that the first four prerequisite packages are available.

## Latest follow-up

SPIR-V Tools and the language libraries are published. HarfBuzz's subset
comparison failed after successful shaping; preserve glyph names in the
subset, print the new shaping result and compare it exactly. urllib3 had
2328 passing tests and 21 strict unexpected passes: remove only the two
version-based xfail decorators for tunnel host/header validation on patched
Debian Python, keeping all the actual assertions and other tests. Scrapy
now explicitly selects the published trove-classifiers backport too.

## Cryptography

The user accepts the older compatible 46.x branch for this media workflow.
Use authenticated historical Debian source (2026-05-20) for 46.0.7 and its
matching test vectors; build against Debian stable libraries, retaining
all Debian tests and no bundled OpenSSL. Test SHA-256, AES-GCM, Ed25519 and
PEM key parsing. Later security fixes (including CVE-2026-69249 and
CVE-2026-69247) are not included; the package remains opt-in, and can
impact other Python users when installed. Rust build dependencies and
matching vectors may block the first run. No testing binary packages.

## Latest completed builds

HarfBuzz, Skia, PathOps and Cryptography vectors are published. uharfbuzz
compiled; explicitly opt into the matching runtime HarfBuzz packages in
clean-install tests and FontTools build dependencies, retaining priority
100 for ordinary clients. Scrapy requires backports.zstd on Python 3.13;
Debian removed its source from forky when moving to Python 3.14, so resolve
from the authenticated August 25, 2026 snapshot, test compression and
add an explicit binary dependency for Scrapy. urllib3's remaining local
socket connection refusal is retried with all tests enabled. Cryptography
can now use the published vectors. Swagger remains blocked by its strict
fastjsonschema upper bound.

## Build review follow-up

Swagger and backports.zstd passed and published. uharfbuzz source builds need
SETUPTOOLS_SCM_PRETEND_VERSION from the Debian upstream release version.
urllib3's localhost. test now explicitly resolves through an IPv4 hosts
entry in its build container; no runtime or test assertions changed.
Shared APT source setup retries signed index mismatches with bounded delays
and no-cache requests. Cryptography still needs the newer Rust crate
family and maturin; no testing binary packages or bundled OpenSSL.
