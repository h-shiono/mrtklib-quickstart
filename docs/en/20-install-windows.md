# Install (Windows)

<!-- Installing the prerequisites on Windows: WSL (no distribution), then Docker
     Desktop from the Microsoft Store. Verified on a freshly reset PC: without
     WSL the Store install completes and shows "Docker Desktop Running", but no
     container ever starts (docker run hangs), so WSL comes first and the check
     at the end runs a container. The docker.com installer is kept at the end of
     the page. Ubuntu, usbipd-win and RxTools belong to 40-usbipd-windows /
     80-appendix. -->

The steps in this guide need two things: **WSL** and **Docker Desktop**.
You do not need to install a receiver driver or any Septentrio tools.

## WSL {#sec-win-wsl2}

First install the Windows Subsystem for Linux (WSL), which Docker Desktop uses.

### Run PowerShell as administrator {#sec-win-wsl2-powershell}

Search for `Windows PowerShell` from the Windows Start menu, and click "Run as administrator".

![](../assets/img/windows/powershell-run-as-admin.png)

When the screen displays "Do you want to allow this app to make changes to your device?", select "Yes".

### Install WSL {#sec-win-wsl2-install}

Enter the following command to install WSL.

```powershell
wsl --install --no-distribution
```

When the installation completes, restart the computer.

!!! note "Note"

    `--no-distribution` installs WSL itself without a Linux distribution.

    If you use the method in [Passing the receiver into the container with usbipd-win (Windows)](40-usbipd-windows.md), you need to install a Linux distribution (Ubuntu).

!!! warning "Warning"

    Docker Desktop installs and starts even when WSL is not installed.
    In that state, however, no container starts, and `start.bat` stops partway and never finishes. Always install WSL first.

This completes the installation of WSL.

## Docker Desktop {#sec-win-docker-desktop}

Install Docker Desktop from the Microsoft Store.

### Install Docker Desktop {#sec-win-docker-desktop-download}

Open the Microsoft Store, search for `Docker Desktop`, and click "Install" (「インストール」 in the screenshot below).

![](../assets/img/windows/docker-desktop-msstore.png)

There is nothing to choose during the installation.

!!! note "Note"

    If you cannot use the Microsoft Store, install with the steps in [(Reference) Using the installer from the official site](#sec-win-docker-desktop-official).

### Launch Docker Desktop for the first time {#sec-win-docker-desktop-first-run}

When the installation completes, click "Open" (「開く」) in the Microsoft Store to launch Docker Desktop.
From the second time on, you can launch it from the Start menu.

The `Welcome to Docker` screen is displayed and asks whether you want to sign in.
The steps in this guide do not need you to sign in, so click `Skip`.

![](../assets/img/windows/docker-desktop-welcome.png)

### Check that Docker Desktop works {#sec-win-docker-backend}

Click the `^` on the taskbar to show the hidden icons, and hover over the 🐳 icon.
If it shows `Docker Desktop Running`, Docker Desktop has started.

Next, check that a container actually starts.
Launch `PowerShell` from the Start menu (administrator privileges are not needed) and enter the following command.

```powershell
docker run --rm hello-world
```

If it prints `Hello from Docker!` as below and returns to the prompt, Docker Desktop works correctly.

```text
Hello from Docker!
This message shows that your installation appears to be working correctly.
...
```

!!! warning "Warning"

    If it stops at `Status: Downloaded newer image for hello-world:latest` and goes no further, WSL is not installed.
    Interrupt it with `Ctrl` + `C`, complete [Install WSL](#sec-win-wsl2-install) and restart, then check again.

This completes the installation of Docker Desktop.

## Web browser {#sec-win-browser}

In this guide, the web browser opens the receiver's USB serial port (Web Serial API).
Use a web browser that supports Web Serial API.

- **Microsoft Edge** — comes with Windows, so there is nothing more to install. The steps in this guide were verified with Microsoft Edge.
- **Google Chrome**
- **Firefox** — supports Web Serial API in versions released since May 2026. The steps in this guide have not been verified with it.

!!! note "Note"

    The startup script (`start.bat`) opens the MRTKLIB Console in Microsoft Edge.
    To use another browser, open `http://localhost:8080` in that browser.

## (Reference) Using the installer from the official site {#sec-win-docker-desktop-official}

If you cannot use the Microsoft Store, you can also install with the installer from the Docker website.
In that case too, install [WSL](#sec-win-wsl2) first.

### Download and run the installer {#sec-win-docker-desktop-install}

From the [Docker website](https://www.docker.com/products/docker-desktop/), download `Docker Desktop for Windows - AMD64`.

![](../assets/img/windows/docker-desktop-download.png)

Run the downloaded `Docker Desktop Installer`.

![](../assets/img/windows/docker-desktop-install.png)

If needed, choose either `All-users installation` or `Per-user installation`.
For the backend, which runs the containers, the screenshot has `Docker VMM` selected.
If you will use the method in [Passing the receiver into the container with usbipd-win (Windows)](40-usbipd-windows.md), select `WSL 2` instead. You can change this after installation in Docker Desktop under `Settings` > `General`.
To create a shortcut on the desktop, check `Add shortcut to desktop`.

`Per-user installation` installs without administrator privileges.
If you choose `All-users installation`, you will be prompted for administrator privileges; when the screen displays "Do you want to allow this app to make changes to your device?", select "Yes".

!!! note "Note"

    This guide was verified with `Per-user installation`.

    If the installer stops with a message telling you to install WSL first, check that you have completed [Install WSL](#sec-win-wsl2-install) and restarted.

<!-- TODO: the installation-complete screenshot has not been retaken; check it. -->

When the installation completes, the following screen is displayed; click `Close and restart` to restart the PC.

![](../assets/img/windows/docker-desktop-install-complete.png)

When you launch Docker Desktop after restarting, you are asked to agree to the subscription service agreement; review the content and click "Accept".

![](../assets/img/windows/docker-desktop-service-agreement.png)

The rest is the same as [Launch Docker Desktop for the first time](#sec-win-docker-desktop-first-run). Do not skip [Check that Docker Desktop works](#sec-win-docker-backend).

## Next steps

- Go to [Run (Windows)](30-run-windows.md)
- If it doesn't work → [Troubleshooting](90-troubleshooting.md)
