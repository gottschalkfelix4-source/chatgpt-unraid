#!/bin/bash
# unRAID installer for the ChatGPT Desktop container.
# Pulls the prebuilt image (or builds it locally as a fallback) and installs
# the unRAID template.
set -euo pipefail

REPO="gottschalkfelix4-source/chatgpt-unraid"
BRANCH="main"
IMAGE="ghcr.io/gottschalkfelix4-source/chatgpt-unraid:latest"
TEMPLATE_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}/unraid/chatgpt-unraid.xml"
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

echo "==> Lade Template ..."
curl -fsSL --retry 3 "${TEMPLATE_URL}" -o "${tmpdir}/chatgpt-unraid.xml"

echo "==> Lade Image ${IMAGE} ..."
if ! docker pull "${IMAGE}"; then
    echo "==> Pull fehlgeschlagen, baue Image lokal ..."
    mkdir -p "${tmpdir}/src"
    curl -fsSL --retry 3 "https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz" \
        | tar -xz -C "${tmpdir}/src" --strip-components=1
    docker build -t "${IMAGE}" "${tmpdir}/src"
fi

echo "==> Installiere unRAID-Template ..."
mkdir -p "${TEMPLATE_DIR}"
cp "${tmpdir}/chatgpt-unraid.xml" "${TEMPLATE_FILE}"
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
