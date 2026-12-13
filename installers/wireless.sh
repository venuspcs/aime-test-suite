#!/usr/bin/env bash
# Wireless pack. REQUIRES a monitor-mode / injection-capable Wi-Fi adapter.
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Wireless"
ts_log "NOTE: software alone is not enough - needs a Wi-Fi adapter with monitor mode + injection."
pkg_if_missing aircrack-ng aircrack-ng
pkg_if_missing reaver reaver
pkg_if_missing bully bully
if ! have wifite; then pkg_if_missing wifite wifite || git_tool wifite2 https://github.com/kimocoder/wifite2; fi
ts_log "Wireless pack done."
