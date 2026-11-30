# Requests backport (preview)

Rebuild Debian's official requests source version 2.34.2-2 on Debian 13.
This satisfies TwinVine's >=2.32.5 requirement and incorporates newer upstream
security fixes. No pip, virtual environment, testing binary packages or
disabled upstream tests. APT validates the official signed source index and
source hashes. Only the source index for forky is enabled. The source pin
must be updated explicitly if it disappears from the mirror.

The build produces python3-requests_2.34.2-2~bpo13+mbligh1_all.deb and retains
the original source inputs. A clean trixie upgrade test checks system CA
trust, requests-toolbelt, socks, and retention of stable urllib3. This is
not a comprehensive reverse-dependency test.

The workflow uploads a preview artifact only. Do NOT publish this under
the existing trixie/main suite: that would make it a candidate for normal
upgrades on every subscribed machine. The intended publication is a
separate trixie-backports suite with Release fields NotAutomatic: yes and
ButAutomaticUpgrades: yes. Clients must opt in via a separate source entry.
This is safer than relying on each machine to pin a component. The existing
R2 index publisher currently supports only trixie/main; suite-aware staging
and signing need to be implemented and tested before publication.
