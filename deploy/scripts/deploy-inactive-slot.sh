#!/usr/bin/env bash
# Deploys API + Angular into the INACTIVE slot and verifies /health/ready with bounded timeout
set -euo pipefail

COMPOSE_FILE="${1:?Path to docker-compose.slot.yml required}"
: "${TICKETFLOW_SLOT:?blue or green}"
: "${API_PORT:?5001 or 5002}"
: "${WEB_PORT:?5101 or 5102}"
: "${API_IMAGE:?API image digest required}"
: "${WEB_IMAGE:?WEB image digest required}"
: "${TICKETFLOW_VERSION:?release tag required}"
: "${TF_APP_PASSWORD:?TF_APP_PASSWORD required}"
: "${CONFIG_DIR:?runtime config dir required}"

PROJECT_NAME="ticketflow-${TICKETFLOW_SLOT}"
echo "Deploying ${TICKETFLOW_VERSION} into INACTIVE slot '${TICKETFLOW_SLOT}' (API:${API_PORT}, WEB:${WEB_PORT})..."

docker compose -p "${PROJECT_NAME}" -f "${COMPOSE_FILE}" pull
docker compose -p "${PROJECT_NAME}" -f "${COMPOSE_FILE}" up -d --remove-orphans

echo "Polling http://127.0.0.1:${API_PORT}/health/ready (max 30 attempts x 2s = 60s)..."
MAX_ATTEMPTS=30
for i in $(seq 1 "${MAX_ATTEMPTS}"); do
  BODY="$(curl -sS --max-time 5 "http://127.0.0.1:${API_PORT}/health/ready" || true)"
  if echo "${BODY}" | grep -q '"status":"Healthy"'; then
    echo "Slot ${TICKETFLOW_SLOT} is Healthy on attempt ${i}: ${BODY}"
    # Warm-up requests before any cutover
    for _ in 1 2 3; do
      curl -fsS --max-time 5 "http://127.0.0.1:${API_PORT}/api/orders" > /dev/null
    done
    echo "Warm-up completed for slot ${TICKETFLOW_SLOT}."
    exit 0
  fi
  echo "Attempt ${i}/${MAX_ATTEMPTS}: not ready yet (${BODY:-no response})..."
  sleep 2
done

echo "ERROR: Slot ${TICKETFLOW_SLOT} failed readiness probe within timeout!" >&2
docker compose -p "${PROJECT_NAME}" -f "${COMPOSE_FILE}" logs --tail=50 api >&2 || true
exit 1
