#!/usr/bin/env bash
# Post-exploitation / Active Directory pack. Lab / authorized targets only.
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Post-Ex / AD"
pipx_install impacket impacket
git_tool enum4linux-ng https://github.com/cddmp/enum4linux-ng
if need_amd64 netexec; then pipx_install netexec netexec; fi
ts_log "Post-Ex pack done."
