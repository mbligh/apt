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

After clean upgrade tests and the suite-separation tests pass, the workflow
stages the package only under pool/backports and dispatches the signed
trixie-backports publisher. It never stages in trixie/main. Existing clients
must opt in using a separate source entry; Release flags NotAutomatic and
ButAutomaticUpgrades give priority 100. See the repository README.
