#!/usr/bin/env bash
# ============================================================================
#  stop.sh  -  tear down (counterpart to start.sh): stop/remove the container
# ============================================================================
exec bash "$(dirname "${BASH_SOURCE[0]}")/lib/stop-container.sh"
