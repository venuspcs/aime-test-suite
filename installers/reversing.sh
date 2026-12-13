#!/usr/bin/env bash
# Reverse-engineering pack
set -u; HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/common.sh"
ts_banner "Reversing"
pkg_if_missing radare2 radare2 || git_tool radare2 https://github.com/radareorg/radare2
pkg_if_missing gdb gdb
pkg_if_missing gdb-multiarch gdb-multiarch || true
if [ ! -d "$TS_TOOLS_DIR/ghidra" ]; then
  pkg_if_missing java default-jdk || pkg_if_missing java openjdk-17-jdk || ts_log "Ghidra needs a JDK 17+ (install default-jdk)."
  ts_log "Fetch Ghidra from the official release: https://github.com/NationalSecurityAgency/ghidra/releases"
  ts_log "Download ghidra_*_PUBLIC.zip, verify its SHA-256, unzip into $TS_TOOLS_DIR/ghidra."
fi
ts_log "Reversing pack done."
