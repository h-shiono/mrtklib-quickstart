# Install (Windows)

<!-- Installing the prerequisites on Windows: WSL (no distribution) and Docker
     Desktop. Nothing else is needed on the default (Browser serial) path;
     Ubuntu, usbipd-win and RxTools belong to 40-usbipd-windows / 80-appendix. -->

The steps in this guide need two things: **WSL** and **Docker Desktop**.
You do not need to install a receiver driver or any Septentrio tools.

## WSL {#sec-win-wsl2}

First install the Windows Subsystem for Linux (WSL), which Docker Desktop uses.

### Run PowerShell as administrator {#sec-win-wsl2-powershell}

Search for `PowerShell` from the Windows Start menu, right-click it, and click "Run as administrator".

![](../assets/img/windows/power-shell-run-as-admin.png)

When the screen displays "Do you want to allow this app to make changes to your device?", select "Yes".

### Install WSL {#sec-win-wsl2-install}

Enter the following command to install WSL.

```powershell
wsl --install --no-distribution
```

When the installation completes, restart the computer.

!!! note "Note"

    `--no-distribution` installs WSL itself without a Linux distribution such as Ubuntu.
    Docker Desktop provides its own distribution (`docker-desktop`), so the steps in this guide do not need a Linux distribution installed.

    If you use the method in [Passing the receiver into the container with usbipd-win (Windows)](40-usbipd-windows.md), you need to install Ubuntu.

This completes the installation of WSL.

## Docker Desktop {#sec-win-docker-desktop}

Install Docker Desktop.

### Download Docker Desktop {#sec-win-docker-desktop-download}

From [https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/), download `Docker Desktop for Windows - AMD64`.

![](../assets/img/docker-desktop-download.png)

### Install Docker Desktop {#sec-win-docker-desktop-install}

Run the downloaded `Docker Desktop Installer`.

![](../assets/img/windows/install-docker-desktop.png)

If needed, choose either `All-users installation` or `Per-user installation`.
To create a shortcut on the desktop, check `Add shortcut to desktop`.

`Per-user installation` installs without administrator privileges.
If you choose `All-users installation`, you will be prompted for administrator privileges; when the screen displays "Do you want to allow this app to make changes to your device?", select "Yes".

!!! note "Note"

    The steps in this guide were verified with `Per-user installation`.

    If the installer stops with a message telling you to install WSL first, check that you have completed [Install WSL](#sec-win-wsl2-install) and restarted.

When the installation completes, the following screen is displayed; click `Close and restart` to restart the PC.

![](../assets/img/windows/install-docker-desktop-complete.png)

### Launch Docker Desktop for the first time {#sec-win-docker-desktop-first-run}

After restarting, launch Docker Desktop, for example from the shortcut created on the desktop.

On first launch, you are asked to agree to the subscription service agreement; review the content and click "Accept".

![](../assets/img/windows/docker-subscription-service-agreement.png)

When Docker Desktop starts, the `Welcome to Docker` screen is displayed.
Here, click `Skip` to skip it.

![](../assets/img/windows/welcome-to-docker.png)

### Check that Docker Desktop works {#sec-win-docker-backend}

Click the `^` on the taskbar to show the hidden icons, and hover over the 🐳 icon.
If it shows `Docker Desktop Running`, Docker Desktop has started correctly.

This completes the installation of Docker Desktop.

## Web browser {#sec-win-browser}

In this guide, the web browser opens the receiver's USB serial port (Web Serial).
Use a web browser that supports Web Serial.

- **Microsoft Edge** — comes with Windows, so there is nothing more to install. The steps in this guide were verified with Microsoft Edge.
- **Google Chrome**
- **Firefox** — supports Web Serial in versions released since May 2026.

!!! note "Note"

    The startup script (`start.bat`) opens the MRTKLIB Console in Microsoft Edge.
    To use another browser, open `http://localhost:8080` in that browser.

## Next steps

- Go to [Run (Windows)](30-run-windows.md)
- If it doesn't work → [Troubleshooting](90-troubleshooting.md)
