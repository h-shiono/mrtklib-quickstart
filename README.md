# mrtklib-quickstart

**Experience real-time PPP positioning with MADOCA-PPP** using a Septentrio
mosaic-G5 receiver and [MRTKLIB](https://github.com/h-shiono/MRTKLIB) — packaged
so it runs even if you are not comfortable with Docker.

📖 **Documentation site**: <https://h-shiono.github.io/mrtklib-quickstart/>
(日本語 / English)

This repository wraps
[mrtklib-docker-ui](https://github.com/h-shiono/mrtklib-docker-ui) with
OS-specific launch / first-run scripts (Windows / macOS / Linux) and the
OS-independent teaching material, all in one place. A single `start` script
launches the container and opens the web UI, where you connect and configure the
receiver.

## What you'll need

**Hardware**

- Septentrio **mosaic-G5 P6** evaluation kit
- A full-band GNSS antenna (e.g. Yokowo YOZ-52728), placed with a clear sky view
- A USB cable to connect the receiver to the host PC

**Software**

- Windows 11, macOS, or Ubuntu 26.04 LTS
- Windows: Docker Desktop, with WSL installed first
- macOS: Docker Desktop and Google Chrome
- Linux: Docker Engine and Google Chrome

On Windows nothing beyond WSL and Docker Desktop is needed: no receiver driver, and no usbipd-win unless
you choose that optional path — see the install chapter for your OS.

## How it works

```mermaid
flowchart LR
  gps((GPS)) -.-> ant(GNSS Antenna)
  glo((GLO)) -.-> ant
  gal((GAL)) -.-> ant
  bds((BDS)) -.-> ant
  qzs((QZS)) -.-> ant

  ant -- RF --> rcv(mosaic-G5 P6)
  rcv -- "USB Serial<br/>(SBF)" --> ui

  subgraph Host
    ui["Web UI<br/>(Web browser)"]
    subgraph Docker
      engine["MRTKLIB Engine"]
    end
    ui <--> engine
  end

  ui -.- user((User))
```

The receiver observes GPS / GLONASS / Galileo / BeiDou / QZSS and outputs the raw
measurements plus the QZSS L6 corrections as SBF. The web browser reads the
receiver's USB serial port and passes the data to MRTKLIB (in Docker), which
computes the PPP solution; the web UI shows the result.

---

## Who are you? (routing for three audiences)

### 1. Participant — "I just want it to run"

Run the script for your OS. See the docs for detailed steps.

| OS | File to run | Steps |
|----|-------------|-------|
| Windows | [`scripts/windows/start.bat`](scripts/windows/start.bat) | [Windows guide](docs/en/30-run-windows.md) |
| macOS | [`scripts/macos/start.command`](scripts/macos/start.command) | [macOS guide](docs/en/31-run-macos.md) |
| Linux | [`scripts/linux/start.sh`](scripts/linux/start.sh) | [Linux guide](docs/en/32-run-linux.md) |

On Windows, `start.bat` starts the container and opens the UI in Microsoft Edge;
the browser then opens the receiver's COM port (Web Serial API), so nothing beyond
WSL and Docker Desktop is installed. For long unattended sessions,
[`start-usbipd.bat`](scripts/windows/start-usbipd.bat) passes the receiver into
the container instead ([guide](docs/en/40-usbipd-windows.md)).

On macOS, `start.command` works the same way with Google Chrome; Safari cannot
open the receiver ([install guide](docs/en/21-install-macos.md)).

On Linux, `start.sh` works the same way with Google Chrome. Your user must be in
the `docker` and `dialout` groups ([install guide](docs/en/22-install-linux.md)).

### 2. Learner — "I want to understand how it works"

📖 **[Documentation site](https://h-shiono.github.io/mrtklib-quickstart/)**
(Zensical, published to GitHub Pages)

- Overview / big picture → [`docs/en/00-overview.md`](docs/en/00-overview.md)
- About MADOCA-PPP: where it sits and why it converges → [`docs/en/10-concepts.md`](docs/en/10-concepts.md)
- How to read the UI (convergence) → [`docs/en/50-using-ui.md`](docs/en/50-using-ui.md)

> The docs are bilingual (`docs/en/` / `docs/ja/`) and served from one site;
> use the language selector in the header to switch.
>
> To preview locally: `uv sync && uv run zensical serve`

### 3. Maintainer — "I want to fix the scripts"

See the technical notes for each script group.

- [`scripts/windows/README.md`](scripts/windows/README.md)
- [`scripts/macos/README.md`](scripts/macos/README.md)
- [`scripts/linux/README.md`](scripts/linux/README.md)

---

## Repository layout

```
mrtklib-quickstart/
├─ README.md              # this entry point
├─ scripts/               # OS-specific launch/setup scripts (the shell)
│  ├─ windows/
│  ├─ macos/
│  └─ linux/
├─ docs/                  # OS-independent body text (the substance); bilingual (en/ ja/)
├─ mkdocs.yml             # documentation site config (read by Zensical)
├─ pyproject.toml         # docs toolchain, locked in uv.lock
├─ .github/workflows/     # CI for building and publishing the docs
└─ .gitignore
```

## License

See [LICENSE](LICENSE).
