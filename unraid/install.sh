#!/bin/bash
# unRAID installer for the ChatGPT Desktop container.
# Builds the image locally and installs the unRAID template.
set -euo pipefail

REPO="gottschalkfelix4-source/chatgpt-unraid"
BRANCH="main"
IMAGE="chatgpt-desktop:latest"
TEMPLATE_DIR="/boot/config/plugins/dockerMan/templates-user"
TEMPLATE_FILE="${TEMPLATE_DIR}/chatgpt-unraid.xml"

if [ "$(id -u)" -ne 0 ]; then
    echo "Bitte als root auf unRAID ausführen." >&2
    exit 1
fi

if [ ! -d /boot/config ]; then
    echo "Das sieht nicht nach unRAID aus (/boot/config fehlt)." >&2
    exit 1
fi

for cmd in curl tar docker; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Fehlendes Kommando: ${cmd}" >&2
        exit 1
    fi
done

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

echo "==> Lade Projekt ..."
curl -fsSL "https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz" \
    | tar -xz -C "${tmpdir}" --strip-components=1

echo "==> Baue Image ${IMAGE} (das kann einige Minuten dauern) ..."
docker build -t "${IMAGE}" "${tmpdir}"

echo "==> Installiere unRAID-Template ..."
mkdir -p "${TEMPLATE_DIR}"
cp "${tmpdir}/unraid/chatgpt-unraid.xml" "${TEMPLATE_FILE}"
chmod 0644 "${TEMPLATE_FILE}"

echo
echo "Fertig."
echo "Template: ${TEMPLATE_FILE}"
echo
echo "Nächste Schritte:"
echo "  1. unRAID WebUI -> Docker -> Add Container"
echo "  2. Template 'ChatGPT-Desktop' auswählen"
echo "  3. PASSWORD ändern und Apply"
echo "  4. https://<unraid-ip>:3001 öffnen (Benutzer: abc)"
