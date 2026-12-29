#!/usr/bin/env bash
# ============================================================================
#  stop.command  -  tear down (counterpart to start.command): stop/remove the
#                   container
# ============================================================================
exec bash "$(dirname "${BASH_SOURCE[0]}")/lib/stop-container.sh"
