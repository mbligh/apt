# TwinVine CLI packaging preview

This is an initial Debian 13 amd64 package of TwinVine's Envied framework,
not a complete working TwinVine installation. It deliberately excludes
VineFeeder (GUI), all service plugins, upstream binary installers, device
files, example credentials, and third-party remote services. ITVX and
Channel 4 are therefore not supported by this preview.

- /usr/bin/envied invokes Debian Python 3.13 with a private APT-owned module
  directory /usr/lib/twinvine. No virtualenv, uv, or pip is needed at runtime.
- FFmpeg, MKVToolNix and MediaInfo use Debian packages. No upstream installer,
  root runtime, or writes to /usr/local. Binary discovery uses PATH.
- User configuration is ~/.config/envied/envied.yaml; state and cache use
  XDG directories. Downloads default to ~/Downloads.
- Framework update checks and remote git service clone/refresh are disabled.
  This is not a sandbox or a complete security audit.
- Source pin and Debian revision live in version. Both direct Git Python
  dependencies are pinned; PyPI dependency closure is not yet locked.

The preview workflow builds on recipe changes or manual dispatch, runs
network-disabled clean-install, unprivileged startup and remove checks,
and uploads a .deb and resolved wheel SHA-256 manifest to Actions only.
It has no repository publishing credentials or R2 upload step.

Before publication: review and commit a complete dependency lock (including
build dependencies), audit licenses and source availability, review service
plugins and runtime behavior, package any required external tools separately,
and prove clean install/use and reproducibility. Then integrate the standard
R2 publisher and published-version preflight. Do not release an incomplete
or unlocked build to the public APT index.
