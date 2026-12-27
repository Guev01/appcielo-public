#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROJECT_PATH="${PROJECT_DIR}/AppCielo.xcodeproj"
SCHEME="AppCielo"
CONFIGURATION="${APPCIELO_CONFIGURATION:-Debug}"
DERIVED_DATA="${PROJECT_DIR}/.build"
BUNDLE_ID="com.cilindron.appcielo"

# Configuración por variables de entorno (sin datos personales embebidos)
# Ejemplo:
#   APPCIELO_DEVICE_ID="<id-devicectl>" \
#   APPCIELO_DEVICE_UDID="<udid-hardware>" \
#   APPCIELO_TEAM_ID="<team-id>" \
#   bash AppCielo/scripts/instalar.sh
DEVICE_ID="${APPCIELO_DEVICE_ID:-}"
DEVICE_UDID="${APPCIELO_DEVICE_UDID:-}"
TEAM_ID="${APPCIELO_TEAM_ID:-}"

if [[ -z "${DEVICE_ID}" || -z "${DEVICE_UDID}" ]]; then
  mkdir -p "${DERIVED_DATA}"
  DEVICES_JSON="${DERIVED_DATA}/devices.json"
  if xcrun devicectl list devices --json-output "${DEVICES_JSON}" >/dev/null 2>&1; then
    read -r DETECTED_ID DETECTED_UDID < <(python3 -c '
import json, sys
try:
    data = json.load(open(sys.argv[1]))
    for d in data.get("result", {}).get("devices", []):
        hw = d.get("hardwareProperties", {})
        conn = d.get("connectionProperties", {})
        if hw.get("platform") == "iOS" and conn.get("tunnelState") in ("connected", "available", None):
            state = d.get("visibilityClass") or ""
            ident = d.get("identifier", "")
            udid = hw.get("udid", "")
            if ident and udid:
                print(ident, udid)
                break
except Exception:
    pass
' "${DEVICES_JSON}" || true)
    DEVICE_ID="${DEVICE_ID:-${DETECTED_ID:-}}"
    DEVICE_UDID="${DEVICE_UDID:-${DETECTED_UDID:-}}"
  fi
fi

if [[ -z "${DEVICE_ID}" || -z "${DEVICE_UDID}" ]]; then
  echo "ERROR: Define APPCIELO_DEVICE_ID y APPCIELO_DEVICE_UDID (consulta 'xcrun devicectl list devices')." >&2
  exit 1
fi

TEAM_ARGS=()
if [[ -n "${TEAM_ID}" ]]; then
  TEAM_ARGS+=(DEVELOPMENT_TEAM="${TEAM_ID}")
fi

echo "==> [1/5] Verificando dispositivo conectado (${DEVICE_ID})..."
xcrun devicectl list devices | grep -E "${DEVICE_ID}|Identifier" || true

echo "==> [2/5] Compilando y firmando ${SCHEME} (${CONFIGURATION})..."
xcodebuild \
  -project "${PROJECT_PATH}" \
  -scheme "${SCHEME}" \
  -configuration "${CONFIGURATION}" \
  -destination "id=${DEVICE_UDID}" \
  -derivedDataPath "${DERIVED_DATA}" \
  "${TEAM_ARGS[@]}" \
  -allowProvisioningUpdates \
  build

APP_PATH="${DERIVED_DATA}/Build/Products/${CONFIGURATION}-iphoneos/AppCielo.app"
if [[ ! -d "${APP_PATH}" ]]; then
  echo "ERROR: No se encontró el paquete compilado en ${APP_PATH}" >&2
  exit 1
fi

echo "==> [3/5] Firma y perfil embebido:"
shasum -a 256 "${APP_PATH}/AppCielo"
if [[ -f "${APP_PATH}/embedded.mobileprovision" ]]; then
  security cms -D -i "${APP_PATH}/embedded.mobileprovision" 2>/dev/null \
    | plutil -extract ExpirationDate raw - 2>/dev/null \
    | xargs -I{} echo "Expiración de perfil: {}" || true
fi

echo "==> [4/5] Instalando en dispositivo ${DEVICE_ID}..."
xcrun devicectl device install app \
  --device "${DEVICE_ID}" \
  "${APP_PATH}"

echo "==> [5/5] Verificando instalación y lanzando ${BUNDLE_ID}..."
xcrun devicectl device info apps \
  --device "${DEVICE_ID}" \
  --bundle-id "${BUNDLE_ID}"

xcrun devicectl device process launch \
  --device "${DEVICE_ID}" \
  "${BUNDLE_ID}"

echo "==> Listo: ${BUNDLE_ID} instalado, verificado y en ejecución."
