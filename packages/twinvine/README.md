# TwinVine CLI packaging preview

Debian 13 amd64 Envied CLI framework, not a complete working TwinVine.
No VineFeeder GUI, service plugins, upstream binary installers, device files,
example credentials or third-party remote services. ITVX and Channel 4 are
not functional in this preview.

- The launcher runs Debian Python 3.13 as an unprivileged user.
- Only Envied's own source is installed under /usr/lib/twinvine.
  All Python libraries are normal version-ranged APT dependencies.
  No pip, uv, wheels or virtualenv in the build or installed package.
- The apt-dependencies tool reads upstream pyproject.toml automatically.
  It maps Python distribution names to Debian binary package names,
  converts supported version ranges and checks Debian 13 APT candidates.
  Debian version bounds are conservative for repacked upstream releases.
  Explicit alias and extras mappings are used where necessary.
- The audit reports every requirement, candidate, translated dependency
  and incompatibility in dist/twinvine-apt-dependencies.tsv. Unmapped
  extras, direct Git requirements, missing packages and incompatible
  versions stop the build; there is no pip fallback or silent relaxation.
- Audit stable, official Debian backports, and the signed mbligh backports
  suite when published. Prefer the normal APT candidate; consider a lower
  priority compatible backport before reporting an unavailable dependency.
  The final clean APT install must still resolve the full dependency graph.
- Defer mypy and bandit for now (development/static-analysis tools);
  startup tests will show if the framework actually imports either.
  Missing or too-old runtime libraries need separate compatible Debian
  packages or tested changes to upstream requirements.
- FFmpeg, MKVToolNix and MediaInfo are native Debian dependencies.
  No automatic binary installation (including the upstream setup command).
- Config is ~/.config/envied/envied.yaml; state/cache use XDG directories.
  Framework update checks and remote Git service retrieval are disabled.

CI uploads the dependency audit even when resolution fails. When dependencies
are satisfied it builds and installs the .deb with APT, then runs offline
non-root smoke and removal checks. No R2 publication yet; no dependency
lockfile is required for this approach. Before publication, resolve the
dependency gaps, review licensing and service/runtime behavior, and integrate
the normal published-version preflight and R2 publisher.
