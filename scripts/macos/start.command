#!/usr/bin/env bash
# ============================================================================
#  mrtklib-quickstart  -  macOS entry point
#
#  Starts the mrtklib-docker-ui container and opens the UI in a browser, which
#  then opens the receiver's serial port (Web Serial API). Run from Terminal,
#  without sudo:  ./scripts/macos/start.command
#  The .command extension also makes it start in Terminal on a double-click.
# ============================================================================
exec bash "$(dirname "${BASH_SOURCE[0]}")/lib/start-browser.sh"
