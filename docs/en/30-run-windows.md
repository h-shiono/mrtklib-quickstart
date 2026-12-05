# Run (Windows)

<!-- Windows: how to run start.bat, getting past SmartScreen. The default path:
     the container only; the receiver is opened later from the browser. -->

## Downloading mrtklib-quickstart {#sec-win-quickstart-download}

Go to [https://github.com/h-shiono/mrtklib-quickstart](https://github.com/h-shiono/mrtklib-quickstart) and download `mrtklib-quickstart` via `<> Code` > `Download ZIP`.
After downloading, extract `mrtklib-quickstart-main.zip` to a folder of your choice.

![](../assets/img/mrtklib-quickstart-download.png)

!!! note "Note"

    If you have git available, cloning the repository with `git clone` also works.
    ```bash
    git clone git@github.com:h-shiono/mrtklib-quickstart.git
    ```

## Running MRTKLIB {#sec-win-mrtklib-run}

### Pre-run checklist {#sec-win-mrtklib-run-precheck}

Before running, be sure to check the following.

1. **Connect the receiver and antenna**
2. **Connect the receiver via USB**
3. **Start Docker Desktop**

!!! note "Note"

    To check whether Docker Desktop is running, click the `^` on the taskbar to show the hidden icons.
    Hover over the 🐳 icon; if it shows `Docker Desktop Running`, Docker Desktop is running.

!!! note "Note"

    When the receiver is connected by USB, Windows recognizes it as two COM ports.
    If Device Manager shows two entries named `Septentrio USB Device - CDC Abstract Control Model (ACM)` under "Ports (COM & LPT)", the receiver is recognized.
    No driver installation is needed.

### Running the batch file {#sec-win-mrtklib-run-batch}

Double-click `scripts/windows/start.bat` to run it.
An **Open File - Security Warning** dialog appears, asking **The publisher could not be verified. Are you sure you want to run this software?** Click **Run** to continue.

!!! note "Note"

    Depending on your environment, you may instead see a **Windows protected your PC** screen (Microsoft Defender SmartScreen).
    In that case, click **More info**, then click the **Run anyway** button that appears to continue.

    `start.bat` is a script provided by this guide. You can check its contents under `scripts/windows/`.

!!! note "Note"

    The batch file performs the following steps. It does not need administrator privileges.

    1. **Check prerequisites**: Checks that Docker Desktop is running and that the ports it uses are free.
    2. **Start the Docker container**: Pulls `mrtklib-docker-ui` from Docker Hub and starts it.
    3. **Launch the web browser**: Launches Microsoft Edge and displays the MRTKLIB Console.

    You connect and configure the receiver afterwards, in the web browser ([Using the UI](50-using-ui.md)).

### Checking prerequisites {#sec-win-mrtklib-run-prereq-check}

Confirm that `[OK]` is displayed.

```powershell
==> Starting prerequisite checks
[OK] Docker Desktop is running
[OK] Ports 8080, 2101 are free
[OK] Receiver COM port(s): COM4, COM5
[OK] Prerequisite checks passed
```

The COM port numbers (`COM4`, `COM5`) depend on your environment.

!!! note "Note"

    If any item is not `[OK]`, **everything that is missing is listed together**, as below, and the run stops.
    Follow the `Next step` shown, then run `start.bat` again.

    ```powershell
    [ERROR] Prerequisite checks failed (1 problem(s))
      1. Cannot reach the Docker daemon
         Next step: Start Docker Desktop and wait for 'Docker Desktop running'. ...
    ```

!!! note "Note"

    If the receiver is not found, the following warning is shown instead of an error, and the run continues.
    Check the receiver's connection ([Receiver (COM port) not found](90-troubleshooting.md#sec-troubleshooting-com-not-found)).

    ```powershell
    [!!] No receiver COM port found. Connect the receiver by USB; ...
    ```

### Starting the Docker container {#sec-win-mrtklib-run-container}

The first run downloads the `mrtklib-docker-ui` image, which takes a few minutes.

```powershell
==> Starting the mrtklib-docker-ui container
==> docker run (hatognss/mrtklib-docker-ui:0.5.0)
```

### Launching the web browser {#sec-win-mrtklib-run-browser}

Confirm that `[OK]` is displayed.

```powershell
==> Waiting for the web UI at http://localhost:8080
[OK] Web UI is up; opening http://localhost:8080 in Microsoft Edge
```

After `[OK] Web UI is up; ...` is displayed, Microsoft Edge launches and shows the MRTKLIB Console screen.

<!-- TODO(screenshot): the start.bat console, and the v0.5.0 MRTKLIB Console start screen. -->

!!! warning "Caution"

    Open the MRTKLIB Console in a web browser that supports Web Serial ([Web browser](20-install-windows.md#sec-win-browser)).
    Also keep the address as `http://localhost:8080`.
    With a browser that lacks Web Serial, or with another address, the feature that connects the receiver (Browser serial) is not available.

This completes starting MRTKLIB and the web UI.

## Next steps

- Go to [Using the UI](50-using-ui.md)
- If it doesn't work → [Troubleshooting](90-troubleshooting.md)
