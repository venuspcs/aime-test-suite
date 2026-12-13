#!/usr/bin/env bash
# Password / hash cracking pack
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Passwords / Hashes"
pkg_if_missing john john || pkg_if_missing john john-data
pkg_if_missing hydra hydra
pkg_if_missing medusa medusa
pkg_if_missing crunch crunch
pkg_if_missing cewl cewl
if need_amd64 hashcat; then pkg_if_missing hashcat hashcat || git_tool hashcat https://github.com/hashcat/hashcat; fi
if [ ! -f "$TS_TOOLS_DIR/rockyou.txt" ]; then
  pkg_if_missing /usr/share/wordlists/rockyou.txt.gz wordlists || true
  [ -f /usr/share/wordlists/rockyou.txt.gz ] && gunzip -c /usr/share/wordlists/rockyou.txt.gz > "$TS_TOOLS_DIR/rockyou.txt" 2>/dev/null || true
fi
ts_log "Passwords pack done."
