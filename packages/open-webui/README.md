# Open WebUI on native Debian 13 (amd64)

Install from the signed apt archive after the package passes CI and is indexed:

    sudo apt update
    sudo apt install open-webui
    sudo systemctl enable --now open-webui

Open http://localhost:8080 and create the administrator account locally (or
use an SSH tunnel, e.g. `ssh -L 8080:127.0.0.1:8080 server`). The service is
not started on first installation to prevent unintended first-admin takeover.
To expose it on the LAN, edit `/etc/open-webui/open-webui.conf` to set HOST
and CORS_ALLOW_ORIGIN to the desired bind address and browser origin, then
restart the service. Prefer HTTPS via a reverse proxy for non-loopback use;
set FORWARDED_ALLOW_IPS to the trusted proxy address. Disable signups from
the admin UI after creating the intended accounts.

Use the admin connection settings to configure OpenRouter or another
OpenAI-compatible endpoint, or a separate Ollama service. No model server,
model weights or GPU runtime are installed. The default uses an external
embedding engine and speech APIs rather than automatically downloading
models. The standard CPU edition includes local-model processing libraries;
configure local embedding or speech models explicitly if wanted. Optional
Playwright browser binaries and external vector databases are not included.
SQLite is the upstream-supported default for chats and app metadata; Chroma
is the default vector database. Upstream does not support MongoDB as the
primary application datastore.

The read-only application and hash-locked Python wheels reside under
/usr/lib/open-webui; this is not a virtualenv and does not replace system
Python. The application runs as a systemd dynamic user and preserves its
state, SQLite databases, uploads, caches and generated secret in
/var/lib/open-webui (protected by systemd's StateDirectory). APT manages all
code; the application cannot install tool/function dependencies with pip.
No Docker, venv, pip, uv, npm or runtime artifact downloads are required to
install/start the service. Docker is used solely for the clean Debian CI test.

Upstream 0.13.5 caps Python at 3.12 due to pydub importing the removed
audioop standard-library module. Debian 13 provides python3-audioop-lts,
so use it as an ordinary APT dependency. This is a downstream Python 3.13
compatibility build, not upstream-certified. Do not edit branding or
upstream metadata. The prebuilt frontend comes from the checksum-verified
PyPI wheel; source hash pins the upstream dependency lock and license.
PyTorch 2.9.1 CPU and its extra closure have independently pinned hashes
(as upstream's standard CPU image uses torch <=2.9.1). Application-private
wheels avoid replacing shared Debian packages with upstream's exact pins.
The runtime remains large; the smoke test covers startup, native audio
compatibility, CPU tensor operations and HTTP health/frontend/version,
not every feature or complete upstream tests. APT installs OS dependencies.
Only successful CI builds are staged to signed R2; bump REVISION whenever
changing the package recipe at the same upstream version.
