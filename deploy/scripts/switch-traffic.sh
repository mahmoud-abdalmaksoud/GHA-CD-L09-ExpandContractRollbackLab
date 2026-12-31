#!/usr/bin/env bash
# Atomic Nginx Blue-Green Switch (verifies target health + nginx -t before reload!)
set -euo pipefail

TARGET_SLOT="${1:?Usage: switch-traffic.sh <blue|green> <release_tag>}"
RELEASE_TAG="${2:-unknown}"
NGINX_DIR="${NGINX_DIR:-/etc/nginx/ticketflow}"
ACTIVE_LINK="${NGINX_DIR}/active-upstream.conf"
LOG_FILE="${DEPLOY_LOG_FILE:-/opt/ticketflow/logs/deployments.log}"

if [[ "${TARGET_SLOT}" == "blue" ]]; then
  TARGET_PORT=5001
elif [[ "${TARGET_SLOT}" == "green" ]]; then
  TARGET_PORT=5002
else
  echo "ERROR: Invalid slot '${TARGET_SLOT}'. Must be blue or green." >&2
  exit 1
fi

echo "[1/4] Verifying target slot '${TARGET_SLOT}' (127.0.0.1:${TARGET_PORT}) is Healthy before cutover..."
HEALTH="$(curl -fsS --max-time 5 "http://127.0.0.1:${TARGET_PORT}/health/ready")"
if ! echo "${HEALTH}" | grep -q '"status":"Healthy"'; then
  echo "ABORT: Target slot ${TARGET_SLOT} is NOT Healthy: ${HEALTH}" >&2
  exit 1
fi

PREV_TARGET="$(readlink -f "${ACTIVE_LINK}" || true)"
NEW_TARGET="${NGINX_DIR}/upstream-${TARGET_SLOT}.conf"

echo "[2/4] Atomically pointing ${ACTIVE_LINK} -> ${NEW_TARGET}"
ln -sfn "${NEW_TARGET}" "${ACTIVE_LINK}"

echo "[3/4] Validating Nginx config via nginx -t..."
if ! sudo /usr/sbin/nginx -t; then
  echo "CRITICAL: nginx -t FAILED! Reverting symlink to ${PREV_TARGET}" >&2
  if [[ -n "${PREV_TARGET}" ]]; then
    ln -sfn "${PREV_TARGET}" "${ACTIVE_LINK}"
  fi
  exit 1
fi

echo "[4/4] Gracefully reloading Nginx..."
sudo /usr/bin/systemctl reload nginx

mkdir -p "$(dirname "${LOG_FILE}")"
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) | slot=${TARGET_SLOT} | release=${RELEASE_TAG} | action=traffic_switch" >> "${LOG_FILE}"
echo "Traffic successfully switched to slot '${TARGET_SLOT}' (${RELEASE_TAG})."
