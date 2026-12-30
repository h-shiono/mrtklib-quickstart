# Linux launch scripts (maintainer technical notes)

Participant-facing instructions live in [`docs/ja/32-run-linux.md`](../../docs/ja/32-run-linux.md).
This file is for **people who edit the scripts**.

| File | Responsibility |
|------|----------------|
| `start.sh` | Entry point; runs `lib/start-browser.sh` |
| `stop.sh` | Teardown; runs `lib/stop-container.sh` |
| `lib/common.sh` | Shared constants, output helpers, the Docker access check, and receiver detection by USB id |
| `lib/start-browser.sh` | Prerequisite checks, `docker run` with no device, wait for the UI, open it in a browser |
| `lib/stop-container.sh` | Stop and remove the container |

- The container name, image and ports must match `scripts/windows/lib/common.ps1`.
- No script uses `sudo`: missing permissions are reported with the command to run.
- Receiver problems are warnings, not errors: its port is only opened later, by the browser.

## TODO

- [ ] Verify the Firefox snap with a receiver, and the warning shown when the
      user is not in `dialout`. (Verified on Ubuntu 26.04: detection, and Chrome
      opening the port with ModemManager running.)
- [ ] Passing the receiver into the container with `--device`. Pin the SBF node
      to `/dev/ttyACM0` inside the container, as `run-container.ps1` does.
