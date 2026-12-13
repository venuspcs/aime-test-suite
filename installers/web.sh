#!/usr/bin/env bash
# Web application testing pack
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Web"
pkg_if_missing nikto nikto
pkg_if_missing ffuf ffuf || git_tool ffuf https://github.com/ffuf/ffuf
pkg_if_missing gobuster gobuster || git_tool gobuster https://github.com/OJ/gobuster
pkg_if_missing sqlmap sqlmap || pipx_install sqlmap sqlmap
pipx_install mitmproxy mitmproxy
if ! have wpscan; then
  if have gem; then ts_log "gem install wpscan"; as_root gem install wpscan >>"$TS_LOG" 2>&1 || ts_log "wpscan install failed (needs ruby-dev)"; else ts_log "wpscan needs rubygems (gem)"; fi
fi
git_tool SecLists https://github.com/danielmiessler/SecLists
ts_log "Web pack done."
