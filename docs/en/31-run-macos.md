# Run (macOS)

<!-- macOS: how to run start.command. The receiver is opened later from the
     browser. Neither git clone nor curl sets the quarantine attribute, so
     Gatekeeper does not block the scripts; a ZIP downloaded in a browser has it.
     Verified on macOS 27.3 (Apple silicon) with a mosaic-G5 and Google Chrome. -->

## Downloading mrtklib-quickstart {#sec-mac-quickstart-download}

Open Terminal (Applications > Utilities) and run the following commands to clone the repository.

```bash
git clone https://github.com/h-shiono/mrtklib-quickstart.git
cd mrtklib-quickstart
```

!!! note "Note"

    On a Mac where git has never been used, running `git` opens a window asking you to install the command line developer tools.
    Follow the window to install them, then start again from `git clone`. The installation may take a while.

    If you do not use git, you can also download it with the following commands. In the rest of this guide, read `mrtklib-quickstart-main` for the `mrtklib-quickstart` folder.

    ```bash
    curl -L https://github.com/h-shiono/mrtklib-quickstart/archive/refs/heads/main.tar.gz | tar xz
    cd mrtklib-quickstart-main
    ```

<!-- TODO: Check the actual window shown on a Mac without git. -->

## Running MRTKLIB {#sec-mac-mrtklib-run}

### Pre-run checklist {#sec-mac-mrtklib-run-precheck}

1. **Connect the receiver and antenna**
2. **Connect the receiver via USB**
3. **Start Docker Desktop**: Confirm that `Engine running` is shown at the bottom left of its window.

!!! note "Note"

    On a MacBook with Apple silicon, macOS may ask whether to allow the accessory to connect when you connect the receiver for the first time. Allow it.
    Otherwise, the receiver is not recognized ([Apple Support](https://support.apple.com/en-us/102282)).

You can check whether the receiver is recognized with the following command.

```bash
ls /dev/cu.usbmodem*
```

If two ports are listed as below, the receiver is recognized. The numbers depend on your environment.

```text
/dev/cu.usbmodem12345678901
/dev/cu.usbmodem12345678903
```

### Running start.command {#sec-mac-mrtklib-run-script}

In a terminal, move to the `mrtklib-quickstart` folder and run the script. If you downloaded it somewhere other than your home folder, change the path after `cd`. Do not use `sudo`.

```bash
cd ~/mrtklib-quickstart
./scripts/macos/start.command
```

!!! note "Note"

    The script performs the following steps.

    1. **Check prerequisites**: Checks that Docker Desktop is running and that the ports it uses are free, and looks for the receiver's serial ports.
    2. **Start the Docker container**: Pulls `mrtklib-docker-ui` from Docker Hub and starts it.
    3. **Launch the web browser**: Displays the MRTKLIB Console in Google Chrome.

    You connect and configure the receiver afterwards, in the web browser ([Using the UI](50-using-ui.md)).

!!! tip "Tip"

    You can also run it by double-clicking `scripts/macos/start.command` in Finder.

    However, if you downloaded the files with a web browser, for example with `Download ZIP` on GitHub, a macOS security feature (Gatekeeper) blocks running them by double-clicking.
    In that case, `cd` into the extracted folder in Terminal and run the following command.

    ```bash
    bash scripts/macos/start.command
    ```

    <!-- TODO: Check the actual message shown when double-clicking after Download ZIP. -->

### Checking prerequisites {#sec-mac-mrtklib-run-prereq-check}

Confirm that `[OK]` is displayed.

```text
==> Starting prerequisite checks
[OK] Docker Desktop is running
[OK] Ports 8080, 2101 are free
[OK] Receiver serial port(s): /dev/cu.usbmodem12345678901 /dev/cu.usbmodem12345678903
[OK] Prerequisite checks passed
```

If anything is missing, **everything is listed together**, as below, and the run stops.
Follow the `Next step` shown, then run `start.command` again.

```text
[ERROR] Prerequisite checks failed (1 problem(s))
  1. Cannot reach the Docker daemon
     Next step: Start Docker Desktop and wait for 'Engine running' at the bottom left of its window
```

!!! note "Note"

    If the receiver is not found, a warning (`[!!] No receiver serial port found`) is shown instead of an error, and the run continues.
    Check the receiver's USB connection and whether you allowed the accessory to connect.

### Starting the Docker container {#sec-mac-mrtklib-run-container}

The first run downloads the `mrtklib-docker-ui` image, which may take a few minutes.
`==> Downloading the image ...` and the download progress are shown on the first run only.

```text
==> Starting the mrtklib-docker-ui container
==> Downloading the image (hatognss/mrtklib-docker-ui:0.5.3); this takes a few minutes the first time
0.5.3: Pulling from hatognss/mrtklib-docker-ui
...
==> docker run (hatognss/mrtklib-docker-ui:0.5.3)
```

!!! note "Note"

    - Data such as the positioning solution is saved in the `mrtklib-quickstart-data` folder, which is created inside `mrtklib-quickstart`.
    - If you placed the folder inside Downloads, Desktop, or Documents, macOS may ask whether to allow access to that folder. Allow it.

### Launching the web browser {#sec-mac-mrtklib-run-browser}

```text
==> Waiting for the web UI at http://localhost:8080
[OK] Web UI is up at http://localhost:8080
[OK] Opening http://localhost:8080 in Google Chrome
```

When the run completes, the terminal output looks like this (an example of the first run).

![](../assets/img/macos/start-script.png)

Google Chrome launches and shows the MRTKLIB Console screen. You can close the terminal.

![](../assets/img/mrtklib-console.png)

!!! warning "Caution"

    Keep the address as `http://localhost:8080`.
    With another address, or with a browser that lacks Web Serial API such as Safari, the feature that connects the receiver (called `Browser serial` in the UI) is not available.

This completes starting MRTKLIB and the web UI.

## Next steps

- Go to [Using the UI](50-using-ui.md)
- When you are done → [Shutdown (macOS)](61-stop-macos.md)
- If it doesn't work → [Troubleshooting](90-troubleshooting.md)
