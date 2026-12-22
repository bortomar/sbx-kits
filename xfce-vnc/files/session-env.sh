# Sourced by start-vnc.sh and xstartup: the one place that defines the
# environment the desktop session runs in. The startup hook that launches the
# desktop has a minimal env (no SHELL, LC_ALL=C, maybe WAYLAND_DISPLAY), unlike
# the env a terminal inside the desktop is expected to have.

# UTF-8 locale (LC_ALL=C would make xfce4-terminal non-UTF-8: "�" everywhere).
export LANG=C.UTF-8 LC_ALL=C.UTF-8

# Terminals fall back to the /etc/passwd shell (/bin/sh -> bare "$" prompt).
export SHELL=/bin/bash

# This is an X11 session. A leaked WAYLAND_DISPLAY confuses GUI apps.
unset WAYLAND_DISPLAY
export XDG_SESSION_TYPE=x11

# No accessibility bus: it only spawns at-spi processes nobody uses.
export NO_AT_BRIDGE=1

# There is no systemd/logind, so nothing creates XDG_RUNTIME_DIR.
if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
  XDG_RUNTIME_DIR="/tmp/runtime-$(id -u)"
  mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"
  export XDG_RUNTIME_DIR
fi

# The sandbox ships xclip/xsel/wl-copy shims in /usr/local/bin that send copied text
# to the *host* clipboard through the sbx session. A desktop session has no such sbx
# session, so copying from e.g. Claude Code inside the desktop terminal appeared to
# work ("copied N chars") but went nowhere. Inside the desktop use the real tools,
# which write to the X clipboard (synced to the VNC viewer by vncconfig, see xstartup).
export PATH="/usr/local/lib/xfce-vnc/bin:$PATH"
