# xfce-vnc – sbx kit (v3 mixin)

Přidá do sandboxu desktop XFCE dostupný přes VNC (TigerVNC Xvnc, port 5901, **bez hesla**).
Je to *mixin*, takže se přidává k workloadu – typicky k built-in `claude`.

```
xfce-vnc/
├── xfce-vnc.yaml         # deskriptor: startup hook, port, long-running, kontext pro agenta
├── xfce-vnc.dockerfile   # instalace XFCE + TigerVNC (Xvnc) (mixin = jen rozdíl proti základu)
└── files/
    ├── session-env.sh    # jediné místo, kde se definuje prostředí desktopu (locale, SHELL, ...)
    ├── xstartup          # přidá rozlišení a spustí XFCE session
    ├── start-vnc.sh      # idempotentní start Xvnc + desktopu (volá se při každém startu sandboxu)
    └── smoke.sh          # kontrola běžícího desktopu
```

## Použití (na hostiteli, vyžaduje sbx ≥ 0.45)

```bash
cd /home/mario/workspaces/_sandbox/sbx
sbx run claude --name desktop --kit ./xfce-vnc
```

sbx kit při vytvoření sandboxu sám sestaví. Port 5901 se publikuje automaticky
na náhodný port hostitele na loopbacku. Zjištění / připnutí portu:

```bash
sbx ports desktop                                        # zjistit přidělený port
sbx ports desktop --publish 0.0.0.0:5901:5901/tcp        # pevný port, přístupný z LAN
```

Změny v kitu se projeví jen v **nově vytvořeném** sandboxu (jiné `--name`).

## Publikace do registry (pro opakované použití / tým)

```bash
docker login
docker buildx build ./xfce-vnc -f ./xfce-vnc/xfce-vnc.yaml \
  -t docker.io/<NAMESPACE>/xfce-vnc:1.0.0 --push
sbx run claude --kit <NAMESPACE>/xfce-vnc:1.0.0
```

## Proměnné

`start-vnc.sh` čte `VNC_DISPLAY` (výchozí `1`) a `VNC_GEOMETRY` (výchozí `1592x808`).
Image nastavuje `DISPLAY=:1`; při jiném `VNC_DISPLAY` ho uprav taky.
Log: `~/.cache/xfce-vnc.log`. Ruční restart: `pkill -u agent 'Xvnc|xfce4-session'; /usr/local/lib/xfce-vnc/start-vnc.sh`.

## Poznámky

- Mixin obsahuje jen soubory, které Dockerfile přidá/změní oproti `docker.io/sbx/claude:latest`.
  Pokud ho přidáš k jinému workloadu, nastav základ: `--kit-arg base=docker.io/sbx/<agent>:latest`.
  Starší verze základu než workload může přepsat stav `dpkg` – při aktualizaci workloadu kit přestav.
- Instalace balíčků probíhá při buildu (na hostiteli, mimo firewall sandboxu), ne při startu.
- Alternativa bez kitu: nastavit sandbox ručně a uložit ho `sbx template save <sandbox> my-desktop:v1`,
  pak `sbx run -t my-desktop:v1 claude`. VNC se ale nespustí samo – to řeší až kit.
- **Bezpečnost:** VNC je bez hesla a uživatel `agent` má `sudo` bez hesla. Port publikuj na `0.0.0.0` jen v důvěryhodné síti.
- Sandbox proxy dělá TLS interception vlastní CA. Chromium/Electron aplikace (Chromium, Chrome, VS Code apod.) ji neberou ze systému, ale z `~/.pki/nssdb`; `start-vnc.sh` ji tam při každém startu naimportuje (`certutil` z `libnss3-tools`), jinak by končily na `ERR_CERT_AUTHORITY_INVALID`.

## VNC klient a schránka

Pro připojení doporučuji **TigerVNC Viewer** (`vncviewer`, balíček `tigervnc-viewer`, verze ≥ 1.11).
Umí UTF-8 schránku, takže se mezi hostitelem a desktopem správně přenáší i česká diakritika.
**Remmina (VNC plugin)** používá jen starou schránku v ISO 8859-1: znaky mimo Latin-1
(ž, š, č, ř, ů, ě) se při přenosu změní na `?`. Server to neovlivní.

V desktopu kopíruje `xclip`/`xsel` do X schránky (viz `session-env.sh`), kterou s klientem
synchronizuje `vncconfig`. Kopírování do schránky hostitele přes `sbx` (shimy v `/usr/local/bin`)
se v terminálu desktopu nepoužívá.

## Co je v desktopu (referenční výbava)

Sandbox nemá systemd/logind, display manager ani zvuk. Proto se **neinstaluje meta-balíček
`xfce4`** (jeho Recommends tahají celý Xorg, polkit, colord/xiccd, light-locker, pulseaudio,
udisks...), ale `--no-install-recommends` + výslovný seznam v `xfce-vnc.dockerfile`:
session, window manager, panel, plocha, nastavení, správce souborů, terminál, textový editor (Mousepad), notifikace,
ikony/fonty, TigerVNC (Xvnc), `xrandr`/`cvt` pro vlastní rozlišení, `certutil` pro proxy CA.

Záměrně chybí: zamykání obrazovky (zamkne VNC bez hesla a nejde odemknout), správa barevných
profilů, polkit agent, pulseaudio démon, automount/udisks, a11y bus, správa napájení.
Pokud po přidání nového balíčku něco "ožije" (např. `xiccd` v `ps`), je to s největší
pravděpodobností Recommends — instaluj s `--no-install-recommends`.

Prostředí desktopu (UTF-8, `SHELL`, bez `WAYLAND_DISPLAY`, `XDG_RUNTIME_DIR`) se nastavuje
na jediném místě, `files/session-env.sh`. Kontrola uvnitř sandboxu:
`/usr/local/lib/xfce-vnc/smoke.sh` (návratový kód = počet neúspěšných kontrol).

## Verze

- **1.1.1** – přidán textový editor Mousepad.
- **1.1.0** – Xvnc místo Xvfb + x11vnc, UTF-8 a `SHELL` v session, import proxy CA do NSS,
  instalace bez Recommends, `session-env.sh`, `smoke.sh`.
- **1.0.0** – Xvfb + x11vnc + XFCE.
