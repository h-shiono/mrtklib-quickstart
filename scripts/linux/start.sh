#!/usr/bin/env bash
# ============================================================================
#  mrtklib-quickstart  -  Linux entry point
#
#  Starts the mrtklib-docker-ui container and opens the UI in a browser, which
#  then opens the receiver's serial port (Web Serial API). Run from a terminal,
#  without sudo:  ./scripts/linux/start.sh
# ============================================================================
exec bash "$(dirname "${BASH_SOURCE[0]}")/lib/start-browser.sh"
