# Run (Linux)

<!-- Linux: how to run start.sh. The receiver is opened later from the browser.
     Verified on Ubuntu 26.04 with a mosaic-G5 and Google Chrome. -->

## Downloading mrtklib-quickstart {#sec-linux-quickstart-download}

Run the following commands in a terminal to clone the repository.

```bash
sudo apt install git
git clone https://github.com/h-shiono/mrtklib-quickstart.git
cd mrtklib-quickstart
```

!!! note "Note"

    If you do not use git, download it from [https://github.com/h-shiono/mrtklib-quickstart](https://github.com/h-shiono/mrtklib-quickstart) via `<> Code` > `Download ZIP`, extract it, and `cd` into the extracted folder.

## Running MRTKLIB {#sec-linux-mrtklib-run}

### Pre-run checklist {#sec-linux-mrtklib-run-precheck}

1. **Connect the receiver and antenna**
2. **Connect the receiver via USB**

You can check whether the receiver is recognized with the following command.

```bash
ls -l /dev/ttyACM*
```

If two ports are listed as below, the receiver is recognized. The numbers depend on your environment.

```text
crw-rw---- 1 root dialout 166, 0 Dec 29 13:58 /dev/ttyACM0
crw-rw---- 1 root dialout 166, 1 Dec 29 13:58 /dev/ttyACM1
```

### Running start.sh {#sec-linux-mrtklib-run-script}

In a terminal, move to the `mrtklib-quickstart` folder and run the script. If you downloaded it somewhere other than your home folder, change the path after `cd`. Do not use `sudo`.

```bash
cd ~/mrtklib-quickstart
./scripts/linux/start.sh
```

!!! note "Note"

    The script performs the following steps.

    1. **Check prerequisites**: Checks that Docker is available, that the ports it uses are free, and that the receiver's serial ports can be opened.
    2. **Start the Docker container**: Pulls `mrtklib-docker-ui` from Docker Hub and starts it.
    3. **Launch the web browser**: Displays the MRTKLIB Console in Google Chrome.

    You connect and configure the receiver afterwards, in the web browser ([Using the UI](50-using-ui.md)).

### Checking prerequisites {#sec-linux-mrtklib-run-prereq-check}

Confirm that `[OK]` is displayed.

```text
==> Starting prerequisite checks
[OK] Docker is running
[OK] Ports 8080, 2101 are free
[OK] Receiver serial port(s): /dev/ttyACM0 /dev/ttyACM1
[OK] Prerequisite checks passed
```

If anything is missing, **everything is listed together**, as below, and the run stops.
Follow the `Next step` shown, then run `start.sh` again.

```text
[ERROR] Prerequisite checks failed (1 problem(s))
  1. Cannot reach the Docker daemon
     Next step: Start it with 'sudo systemctl start docker', then check 'systemctl status docker'
```

!!! note "Note"

    Problems with the receiver are shown as warnings (`[!!]`), not errors, and the run continues.

    - `No receiver serial port found` — Check the receiver's USB connection.
    - `No permission to open the receiver's serial port(s)` — Set up [User permissions](22-install-linux.md#sec-linux-groups) and restart the PC.

### Starting the Docker container {#sec-linux-mrtklib-run-container}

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

    Data such as the positioning solution is saved in the `mrtklib-quickstart-data` folder, which is created inside `mrtklib-quickstart`.
    Files created by the container belong to the user who ran `start.sh`, so you can edit or delete them without `sudo`.

### Launching the web browser {#sec-linux-mrtklib-run-browser}

```text
==> Waiting for the web UI at http://localhost:8080
[OK] Web UI is up at http://localhost:8080
[OK] Opening http://localhost:8080 in google-chrome
```

When the run completes, the terminal output looks like this (an example of the first run).

![](../assets/img/linux/start-script.png)

Google Chrome launches and shows the MRTKLIB Console screen. You can close the terminal.

![](../assets/img/mrtklib-console.png)

!!! warning "Caution"

    Keep the address as `http://localhost:8080`.
    With another address, or with a browser that lacks Web Serial API, the feature that connects the receiver (called `Browser serial` in the UI) is not available.

This completes starting MRTKLIB and the web UI.

## Next steps

- Go to [Using the UI](50-using-ui.md)
- When you are done → [Shutdown (Linux)](62-stop-linux.md)
- If it doesn't work → [Troubleshooting](90-troubleshooting.md)
