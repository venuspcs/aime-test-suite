#!/usr/bin/env bash
# Recon / OSINT pack
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Recon / OSINT"
pkg_if_missing nmap nmap
pkg_if_missing masscan masscan
pkg_if_missing whois whois
pkg_if_missing dnsrecon dnsrecon
pkg_if_missing dnsenum dnsenum
pkg_if_missing recon-ng recon-ng || pipx_install recon-ng recon-ng
pipx_install theHarvester theHarvester
pipx_install sherlock sherlock-project
if ! have amass; then pkg_if_missing amass amass || git_tool amass https://github.com/owasp-amass/amass; fi
ts_log "Recon pack done."
