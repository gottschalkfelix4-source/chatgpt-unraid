# ChatGPT Desktop (offizielle Linux-App) als Docker-Container für unRAID

Dieses Projekt baut ein Docker-Image mit der **offiziellen ChatGPT-Desktop-App für Linux**
von OpenAI. Die App läuft in einem Debian-13-Container mit einer browserbasierten
Linux-Desktop-Sitzung (Selkies) und ist damit ohne Monitor über den Browser erreichbar –
ideal für unRAID.

> **Stand Dezember 2026:** OpenAI bietet die ChatGPT-Desktop-App für Linux seit
> August 2026 als Preview an. Offiziell unterstützt werden Ubuntu 24.04/26.04,
> Debian 13, Fedora 43/44 und Arch Linux. Dieses Image nutzt Debian 13 und
> installiert das offizielle `.deb` direkt von OpenAIs Download-Server.
> Die Linux-Preview enthält ChatGPT, ChatGPT Work und Codex. „Computer Use“
> ist in der Linux-Preview noch nicht verfügbar.
>
> Dieses Setup ist ein Community-Projekt und wird von OpenAI nicht offiziell
> unterstützt. Das fertige Image enthält die offizielle OpenAI-App; Nutzung und
> Weitergabe erfolgen auf eigene Verantwortung im Rahmen der OpenAI-Bedingungen.

## Was du bekommst

- Offizielle ChatGPT-Desktop-App (aktuelle Version beim Build) in einem Container
- Fertiges **linux/amd64**-Image auf GHCR: `ghcr.io/gottschalkfelix4-source/chatgpt-unraid:latest`
- Zugriff über den Browser: `https://<unraid-ip>:3001`
- Persistenter Login und Einstellungen unter `/config`
- Kann als „verbundener Computer“ für deinen ChatGPT-Dot dienen (Local Computer Access)
- Codex kann im Container Befehle ausführen und per SSH auf andere Systeme zugreifen
- Optionaler, read-only Zugriff auf unRAID-Shares
- Kein GPU-Passthrough nötig (Software-Rendering)

**Wichtig:** Das ist kein „ChatGPT im Browser-Tab“, sondern die echte Linux-Desktop-App.
Das Image ist entsprechend groß (ca. 5 GB) und benötigt etwas RAM (ca. 2 GB).

## Voraussetzungen

- unRAID 6.12 oder neuer
- Compose Manager Plugin (empfohlen) oder Shell-Zugriff auf unRAID
- ca. 6–8 GB freier Platz im Docker-Image (`docker.img`) für das Image und
  optionalen lokalen Build (das fertige Image ist ca. 5 GB groß) und 2 GB RAM
- ca. 2 GB freier Platz für Appdata (`/mnt/user/appdata/chatgpt`)
- Ein Browser im LAN

## Einzeiler-Installation (unRAID)

Auf dem unRAID-Terminal (als root) ausführen:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/gottschalkfelix4-source/chatgpt-unraid/main/unraid/install.sh)"
```

Der Befehl erledigt drei Dinge:

1. Lädt das unRAID-Template aus dem GitHub-Repo.
2. Lädt das fertige Image `ghcr.io/gottschalkfelix4-source/chatgpt-unraid:latest`
   von GHCR (falls der Pull fehlschlägt: lokaler Build als Fallback).
3. Legt das Template unter
   `/boot/config/plugins/dockerMan/templates-user/chatgpt-unraid.xml` ab.

Danach im unRAID-Webinterface: **Docker → Add Container → Template
„ChatGPT-Desktop“ auswählen**, `PASSWORD` ändern und **Apply**.

Nur das Template aktualisieren (wenn das Image schon vorhanden ist):

```bash
curl -fsSL https://raw.githubusercontent.com/gottschalkfelix4-source/chatgpt-unraid/main/unraid/chatgpt-unraid.xml -o /boot/config/plugins/dockerMan/templates-user/chatgpt-unraid.xml
```

> Das Image liegt öffentlich auf GHCR und ist für `linux/amd64` gebaut.
> Der Installer lädt es automatisch; ein lokaler Build ist nur noch der Fallback.
> GitHub Actions baut das Image bei Änderungen an `Dockerfile`/`root/` automatisch
> und kann unter **Actions → build → Run workflow** manuell neu gebaut werden.

## Manuelle Installation (Alternative)

### 1. Dateien ablegen

Den kompletten Ordner nach unRAID kopieren, z. B. nach
`/mnt/user/appdata/chatgpt-unraid`. Die Struktur muss so aussehen:

```
chatgpt-unraid/
├── Dockerfile
├── docker-compose.yml
├── unraid/
│   ├── chatgpt-unraid.xml
│   ├── icon.svg
│   └── install.sh
└── root/
    ├── defaults/
    │   ├── autostart
    │   ├── autostart_wayland
    │   ├── menu.xml
    │   └── menu_wayland.xml
    └── usr/local/bin/chatgpt-start
