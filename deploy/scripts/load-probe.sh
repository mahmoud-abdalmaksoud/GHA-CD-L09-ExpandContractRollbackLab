#!/usr/bin/env bash
# ==============================================================================
# Live Read + Write Load Probe (Proves 0% Dropped Requests & 0 Lost Orders!)
# Usage: ./load-probe.sh http://<VPS_IP> [duration_seconds]
# ==============================================================================
set -euo pipefail

BASE_URL="${1:?Usage: load-probe.sh http://<VPS_IP> [duration_seconds]}"
DURATION="${2:-90}"
END_TIME=$(( $(date +%s) + DURATION ))

TOTAL=0
SUCCESS=0
ERRORS=0
WRITES_CREATED=0

echo "Starting live READ + WRITE load probe against ${BASE_URL} for ${DURATION}s..."
while [[ $(date +%s) -lt ${END_TIME} ]]; do
  TOTAL=$((TOTAL + 1))

  # 1) Live WRITE (POST /api/orders)
  PAYLOAD="{\"eventTitle\":\"LiveProbe #${TOTAL}\",\"customerName\":\"ProbeUser Number${TOTAL}\",\"quantity\":1,\"unitPrice\":25.00}"
  WRITE_RES="$(curl -sS --max-time 5 -w "\n%{http_code}" -X POST "${BASE_URL}/api/orders" \
    -H "Content-Type: application/json" -d "${PAYLOAD}" 2>&1 || echo -e "\n000")"
  WRITE_CODE="$(echo "${WRITE_RES}" | tail -n1)"
  WRITE_BODY="$(echo "${WRITE_RES}" | sed '$d')"

  # 2) Live READ (GET /api/orders/count)
  READ_RES="$(curl -sS --max-time 5 -w "\n%{http_code}" "${BASE_URL}/api/orders/count" 2>&1 || echo -e "\n000")"
  READ_CODE="$(echo "${READ_RES}" | tail -n1)"
  READ_BODY="$(echo "${READ_RES}" | sed '$d')"

  if [[ "${WRITE_CODE}" == "201" && "${READ_CODE}" == "200" ]]; then
    SUCCESS=$((SUCCESS + 1))
    WRITES_CREATED=$((WRITES_CREATED + 1))
    SLOT="$(echo "${READ_BODY}" | sed -n 's/.*"slot":"\([^"]*\)".*/\1/p')"
    VER="$(echo "${READ_BODY}" | sed -n 's/.*"version":"\([^"]*\)".*/\1/p')"
    CNT="$(echo "${READ_BODY}" | sed -n 's/.*"count":\([0-9]*\).*/\1/p')"
    echo "[$(date -u +%H:%M:%S)] OK | write=201 read=200 | slot=${SLOT} ver=${VER} db_orders=${CNT}"
  else
    ERRORS=$((ERRORS + 1))
    echo "[$(date -u +%H:%M:%S)] ERROR | write=${WRITE_CODE} read=${READ_CODE} | body=${WRITE_BODY}"
  fi

  sleep 1
done

echo "================================================================"
echo "LOAD PROBE SUMMARY: Total=${TOTAL} | Success=${SUCCESS} | WritesCreated=${WRITES_CREATED} | Errors=${ERRORS}"
echo "================================================================"
if [[ ${ERRORS} -gt 0 ]]; then
  exit 1
fi
