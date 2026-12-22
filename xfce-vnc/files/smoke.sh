#!/bin/bash
# Smoke test of a running desktop: /usr/local/lib/xfce-vnc/smoke.sh [display-number]
# Run it inside the sandbox after start-vnc.sh. Exit code = number of failed checks.
D="${1:-${VNC_DISPLAY:-1}}"; export DISPLAY=":$D"
fail=0
ok()  { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=$((fail+1)); }
chk() { local msg=$1; shift; if "$@" >/dev/null 2>&1; then ok "$msg"; else bad "$msg"; fi; }

chk "Xvnc listens on $((5900+D))" bash -c "ss -ltn | grep -q ':$((5900+D)) '"
chk "X server answers"            xrandr -q
for p in xfwm4 xfce4-panel xfdesktop xfsettingsd; do chk "process $p" pgrep -u "$(id -u)" -x "$p"; done

# Processes the reference desktop deliberately does not run.
for p in xiccd light-locker pulseaudio polkit-mate-aut xfce4-power-man; do
  if pgrep -u "$(id -u)" -f "$p" >/dev/null; then bad "unwanted process $p"; else ok "no $p"; fi
done

# The session must have the env from session-env.sh (check a process of the session).
sp=$(pgrep -u "$(id -u)" -x xfce4-session | head -1)
envof() { tr '\0' '\n' <"/proc/$sp/environ" | sed -n "s/^$1=//p"; }
[ -n "$sp" ] && [ "$(envof LC_ALL)" = C.UTF-8 ]  && ok "session LC_ALL=C.UTF-8"  || bad "session LC_ALL is '$( [ -n "$sp" ] && envof LC_ALL)'"
[ -n "$sp" ] && [ "$(envof SHELL)" = /bin/bash ] && ok "session SHELL=/bin/bash" || bad "session SHELL is '$( [ -n "$sp" ] && envof SHELL)'"
[ -n "$sp" ] && [ -z "$(envof WAYLAND_DISPLAY)" ] && ok "no WAYLAND_DISPLAY"   || bad "WAYLAND_DISPLAY leaked into session"

# Proxy CA trusted by Chromium/Electron (NSS), when the sandbox has one.
if [ -r /usr/local/share/ca-certificates/proxy-ca.crt ]; then
  chk "proxy CA in ~/.pki/nssdb" bash -c 'certutil -d sql:$HOME/.pki/nssdb -L | grep -q "Docker Sandboxes Proxy CA"'
fi

# Every advertised resolution has a real refresh rate (no "0.00" built-in mode).
if xrandr | grep -E '^ +[0-9]+x[0-9]+ +0\.00' >/dev/null; then bad "RANDR mode without timings (-nan Hz)"; else ok "all RANDR modes have timings"; fi

chk "fc-list has a UTF-8 capable mono font" bash -c 'fc-list :lang=cs family | grep -qi mono'
n=$(dpkg -l | grep -c '^ii'); echo "info  installed packages: $n"
echo "info  processes of $(id -un): $(ps -u "$(id -u)" --no-headers | wc -l)"
exit $fail
