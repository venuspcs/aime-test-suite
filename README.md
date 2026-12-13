# AIME Test Suite

A tool pack source for **AIME** (io.github.venuspcs.AIME). It lets AIME install, on
demand, a set of standard, publicly available security / penetration-testing and
digital-forensics command-line tools into the user's AIME save folder, and keep
the base Flatpak lean.

**What this is, plainly:** an authorized-use security testing toolkit installer.
Nothing here is an exploit, payload, or malware. Every entry installs a well-known,
publicly distributed tool straight from its **official upstream** (the distro
package manager or the project's own GitHub release). This repo is the equivalent
of a curated "set up my pentest box" package list.

> In the AIME UI these packs are grouped under the neutral category label
> **"Test Suite"**. That is only an in-app display string. This repository is
> labelled honestly for what it contains.

## Authorized use only

These are dual-use tools. Run them **only** against systems you own or have explicit
written permission to test. See AUTHORIZED-USE.md. Using them against systems you do
not own or have permission to test may be a crime.

## Layout

- manifest.json   - the surfaced catalog: a SINGLE aggregate 'Test Suite' entry
                    (installer = install-all.sh) so the Tools tab shows one row
- tools-index.json - maintenance-only index of every tool install-all.sh installs
                    (NOT surfaced by the app)
- installers/     - install-all.sh (the surfaced entry; runs every category and
                    auto-skips what this machine can't run) plus common.sh + 9
                    category building-block scripts
- licenses/       - per-tool license notes
- SCHEMA.md       - how this maps to AIME's existing Local AI > Tools tab, and the
                    app-side change 2.9.0 needs before it can actually install these
- AUTHORIZED-USE.md

## How install works (summary)

Each installer script:
1. prints an authorized-use banner,
2. detects whether the tool is already present (idempotent - safe to re-run),
3. installs from the official upstream for the detected platform,
4. logs every step to  \$AIME_TESTSUITE_LOG  (default: the AIME logs folder),
5. exits non-zero with a clear message if a dependency or permission is missing
   (e.g. needs a package manager, needs a monitor-mode Wi-Fi adapter, not on ARM).

Scripts never assume root silently: if a step needs elevated privileges they say so
and stop, rather than running sudo on the user's behalf.
