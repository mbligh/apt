# Python libraries missing from stable Debian

Each entry in packages.json is one upstream distribution. Upstream versions
and individual release artifact hashes were verified from the PyPI release
pages. Use the pure-Python upstream wheel directly as the package input; no
dependency wheels are downloaded or bundled. PyExecJS has no upstream wheel
and is built from its pinned source using Debian's build/setuptools packages
with no isolation and no pip. The source archive is retained for each entry.

python3-installer installs into the ordinary Debian dist-packages scheme
in a staging directory; installed machines need only APT. Depends are
generated from active Requires-Dist metadata, with explicit aliases,
version ranges and extra mappings. Unsupported constraints stop the build.
The package is for Debian 13 / Python 3.13. A clean install and API smoke
test must pass before staging to the signed opt-in backports suite.
Skip already published versions; increment revision when changing packaging.

The language group builds language-data and langcodes together; it may be
blocked until python3-marisa-trie is published from Debian's existing source
package. No dependency versions are relaxed. PyExecJS is old/unmaintained;
Node.js is provided by Debian and execution is only as an ordinary user.
The upstream package may have vulnerabilities, and these basic API tests
are not comprehensive upstream test suites or a security review.
Native libraries, packages with incompatible dependency constraints, direct
Git requirements and DRM-related dependencies are not included here.
