#!/bin/sh
# Sets the balenaOS device hostname via the supervisor API.
# Replaces the previous dependency on bh.cr/g_tomas_migone1/hostname-* (a personal
# registry) with an inlined implementation so we control the supply chain.
#
# Requires the service to have:  io.balena.features.supervisor-api: 1
# Env vars: SET_HOSTNAME (required), BALENA_SUPERVISOR_ADDRESS, BALENA_SUPERVISOR_API_KEY

set -eu

: "${SET_HOSTNAME:?SET_HOSTNAME must be set}"
: "${BALENA_SUPERVISOR_ADDRESS:?BALENA_SUPERVISOR_ADDRESS must be set}"
: "${BALENA_SUPERVISOR_API_KEY:?BALENA_SUPERVISOR_API_KEY must be set}"

endpoint="${BALENA_SUPERVISOR_ADDRESS}/v1/device/host-config?apikey=${BALENA_SUPERVISOR_API_KEY}"

current=$(curl -sf "$endpoint" | jq -r '.network.hostname // ""')

if [ "$current" = "$SET_HOSTNAME" ]; then
  echo "Hostname already set to '$SET_HOSTNAME', nothing to do."
  exit 0
fi

echo "Setting hostname to '$SET_HOSTNAME' (was '$current')..."
curl -sf -X PATCH \
  -H "Content-Type: application/json" \
  --data "{\"network\":{\"hostname\":\"${SET_HOSTNAME}\"}}" \
  "$endpoint"
echo
echo "Hostname set. Device reboot is required for change to take effect."
