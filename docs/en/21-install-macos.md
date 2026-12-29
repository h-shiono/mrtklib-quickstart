# Install (macOS)

<!-- Installing Docker Desktop on macOS. The steps after the download follow
     https://docs.docker.com/desktop/setup/install/mac-install/ and were done
     with Docker Desktop 4.103.0 on macOS 27.3 (Apple silicon). Up to 4.88 the
     installer also asked for "recommended settings" and a password. -->

There are two things to prepare: installing **Docker Desktop**, and a **web browser** (Google Chrome).
You do not need to install a receiver driver or any Septentrio tools.

## Docker Desktop {#sec-mac-docker-desktop}

### Download Docker Desktop {#sec-mac-docker-desktop-download}

On [Install Docker Desktop on Mac](https://docs.docker.com/desktop/setup/install/mac-install/), click `Docker Desktop for Mac with Apple silicon` or `Docker Desktop for Mac with Intel chip` to download the installer.

![](../assets/img/macos/docker-desktop-download.png)

!!! note "Note"

    - To find out which one to choose, open the Apple menu > `About This Mac`. If "Chip" shows a name starting with `Apple M`, choose Apple silicon. If "Processor" shows `Intel`, choose Intel chip.
    - Docker Desktop supports the latest macOS and the two major versions before it.

### Install Docker Desktop {#sec-mac-docker-desktop-install}

Open the downloaded `Docker.dmg`, and follow the window to drag and drop the Docker icon onto the Applications folder.

![](../assets/img/macos/docker-desktop-install.png)

When the copy is complete, close the window. Then right-click `Docker.dmg` on the desktop and choose `Eject "Docker"`.

### Launch Docker Desktop for the first time {#sec-mac-docker-desktop-first-run}

Double-click `Docker` in the Applications folder to launch it.
macOS tells you that the app was downloaded from the internet. Click **Open** (「開く」 in the screenshot).

![](../assets/img/macos/docker-desktop-check.png)

The terms of use (Docker Subscription Service Agreement) are displayed. Review them and click **Accept**.

![](../assets/img/macos/docker-desktop-service-agreement.png)

!!! note "Note"

    Commercial use at a company with more than 250 employees, or more than $10 million in annual revenue, requires a paid subscription.

A sign-in screen is displayed. You do not need to sign in for this guide, so click **Skip** at the top right.

![](../assets/img/macos/docker-desktop-welcome.png)

Docker Desktop is ready when `Engine running` is shown at the bottom left of its window.

## Check that Docker works {#sec-mac-docker-verify}

Check that a container can actually start.
Open Terminal (Applications > Utilities) and run the following command.

```bash
docker run --rm hello-world
```

If `Hello from Docker!` is displayed as below, Docker is working correctly.

```text
Hello from Docker!
This message shows that your installation appears to be working correctly.
...
```

!!! note "Note"

    - If you see `command not found: docker`, open a new Terminal window. The `docker` command is not found in windows that were already open before you installed Docker Desktop.
    - If you see `Cannot connect to the Docker daemon`, start Docker Desktop and wait until `Engine running` is shown.

## Web browser {#sec-mac-browser}

In this guide, the web browser opens the receiver's USB serial port (Web Serial API).
**Safari, the browser that comes with macOS, does not support Web Serial API**, so it cannot connect to the receiver.

Download Google Chrome from the [Google Chrome website](https://www.google.com/chrome/) and install it.

!!! note "Note"

    Docker Desktop for Mac has no feature for passing USB devices into a container.
    On macOS, therefore, the web browser communicates with the receiver, not the container.
    The receiver is recognized by the driver that comes with macOS, so no driver installation is needed.

## Next steps

- Go to [Run (macOS)](31-run-macos.md)
- If it doesn't work → [Troubleshooting](90-troubleshooting.md)
