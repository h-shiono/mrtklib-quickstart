#!/usr/bin/env bash
# ============================================================================
#  stop-container.sh  -  stop and remove the mrtklib-docker-ui container
#
#  Idempotency: if the container does not exist, do nothing.
# ============================================================================
set -euo pipefail

LIB=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=common.sh
source "$LIB/common.sh"

step 'Stopping the mrtklib-docker-ui container'

check_docker || fail "$DOCKER_SYMPTOM" "$DOCKER_NEXT"

if [[ -z $(docker ps -aq --filter "name=^$CONTAINER_NAME\$") ]]; then
    ok "Container '$CONTAINER_NAME' not found; nothing to stop"
    exit 0
fi

docker rm -f "$CONTAINER_NAME" >/dev/null ||
    fail "Failed to stop/remove '$CONTAINER_NAME'" "Run 'docker rm -f $CONTAINER_NAME' manually"

ok "Container '$CONTAINER_NAME' stopped and removed"
