# macOS launch scripts (maintainer technical notes)

Participant-facing instructions live in [`docs/ja/31-run-macos.md`](../../docs/ja/31-run-macos.md).
This file is for **people who edit the scripts**.

| File | Responsibility |
|------|----------------|
| `start.command` | Entry point (Terminal or double-click); runs `lib/start-browser.sh` |
| `stop.command` | Teardown; runs `lib/stop-container.sh` |
| `lib/common.sh` | Shared constants, `PATH` for Docker Desktop's commands, output helpers, and receiver detection by USB id |
| `lib/start-browser.sh` | Prerequisite checks, `docker run` with no device, wait for the UI, open it in Chrome or Edge |
| `lib/stop-container.sh` | Stop and remove the container |

- The container name, image and ports must match `scripts/windows/lib/common.ps1`.
- Docker Desktop for Mac has no serial / `--device` passthrough: containers run
  in a VM that does not see the Mac's USB devices. The browser opens the
  receiver instead.
- Keep the scripts compatible with **bash 3.2**, the version macOS ships.
- `start.command` and `stop.command` need the execute bit (tracked by git).
- Gatekeeper blocks a double-click on files a browser downloaded (quarantine
  attribute). The guide therefore uses `git clone` (or `curl`), which does not set it.

Verified on macOS 27.3 (Apple silicon) with a mosaic-G5 and Google Chrome.
Not tested on an Intel Mac.
