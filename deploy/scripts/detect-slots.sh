#!/usr/bin/env bash
# Detects active Blue/Green slot from Nginx symlink and prints ACTIVE_SLOT & TARGET_SLOT
set -euo pipefail

ACTIVE_LINK="${NGINX_ACTIVE_LINK:-/etc/nginx/ticketflow/active-upstream.conf}"

if [[ ! -L "${ACTIVE_LINK}" ]]; then
  echo "ERROR: Active upstream symlink not found at ${ACTIVE_LINK}" >&2
  exit 1
fi

TARGET_FILE="$(readlink -f "${ACTIVE_LINK}")"
if [[ "${TARGET_FILE}" == *"upstream-blue.conf" ]]; then
  echo "ACTIVE_SLOT=blue"
  echo "TARGET_SLOT=green"
  echo "TARGET_API_PORT=5002"
  echo "TARGET_WEB_PORT=5102"
  echo "ACTIVE_API_PORT=5001"
elif [[ "${TARGET_FILE}" == *"upstream-green.conf" ]]; then
  echo "ACTIVE_SLOT=green"
  echo "TARGET_SLOT=blue"
  echo "TARGET_API_PORT=5001"
  echo "TARGET_WEB_PORT=5101"
  echo "ACTIVE_API_PORT=5002"
else
  echo "ERROR: Unrecognized upstream target: ${TARGET_FILE}" >&2
  exit 1
fi
