#!/usr/bin/env bash
# Network / sniffing / MITM pack. Several tools need host networking / raw sockets.
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Network / MITM"
ts_log "NOTE: capture + MITM need CAP_NET_RAW / host networking (Flatpak sandbox blocks raw sockets)."
pkg_if_missing tcpdump tcpdump
pkg_if_missing tshark tshark || pkg_if_missing tshark wireshark-cli
pkg_if_missing ettercap ettercap-text-only || pkg_if_missing ettercap ettercap
git_tool Responder https://github.com/lgandx/Responder
if need_amd64 bettercap; then pkg_if_missing bettercap bettercap || git_tool bettercap https://github.com/bettercap/bettercap; fi
ts_log "Network pack done."
