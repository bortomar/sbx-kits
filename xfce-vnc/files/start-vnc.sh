#!/bin/bash
# Idempotent: safe to run on every start. TigerVNC Xvnc (X server + VNC in one) + XFCE.
set -u
DISPLAY_NUM="${VNC_DISPLAY:-1}"
GEOMETRY="${VNC_GEOMETRY:-1592x808}"
PORT=$((5900 + DISPLAY_NUM))
LOG="$HOME/.cache/xfce-vnc.log"
mkdir -p "$HOME/.cache"
export DISPLAY=":${DISPLAY_NUM}"
. /usr/local/lib/xfce-vnc/session-env.sh

# Already running?
if pgrep -u "$(id -u)" -f "^Xvnc ${DISPLAY}( |$)" >/dev/null; then
  echo "VNC ${DISPLAY} already running"; exit 0
fi

exec >>"$LOG" 2>&1
echo "== $(date -Is) starting Xvnc ${DISPLAY} ${GEOMETRY} (port ${PORT})"

# Chromium/Electron apps (Chromium, Chrome, VS Code...) ignore /etc/ssl/certs and use the
# per-user NSS db. The sandbox proxy re-signs TLS with its own CA (created at
# sandbox start, so it can't be baked into the image) -> trust it there too.
import_proxy_ca() {
  command -v certutil >/dev/null || return 0
  local crt=/usr/local/share/ca-certificates/proxy-ca.crt tmp=
  if [ ! -r "$crt" ]; then
    [ -n "${PROXY_CA_CERT_B64:-}" ] || return 0
    tmp=$(mktemp) && printf '%s' "$PROXY_CA_CERT_B64" | base64 -d >"$tmp" && crt=$tmp || return 0
  fi
  local db="sql:$HOME/.pki/nssdb"
  mkdir -p "$HOME/.pki/nssdb"
  [ -f "$HOME/.pki/nssdb/cert9.db" ] || certutil -d "$db" -N --empty-password
  certutil -d "$db" -D -n "Docker Sandboxes Proxy CA" 2>/dev/null   # replace if the CA changed
  certutil -d "$db" -A -t "C,," -n "Docker Sandboxes Proxy CA" -i "$crt"
  [ -z "$tmp" ] || rm -f "$tmp"
}
import_proxy_ca || echo "warning: could not import proxy CA into NSS db"

# Stale locks after an unclean stop.
rm -f "/tmp/.X${DISPLAY_NUM}-lock" "/tmp/.X11-unix/X${DISPLAY_NUM}" 2>/dev/null || true

# No password, listens on all interfaces (IPv4 + IPv6).
Xvnc "$DISPLAY" -geometry "$GEOMETRY" -depth 24 -rfbport "$PORT" \
  -SecurityTypes None -AlwaysShared -localhost no -ac &
XVNC_PID=$!

for _ in $(seq 100); do xrandr -q >/dev/null 2>&1 && break; sleep 0.1; done
export VNC_GEOMETRY="$GEOMETRY"
nohup /usr/local/lib/xfce-vnc/xstartup >/dev/null 2>&1 &

# Keep this (background) startup hook alive as long as the server runs.
wait "$XVNC_PID"
