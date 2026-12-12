#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."

# Upstream PyPI release artifacts (amd64), pinned by SHA-256.
pw_version=1.66.0
pw_revision=1
pw_wheel=playwright-1.66.0-py3-none-manylinux1_x86_64.whl
pw_url=https://files.pythonhosted.org/packages/ac/30/4b038b65230a3a1775469c45b8329fff12edd1732b31a3af5af4a38ca6ab
pw_sha=1c761e39d5b665e38d99abf939781ea41d4d23a18c161683816c353d9726a143
gr_version=3.5.5
gr_revision=1
gr_wheel=greenlet-3.5.5-cp313-cp313-manylinux_2_24_x86_64.manylinux_2_28_x86_64.whl
gr_url=https://files.pythonhosted.org/packages/89/5d/398a1c71fa7a277deeb376c999979de6786f08fc2d5747a0b9d6e11738dd
gr_sha=2eabb980975cba5b93a95f6f69287d05fc05ac955bfd6a320a7c083eeb52c0b0

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p dist
download() {
    curl -fLsS --retry 3 "$1/$2" -o "$tmp/$2"
    printf '%s  %s\n' "$3" "$tmp/$2" | sha256sum -c -
}

prepare() {
    pkg="$tmp/$1"
    lib="$pkg/usr/lib/python3/dist-packages"
    doc="$pkg/usr/share/doc/$1"
    mkdir -p "$pkg/DEBIAN" "$lib" "$doc"
    cat > "$pkg/DEBIAN/postinst" <<SCRIPT
#!/bin/sh
set -e
if [ "\$1" = configure ]; then py3compile -p $1; fi
SCRIPT
    cat > "$pkg/DEBIAN/prerm" <<SCRIPT
#!/bin/sh
set -e
py3clean -p $1
SCRIPT
    chmod 755 "$pkg/DEBIAN/postinst" "$pkg/DEBIAN/prerm"
}
finish() {
    export SOURCE_DATE_EPOCH="$3"
    find "$pkg" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
    dpkg-deb --build --root-owner-group "$pkg" "dist/${1}_${2}_amd64.deb"
}

# Trixie's greenlet 3.1.0 is older than Playwright's >=3.1.1 requirement.
# Native CPython 3.13 wheel, with the ordinary Debian Python module layout.
download "$gr_url" "$gr_wheel" "$gr_sha"
prepare python3-greenlet
unzip -q "$tmp/$gr_wheel" -d "$lib"
test -f "$lib/greenlet/_greenlet.cpython-313-x86_64-linux-gnu.so"
# The wheel duplicates the public header in its .data tree; retain the copy
# in the module (as Debian does) and install the wheel's header in the
# conventional Python include directory.
mkdir -p "$pkg/usr/include/python3.13/greenlet"
mv "$lib/greenlet-$gr_version.data/headers/greenlet.h" "$pkg/usr/include/python3.13/greenlet/"
rmdir "$lib/greenlet-$gr_version.data/headers" "$lib/greenlet-$gr_version.data"
# Wheel install paths/RECORD no longer describe the Debian package; dpkg owns
# the files, not pip. Keep distribution metadata for importlib.metadata.
rm "$lib/greenlet-$gr_version.dist-info/RECORD"
cat "$lib/greenlet-$gr_version.dist-info/licenses/"LICENSE* > "$doc/copyright"
cat > "$pkg/DEBIAN/control" <<CONTROL
Package: python3-greenlet
Version: $gr_version-$gr_revision
Architecture: amd64
Section: python
Priority: optional
Maintainer: mbligh <apt@mbligh.org>
Depends: python3 (>= 3.13), python3 (<< 3.14), libc6 (>= 2.28), libstdc++6, libgcc-s1
Homepage: https://greenlet.readthedocs.io/
Description: Lightweight in-process concurrent programming (Python 3)
 Greenlet upstream CPython 3.13 wheel repackaged for Debian trixie.
CONTROL
finish python3-greenlet "$gr_version-$gr_revision" 1786369250

download "$pw_url" "$pw_wheel" "$pw_sha"
prepare python3-playwright
# Keep the exact upstream JS driver, not the redundant 153 MB Node binary.
unzip -q "$tmp/$pw_wheel" -x playwright/driver/node -d "$lib"
test -f "$lib/playwright/driver/package/cli.js"
python3 - "$lib" "$pw_version" <<'PY'
import email
import json
import sys
from pathlib import Path
lib, version = Path(sys.argv[1]), sys.argv[2]
meta = email.message_from_bytes((lib / f"playwright-{version}.dist-info/METADATA").read_bytes())
assert meta["Version"] == version
assert meta.get_all("Requires-Dist") == ["greenlet<4.0.0,>=3.1.1"]
driver = json.loads((lib / "playwright/driver/package/package.json").read_text())
assert driver["version"] == version
assert driver["engines"]["node"] == ">=20"
PY
ln -s /usr/bin/node "$lib/playwright/driver/node"
rm "$lib/playwright-$pw_version.dist-info/RECORD"
cp "$lib/playwright-$pw_version.dist-info/licenses/LICENSE" "$doc/copyright"
# All driver LICENSE/NOTICE files remain in their original upstream locations.
install -m 644 packages/python3-playwright/README.md "$doc/README.md"
mkdir -p "$pkg/usr/bin"
cat > "$pkg/usr/bin/playwright" <<'SCRIPT'
#!/bin/sh
exec /usr/bin/python3 -m playwright "$@"
SCRIPT
chmod 755 "$pkg/usr/bin/playwright"
cat > "$pkg/DEBIAN/control" <<CONTROL
Package: python3-playwright
Version: $pw_version-$pw_revision
Architecture: amd64
Section: python
Priority: optional
Maintainer: mbligh <apt@mbligh.org>
Depends: python3 (>= 3.13), python3 (<< 3.14), python3-greenlet (>= 3.1.1), python3-greenlet (<< 4), nodejs (>= 20), ca-certificates
Recommends: chromium
Homepage: https://playwright.dev/python/
Description: Python API for Playwright browser automation
 Includes the version-matched upstream JavaScript driver using Debian Node.js.
 No browser downloads at installation time; use Debian Chromium explicitly
 or install the upstream matching browsers separately as a normal user.
CONTROL
finish python3-playwright "$pw_version-$pw_revision" 1796941827
