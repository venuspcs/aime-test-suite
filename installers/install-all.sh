#!/usr/bin/env bash
# install-all.sh - install the complete Test Suite toolset for this machine.
# Runs every category installer in a sensible order. Each category honors its own
# arch / capability guards, so tools this machine can't run (wrong arch, no GPU,
# needs monitor mode or raw sockets) are SKIPPED with a log line - the overall run
# still succeeds. Idempotent, logged, authorized-use only, never silent sudo.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"

RAW_BASE="https://raw.githubusercontent.com/venuspcs/aime-test-suite/main"

# common.sh is fetched alongside this script by the app; fetch it too if missing.
fetch_file() {
  name="$1"; dest="$HERE/$name"
  [ -f "$dest" ] && return 0
  url="$RAW_BASE/installers/$name"
  if command -v curl >/dev/null 2>&1; then curl -fsSL "$url" -o "$dest" && return 0; fi
  if command -v wget >/dev/null 2>&1; then wget -qO "$dest" "$url" && return 0; fi
  echo "install-all: no curl/wget to fetch $name" >&2
  return 1
}

fetch_file common.sh || true
if [ ! -f "$HERE/common.sh" ]; then
  echo "install-all: common.sh missing and could not be fetched; aborting." >&2
  exit 1
fi
. "$HERE/common.sh"

ts_banner "Full Install"
ts_log "install-all: installing the complete toolset for this machine; incompatible tools will be skipped."

# Sensible order: light recon/web first, heavy exploitation later, wireless last.
ORDER="recon web passwords forensics reversing postex network exploitation wireless"

ok=0; warn=0; miss=0
for cat in $ORDER; do
  if ! fetch_file "$cat.sh"; then
    ts_log "install-all: could not fetch $cat.sh - skipping this category."
    miss=$((miss+1)); continue
  fi
  ts_log "install-all: ===== $cat ====="
  if bash "$HERE/$cat.sh"; then
    ts_log "install-all: $cat completed."
    ok=$((ok+1))
  else
    ts_log "install-all: $cat finished with warnings (some tools skipped or unavailable). Continuing."
    warn=$((warn+1))
  fi
done

ts_log "install-all: done. categories ok=$ok, with-warnings=$warn, unfetched=$miss."
ts_log "install-all: tools your hardware can't run were skipped on purpose; this is expected."
exit 0