```

### 2. Passwort setzen

In `docker-compose.yml` unbedingt `PASSWORD` ändern. Der Benutzername für die
Web-Oberfläche ist `abc`.

```yaml
PASSWORD: "mein-sicheres-passwort"
```

### 3. Starten (Prebuilt-Image)

**Variante A: Compose Manager**

1. Im unRAID-Webinterface **Plugins → Compose Manager** öffnen.
2. Einen neuen Stack anlegen und die `docker-compose.yml` aus dem Projekt übernehmen.
3. „Compose Up“ ausführen – das Image wird von GHCR geladen.

**Variante B: Terminal**

```bash
cd /mnt/user/appdata/chatgpt-unraid
docker compose pull
docker compose up -d
```

Lokal selbst bauen (statt GHCR-Pull):

```bash
docker compose up -d --build
```

Falls `docker compose` auf deinem unRAID nicht verfügbar ist, installiere das
Compose-Manager-Plugin oder führe alternativ aus:

```bash
docker pull ghcr.io/gottschalkfelix4-source/chatgpt-unraid:latest
docker run -d \
  --name chatgpt \
  --hostname chatgpt-unraid \
  -e PUID=99 -e PGID=100 -e TZ=Europe/Berlin \
  -e PASSWORD='mein-sicheres-passwort' \
  -p 3001:3001 \
  --shm-size=1g \
  -v /mnt/user/appdata/chatgpt:/config \
  --restart unless-stopped \
  ghcr.io/gottschalkfelix4-source/chatgpt-unraid:latest
```

### 4. Im Browser öffnen

```
https://<unraid-ip>:3001
```

Das Zertifikat ist selbstsigniert – die Warnung im Browser bestätigen.
Login: Benutzer `abc`, Passwort aus der Compose-Datei.

Nach dem Login siehst du die Linux-Desktop-Sitzung mit der ChatGPT-App.
Melde dich dort mit deinem ChatGPT-Konto an. Der Login öffnet sich in Firefox;
das passende Standardbrowser-Handling wird beim Start automatisch eingerichtet.
Der Login bleibt in `/config` gespeichert und übersteht Container-Neustarts und Updates.

## Zugriff auf deine Systeme

### Dateien per Mount freigeben

Standardmäßig sieht der Container nur `/config`. Wenn Codex/ChatGPT auf
unRAID-Dateien zugreifen soll, in `docker-compose.yml` den Mount aktivieren:

```yaml
volumes:
  - "/mnt/user/appdata/chatgpt:/config"
  - "/mnt/user:/host:ro"          # read-only, empfohlen
  # - "/mnt/user:/host"           # read-write, nur wenn wirklich nötig
