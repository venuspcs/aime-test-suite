#!/usr/bin/env bash
# common.sh - shared helpers for Test Suite installers.
# Sourced by each category installer. Idempotent, logged, authorized-use only.
set -u

ts_logfile() {
  if [ -n "${AIME_TESTSUITE_LOG:-}" ]; then printf '%s\n' "$AIME_TESTSUITE_LOG"; return; fi
  d="${XDG_DATA_HOME:-$HOME/.local/share}/aime/logs"
  mkdir -p "$d" 2>/dev/null || true
  printf '%s\n' "$d/testsuite-install.log"
}
TS_LOG="$(ts_logfile)"

ts_log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "$TS_LOG" ; }

ts_banner() {
  ts_log "=============================================================="
  ts_log " AIME Test Suite installer: $1"
  ts_log " AUTHORIZED USE ONLY - systems you own or have written permission"
  ts_log " to test. These are standard dual-use security tools."
  ts_log "=============================================================="
}

have() { command -v "$1" >/dev/null 2>&1 ; }
ts_arch() { uname -m ; }

need_amd64() {
  a="$(ts_arch)"
  if [ "$a" != "x86_64" ] && [ "$a" != "amd64" ]; then
    ts_log "SKIP $1: requires x86_64 (this machine is $a). Install on the Rig."
    return 1
  fi
  return 0
}

as_root() {
  if [ "$(id -u)" = "0" ]; then "$@"; return $? ; fi
  if have sudo; then ts_log "sudo $*"; sudo "$@"; return $? ; fi
  ts_log "NEED-ROOT: cannot run '$*' - not root and no sudo. Re-run as root."
  return 1
}

PKG=""
detect_pkg() {
  if [ -n "$PKG" ]; then return 0; fi
  if have apt-get; then PKG="apt"; elif have dnf; then PKG="dnf";
  elif have pacman; then PKG="pacman"; elif have zypper; then PKG="zypper";
  else PKG="none"; fi
  ts_log "package manager: $PKG"
}

apt_updated=0
pkg_install() {
  detect_pkg
  case "$PKG" in
    apt)
      if [ "$apt_updated" = "0" ]; then as_root apt-get update -y >>"$TS_LOG" 2>&1 || true; apt_updated=1; fi
      as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$@" >>"$TS_LOG" 2>&1 ;;
    dnf)    as_root dnf install -y "$@" >>"$TS_LOG" 2>&1 ;;
    pacman) as_root pacman -S --needed --noconfirm "$@" >>"$TS_LOG" 2>&1 ;;
    zypper) as_root zypper --non-interactive install "$@" >>"$TS_LOG" 2>&1 ;;
    *) ts_log "NO-PKG-MGR: cannot install $*"; return 1 ;;
  esac
}

ensure_pipx() {
  if have pipx; then return 0; fi
  ts_log "installing pipx (user)"
  if have python3; then python3 -m pip install --user -q pipx >>"$TS_LOG" 2>&1 && python3 -m pipx ensurepath >>"$TS_LOG" 2>&1; fi
  have pipx || python3 -m pipx --version >/dev/null 2>&1
}
pipx_install() {
  ensure_pipx || { ts_log "pipx unavailable for $1"; return 1; }
  if pipx list 2>/dev/null | grep -qi "$1"; then ts_log "already installed (pipx): $1"; return 0; fi
  ts_log "pipx install $2"
  if have pipx; then pipx install "$2" >>"$TS_LOG" 2>&1; else python3 -m pipx install "$2" >>"$TS_LOG" 2>&1; fi
}

pkg_if_missing() {
  probe="$1"; shift
  if have "$probe"; then ts_log "already installed: $probe"; return 0; fi
  ts_log "installing: $* (provides $probe)"
  pkg_install "$@"
}

TS_TOOLS_DIR="${AIME_TESTSUITE_DIR:-$HOME/.local/share/aime/tools/testsuite}"
mkdir -p "$TS_TOOLS_DIR" 2>/dev/null || true

git_tool() {
  have git || pkg_if_missing git git || { ts_log "git missing for $1"; return 1; }
  d="$TS_TOOLS_DIR/$1"
  if [ -d "$d/.git" ]; then ts_log "updating $1"; git -C "$d" pull --ff-only >>"$TS_LOG" 2>&1 || true;
  else ts_log "cloning $1 from $2"; git clone --depth 1 "$2" "$d" >>"$TS_LOG" 2>&1; fi
}
