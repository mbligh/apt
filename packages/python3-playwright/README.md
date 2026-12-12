# Python Playwright for Debian 13 Trixie (amd64)

Install from the signed main suite:

    sudo apt update
    sudo apt install python3-playwright chromium

Playwright 1.66.0 uses its exact upstream JavaScript driver and Debian's
Node.js 20+ instead of the Node binary included in its PyPI wheel. The
ordinary system Python 3.13 imports and CLI work without pip, virtualenv,
npm or containers. Its only Python runtime dependency is greenlet >=3.1.1,
<4; Trixie has 3.1.0, so this batch includes a separately installable
python3-greenlet 3.5.5 upstream CPython 3.13 wheel repackaging. This upgrades
an existing Debian greenlet installation, rather than creating a private
duplicate. Both upstream artifacts are pinned by SHA-256.

Example using the APT-managed browser:

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path="/usr/bin/chromium", headless=True)
    page = browser.new_page()
    page.goto("https://example.com/")
    print(page.title())
    browser.close()
```

No browsers are downloaded automatically. Explicit executable_path is needed
for system Chromium. Playwright 1.66.0 targets Chrome for Testing
160.0.8195.19; Debian Chromium may be a different version, so not all APIs,
sites or later browser releases are guaranteed compatible. The CI smoke
test checks both sync and async APIs with the current Debian browser, Node
and Python; it does not certify all browser capabilities or other browsers.
Run as an unprivileged user; Playwright defaults to disabling Chromium's
sandbox. For untrusted sites, enable chromium_sandbox=True where the host
supports it, and use appropriate isolation.

If a version-matched browser is needed, the upstream
`playwright install chromium` command downloads it into the invoking user's
cache. This is optional and outside APT management; use the standard
`p.chromium.launch()` call afterward. Firefox and WebKit require their own
upstream browser builds and system libraries.

CI builds both packages, verifies a clean Debian installation with an
existing stable greenlet, then launches Chromium as a non-root user, tests
the CLI and both API modes against a local page, and checks removal. Only
verified packages are staged for signed trixie/main publication.