```

Im Container liegt das Verzeichnis dann unter `/host`.

### SSH auf andere Rechner

Im Container ist `openssh-client` installiert. SSH-Keys legst du persistent unter
`/mnt/user/appdata/chatgpt/.ssh` ab (UID/GID `99:100`, Dateirechte `600`).
Im Container ist das wegen `HOME=/config` dein `~/.ssh`.

Terminal öffnen: Rechtsklick auf den Desktop → **Terminal (xterm)**, dann z. B.:

```bash
ssh -i ~/.ssh/id_ed25519 admin@192.168.1.20
```

Der Container hat normales Outbound-Netzwerk und erreicht dein LAN. `localhost`
innerhalb des Containers ist **nicht** der unRAID-Host – verwende die LAN-IP
von unRAID oder trage Hostnamen über `extra_hosts` in der Compose-Datei ein.

### Docker-Socket: bewusst nicht eingebunden

Der Docker-Socket ist absichtlich **nicht** gemountet. Wer ihn einbindet, gibt
dem im Container laufenden Codex praktisch Root-Rechte auf dem gesamten
unRAID-Host. Wenn du das wirklich brauchst, nutze einen eingeschränkten
Socket-Proxy und keine direkte Socket-Einbindung.

## Der Unterschied: „Dot“ vs. dieser Container

Dein **Dot** läuft in der OpenAI-Cloud auf seinem eigenen Cloud-Computer. Er kann
aber zusätzlich einen **verbundenen lokalen Computer** nutzen – genau dafür ist
dieser Container gedacht.

So verbindest du ihn:

1. In der ChatGPT-App mit deinem Konto anmelden.
2. Das Profil deines Dots öffnen und **Computers** wählen.
3. Dort erscheint der Container als Computer (Standardname `chatgpt-unraid`,
   änderbar über `hostname:` in der Compose-Datei).
   **Allow** → **Allow access** auswählen.
4. Der Container muss dafür online bleiben und die ChatGPT-App darin laufen.
   Der Browser-Tab muss **nicht** geöffnet bleiben; die Sitzung läuft im Container
   weiter.

Danach kann dein Dot lokale Dateien und Tools auf diesem „Computer“ verwenden,
lokale Work-/Codex-Tasks starten und – wenn du es einrichtest – per SSH oder
Mounts auf weitere Systeme zugreifen. Voraussetzung ist die Funktion
„Local computer access“ für Dots (App-Version 26.929 oder neuer; bei
Workspace-Konten muss sie vom Admin freigegeben sein). Die Linux-App ist eine
Preview – falls der Punkt **Computers** bei dir noch nicht auftaucht, liegt das
an der schrittweisen Ausrollung von OpenAI, nicht an der Container-Einrichtung.

Für die Verbindung zum Dot ist **kein Portforwarding** nötig: Die App baut eine
ausgehende Verbindung zu OpenAI auf. Port 3001 brauchst nur du für die
Web-Oberfläche – am besten nur im LAN oder über VPN.

Wichtig: Der Dot bekommt **nicht automatisch** Zugriff auf dein gesamtes LAN.
Er sieht genau das, was der Container sieht: eingebundene Verzeichnisse,
installierte Tools, SSH-Keys und das Netzwerk, das der Container erreichen kann.
Ohne Mounts/Keys bleibt er im Container isoliert. Das ist auch gut so.

Für direkten Zugriff des Dots auf **weitere Dienste in deinem LAN** (ohne den
Umweg über Mounts oder SSH im Container) brauchst du zusätzlich:

- Einen **MCP-Connector**, der aus dem Internet erreichbar ist (z. B. ein
  MCP-Server im Container, veröffentlicht über Tailscale Funnel, Cloudflare
  Tunnel oder einen Reverse Proxy mit starker Authentifizierung), den du in
  ChatGPT als Custom Connector hinzufügst.
- Alternativ ein VPN (Tailscale/WireGuard) zwischen Cloud und Heimnetz – je
  nachdem, welche Möglichkeiten dein Dot/Plan bietet.

Ohne einen solchen exponierten Endpunkt bleibt der Dot auf den Container und
die dort eingerichteten Zugänge beschränkt. Das ist auch gut so: Ein offener
Zugang zu deinem LAN wäre ein erhebliches Sicherheitsrisiko.

## Sicherheit

- `PASSWORD` ändern und den Port **nicht** direkt ins Internet stellen.
- Für Fernzugriff: VPN (Tailscale/WireGuard) oder Reverse Proxy mit
  Authentifizierung und TLS verwenden.
- Der Container ist **keine** Sicherheitsgrenze für bösartige Prompts: Codex
  und dein Dot können alles tun, was der Benutzer `abc` im Container darf –
  inklusive SSH-Verbindungen und Schreibzugriff auf eingebundene Verzeichnisse.
- Wenn du deinem Dot Local-Computer-Access gibst, hat er Zugriff auf Dateien und
  Befehle im Container. Mounts und SSH-Keys daher bewusst klein halten.
- Mounts möglichst read-only einbinden und SSH-Keys nur für benötigte Ziele
  verwenden.
- Kein `--privileged`, kein Docker-Socket.
- `/config` enthält Login-Tokens. Appdata-Ordner entsprechend schützen.

## Updates

Die App-Version wird beim Build von OpenAIs `latest`-Endpunkt geladen. Das
Image wird von GitHub Actions gebaut; für eine neue App-Version den Workflow
**Actions → build → Run workflow** starten. Danach auf unRAID:

```bash
docker compose pull
docker compose up -d
```

Oder den Installer-Einzeiler erneut ausführen (lädt das aktuelle Image und
aktualisiert das Template):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/gottschalkfelix4-source/chatgpt-unraid/main/unraid/install.sh)"
```

