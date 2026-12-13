#!/usr/bin/env bash
# Forensics / stego pack
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Forensics / Stego"
pkg_if_missing exiftool libimage-exiftool-perl || pkg_if_missing exiftool perl-image-exiftool
pkg_if_missing steghide steghide
pkg_if_missing binwalk binwalk || pipx_install binwalk binwalk
pipx_install volatility3 volatility3
ts_log "Forensics pack done."
