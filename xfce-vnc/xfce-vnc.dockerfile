# syntax=docker/dockerfile:1
# Mixin = jen rozdíl (přidané/změněné soubory) oproti základu.
# Základ musí odpovídat workloadu, ke kterému mixin přidáváš (built-in `claude`).
ARG BASE_IMAGE=docker.io/sbx/claude:latest
FROM ${BASE_IMAGE}
USER root
# Bez Recommends: meta-balíček `xfce4` jinak tahá celý Xorg, polkit, colord/xiccd,
# light-locker (zamkne passwordless VNC), pulseaudio, udisks... Sandbox nemá
# systemd/logind, takže by to jen plodilo procesy a chyby. Co desktop potřebuje,
# je vypsané výslovně (viz README, sekce "Co je v desktopu").
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      xfce4-session xfwm4 xfce4-panel xfdesktop4 xfce4-settings xfconf \
      xfce4-appfinder libxfce4ui-utils xfce4-terminal thunar mousepad xfce4-notifyd \
      xfce4-pulseaudio-plugin gvfs \
      adwaita-icon-theme librsvg2-common shared-mime-info xdg-utils \
      fonts-dejavu-core fonts-noto-core fonts-noto-color-emoji \
      tigervnc-standalone-server xcvt x11-xserver-utils dbus-x11 \
      libnss3-tools ca-certificates hostname xclip xsel \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /usr/local/lib/xfce-vnc/bin \
 && ln -s /usr/bin/xclip /usr/local/lib/xfce-vnc/bin/xclip \
 && ln -s /usr/bin/xsel /usr/local/lib/xfce-vnc/bin/xsel
COPY --chmod=0755 files/xstartup files/start-vnc.sh files/smoke.sh /usr/local/lib/xfce-vnc/
COPY --chmod=0644 files/session-env.sh /usr/local/lib/xfce-vnc/
ENV DISPLAY=:1 \
    LANG=C.UTF-8 \
    VNC_GEOMETRY=1592x808 \
    VNC_EXTRA_MODES="2120x1080 1768x900 1592x808 1512x768 1416x720 1336x680"
USER agent