Lokaler Build statt GHCR:

```bash
cd /mnt/user/appdata/chatgpt-unraid
docker compose build --no-cache
docker compose up -d
```

Die Daten in `/config` bleiben erhalten.

> Bei selbst gebauten lokalen Images zeigt unRAID in der Spalte „Version“
> ggf. „not available“ an. Mit dem GHCR-Image funktioniert die Update-Prüfung
> normal.

## Repository

- GitHub: <https://github.com/gottschalkfelix4-source/chatgpt-unraid>
- GHCR-Image: `ghcr.io/gottschalkfelix4-source/chatgpt-unraid:latest`
- Paket: <https://github.com/gottschalkfelix4-source/chatgpt-unraid/pkgs/container/chatgpt-unraid>

## Troubleshooting

**Container läuft, aber die App startet nicht**

```bash
docker logs -f chatgpt
docker exec -it chatgpt ps aux | grep -i chatgpt
```

Häufige Ursachen:

- Electron-Sandbox-Probleme: Im Image wird bereits `--no-sandbox` verwendet.
- Wenn Electron wegen Docker-seccomp abstürzt, in der Compose-Datei
  `security_opt: [seccomp:unconfined]` aktivieren.
- Wayland-Probleme: `PIXELFLUX_WAYLAND=false` (Standard) verwenden.

**Login-Browser öffnet sich nicht**

Im Container ist Firefox ESR installiert und wird beim Start automatisch als
Standardbrowser eingerichtet. Falls es trotzdem nicht klappt, im xterm ausführen:

```bash
xdg-settings set default-web-browser firefox-esr.desktop
```

Danach die Anmeldung erneut starten. Alternativ Firefox manuell öffnen und
den Login abschließen.

**Nach dem Browser-Login passiert nichts**

Firefox fragt beim Rücksprung auf den `codex://`-Link möglicherweise, ob die
ChatGPT-App geöffnet werden darf. Diese Bestätigung mit **Link öffnen** bzw.
**ChatGPT öffnen** beantworten. Danach sollte die App angemeldet sein.

**Der Dot zeigt den Computer als „Offline“**

- Läuft der Container? `docker ps | grep chatgpt`
- Ist die ChatGPT-App im Container geöffnet und mit dem richtigen Konto angemeldet?
- Hat der Container Internetzugang (Outbound 443)?
- Bei Workspace-Konten: Ist Local Computer Access für Dots freigegeben?

**Schwarzer Bildschirm / keine Verbindung**

- `https://` statt `http://` verwenden (Port 3001).
- Selbstsigniertes Zertifikat bestätigen.
- Prüfen, ob Port 3001 im unRAID-Firewall/Switch erreichbar ist.

**Berechtigungsprobleme bei `/config`**

`PUID=99` und `PGID=100` sind die unRAID-Standardwerte. Bei abweichenden
Benutzern entsprechend anpassen.

**Autostart zurücksetzen**

Die Autostart-Dateien werden nur beim ersten Start nach `/config` kopiert.
Zum Zurücksetzen:

```bash
rm -f /mnt/user/appdata/chatgpt/.config/openbox/autostart
docker restart chatgpt
```

## Dateien

| Datei | Zweck |
|---|---|
| `Dockerfile` | Debian-13-Image, installiert offizielles ChatGPT-`.deb` |
| `docker-compose.yml` | unRAID-Startkonfiguration (Ports, Volumes, PUID/PGID) |
| `root/usr/local/bin/chatgpt-start` | Start-Wrapper mit Electron-Flags |
| `root/defaults/autostart*` | Start der App in der Selkies-Sitzung |
| `root/defaults/menu*.xml` | Rechtsklick-Menü mit ChatGPT, Terminal, Firefox |
| `unraid/install.sh` | Einzeiler-Installer: lädt Image und installiert Template |
| `unraid/chatgpt-unraid.xml` | unRAID-Container-Template |
| `unraid/icon.svg` | Template-Icon |
| `.github/workflows/build.yml` | Baut das `linux/amd64`-Image und pusht es nach GHCR |

## Quellen

- OpenAI: ChatGPT-Desktop-App für Linux
  <https://developers.openai.com/codex/linux/linux-app>
- LinuxServer.io Selkies-Basisimage
  <https://docs.linuxserver.io/images/docker-baseimage-selkies/>
