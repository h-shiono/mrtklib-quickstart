# Troubleshooting

<!-- Organized by symptom, roughly in the order a user reaches them during setup.
     Where the remedy differs by OS, the order is Windows, macOS, Linux. -->

If things are not working, first check the error message that was displayed (the `[ERROR]` line and the `Next step:` hint). Below are remedies organized by symptom.

## Cannot run due to a security warning (Windows) {#sec-troubleshooting-security-warning}

- **"Open File - Security Warning"** — Click **Run**.
- **"Windows protected your PC" (SmartScreen)** — Click **More info**; a **Run anyway** button appears, so click that. See [Run (Windows)](30-run-windows.md) for details.

## Receiver (COM port) not found {#sec-troubleshooting-com-not-found}

When the startup script shows `No receiver COM port found` (Windows) or `No receiver serial port found` (macOS / Linux), or the receiver is not listed in the web browser's serial port chooser.

- **Is the receiver connected by USB?** — Re-plug the cable and confirm that the receiver's `PWR` LED is lit red.
- **Is it still attached to WSL? (Windows)** — Once attached to WSL with usbipd-win, the COM ports are no longer visible from Windows. Run `scripts\windows\stop.bat` or `scripts\windows\detach.bat`, then try again.
- **Did you allow the accessory to connect? (macOS)** — On a MacBook with Apple silicon, a USB device that has not been allowed to connect is not recognized. Re-plug the receiver, and allow it if macOS asks. If macOS does not ask, check the setting in `System Settings` > `Privacy & Security` > `Accessories` ([Apple Support](https://support.apple.com/en-us/102282)).
- **Is another application holding the port?** — If RxControl or a similar tool has the receiver open, the web browser cannot open it. Close it and try again.
- **Is it already open in another tab or stream?** — A port can be open in only one place at a time.

!!! tip "Tip (Windows)"

    If Device Manager shows two entries named `Septentrio USB Device - CDC Abstract Control Model (ACM)` under "Ports (COM & LPT)", Windows recognizes the receiver.
    It is recognized by the driver that comes with Windows, so no driver installation is needed.

!!! tip "Tip (macOS)"

    If the following command lists two ports, macOS recognizes the receiver. It is recognized by the driver that comes with macOS, so no driver installation is needed.

    ```bash
    ls /dev/cu.usbmodem*
    ```

!!! tip "Tip (Linux)"

    If the following command shows `Septentrio USB Device`, the PC recognizes the receiver as a USB device. If it shows nothing, check the cable and the connection.

    ```bash
    lsusb -d 152a:8231
    ```

    Then run `ls -l /dev/ttyACM*` and confirm that two ports are listed.

## Cannot open the receiver's port (Linux) {#sec-troubleshooting-linux-serial-permission}

When `start.sh` shows `No permission to open the receiver's serial port(s)`, or the connection fails after you choose the port in the web browser.

Only root and users in the `dialout` group can open the receiver's serial ports (`/dev/ttyACM*`).
Check whether the output of the following command includes `dialout`.

```bash
id -nG
```

- **`dialout` is not included** — Set up [User permissions](22-install-linux.md#sec-linux-groups) and restart the PC. The group change does not take effect until you log in again.
- **`dialout` is included, but the port cannot be opened** — Check whether another application is using the port. If you are using the Firefox that comes with Ubuntu (the snap version), try Google Chrome ([Web browser](22-install-linux.md#sec-linux-browser)).

## Browser serial cannot be selected {#sec-troubleshooting-browser-serial-disabled}

When `Browser serial` cannot be selected (is disabled) as the Input in `Streams`.

- **Is the page open in a browser that supports Web Serial API?** — Use Microsoft Edge, Google Chrome, or a Firefox version released since May 2026 (not verified with this guide). Safari, which comes with macOS, is not supported (Web browser: [Windows](20-install-windows.md#sec-win-browser) / [macOS](21-install-macos.md#sec-mac-browser) / [Linux](22-install-linux.md#sec-linux-browser)).
- **Is the address `http://localhost:8080`?** — Web Serial API works only on pages at `localhost` or on `https`. It cannot be selected when the page is opened by IP address, such as `http://192.168.x.x:8080`.

## No messages arrive from the receiver {#sec-troubleshooting-no-messages}

When the stream started but the `Messages` tab stays empty.

- **Has the receiver been configured?** — A receiver used for the first time is not set to output SBF. Apply the preset in the `Receiver` tab ([Configuring the receiver](50-using-ui.md#sec-connect-receiver-config)).
- **Try the other port** — Stop the stream and choose the other port in the serial port chooser.
- **Does the `Receiver` tab recognize the receiver?** — If no receiver model is shown, the port you chose may not belong to the receiver.

## The receiver disconnects while positioning {#sec-troubleshooting-stream-stops}

- **The tab was closed or reloaded** — A connection through the web browser (Web Serial API) lasts only while the MRTKLIB Console tab is open. Start the stream again in `Streams` and choose the port again.
- **The USB cable came out** — Reconnect it, then start the stream again.
- **The PC went to sleep** — After waking it, start the stream again.

On Windows, to keep positioning after the tab is closed, use the method in [Passing the receiver into the container with usbipd-win (Windows)](40-usbipd-windows.md).

## Container does not start {#sec-troubleshooting-container-not-starting}

If you see `docker run failed` or `docker command not found`, or startup does not proceed.

- **Is Docker Desktop running? (Windows)** — Hover over the 🐳 icon in the taskbar's hidden icons and confirm `Docker Desktop Running`. If it is not running, start Docker Desktop and try again.
- **It stays at `==> docker run (...)` and goes no further (Windows)** — First check whether Docker Desktop's folder sharing confirmation (`Docker Desktop - Filesharing`) is open behind another window, and click "Yes" if it is ([Starting the Docker container](30-run-windows.md#sec-win-mrtklib-run-container)). If there is no confirmation and it still goes no further, WSL is not installed. Without WSL, Docker Desktop still shows `Docker Desktop Running`, but no container starts. Interrupt with `Ctrl` + `C`, complete [Install WSL](20-install-windows.md#sec-win-wsl2-install) and restart, then redo [Check that Docker Desktop works](20-install-windows.md#sec-win-docker-backend).
- **Is Docker Desktop running? (macOS)** — Confirm that `Engine running` is shown at the bottom left of the Docker Desktop window. If it is not running, start `Docker` from the Applications folder, then run `start.command` again.
- **`Cannot reach the Docker daemon` (Linux)** — Docker is not running. Run `sudo systemctl start docker`, then run `start.sh` again.
- **`User '...' is not allowed to use Docker` (Linux)** — Your user is not in the `docker` group, or the change has not taken effect. Set up [User permissions](22-install-linux.md#sec-linux-groups) and restart the PC.
- **`docker command not found`** — Docker is not installed. See the install page ([Windows](20-install-windows.md) / [macOS](21-install-macos.md) / [Linux](22-install-linux.md)).
- **Port 8080 / 2101 is in use** — If an existing container or another application is using these ports, startup fails. See [Cannot start because a port is in use](#sec-troubleshooting-port-in-use) for details.
- **Pulling the image is slow / fails** — The first run takes a few minutes to download the image. Check your network connection and try again after a while.
- **It stops right after starting** — Check the logs with the following command.

    ```bash
    docker logs mrtklib-web-ui
    ```

- **If you use usbipd-win (`start-usbipd.bat`)** — In addition to the above, check the following.
    - If the logged-in user and the administrator user are different → [Run Docker Desktop as administrator](#sec-troubleshooting-docker-admin)
    - If you see `... workspace: Access is denied` or `... no such file or directory` → [Docker Desktop is not running on the WSL2 backend](#sec-troubleshooting-backend)

## Cannot start because a port is in use {#sec-troubleshooting-port-in-use}

The container uses two ports. If either one is occupied, `docker run` fails and the container does not start.

| Port | Purpose |
| --- | --- |
| `8080` | web UI (MRTKLIB Console) |
| `2101` | TCP/IP output of the positioning solution ([Appendix: Solution Output](81-appendix-output.md)) |

!!! note "Note"

    `2101` is reserved at startup even if you are not using TCP/IP output. Even if you do not plan to use the output feature, startup fails if this port is occupied.

The startup script checks the ports before starting; if one is in use, it shows `Port(s) ... already in use` and stops.
If the conflict is found when the container starts, an error like the following is displayed (an example on Windows).

```
docker: Error response from daemon: Ports are not available: exposing port TCP 0.0.0.0:2101 -> 127.0.0.1:0: listen tcp 0.0.0.0:2101: bind: Only one usage of each socket address ... is normally permitted.
```

### A previous container is still present {#sec-troubleshooting-port-stale-container}

This is the most common cause. Remove it with the following command, then run the startup script again.

```bash
docker rm -f mrtklib-web-ui
```

### Another application is using the port {#sec-troubleshooting-port-other-app}

Find the process using the port with the following command.

=== "Windows"

    ```powershell
    netstat -ano | findstr :2101
    ```

    The rightmost column of the displayed line is the PID. You can check the process name with the following command.

    ```powershell
    tasklist /FI "PID eq 1234"
    ```

=== "macOS"

    ```bash
    sudo lsof -nP -iTCP:2101 -sTCP:LISTEN
    ```

    The process name and PID are shown in the `COMMAND` and `PID` columns.
    If it shows `com.docke`, another Docker container is using the port. Check the `PORTS` column of `docker ps`.

=== "Linux"

    ```bash
    sudo ss -ltnp 'sport = :2101'
    ```

    The process name and PID are shown in the `users:(("process name",pid=...))` part.
    If it shows `docker-proxy`, another Docker container is using the port. Check the `PORTS` column of `docker ps`.

If you cannot close that application, see [Change the port in use](#sec-troubleshooting-port-change).

### Windows has reserved the port {#sec-troubleshooting-port-reserved}

If startup fails even though `netstat` shows nothing, and you see an error like the following, Windows (Hyper-V / WinNAT) may have reserved the port range.

```
bind: An attempt was made to access a socket in a way forbidden by its access permissions.
```

You can check the reserved range with the following command. Run it in an administrator PowerShell ([Run PowerShell as administrator](20-install-windows.md#sec-win-wsl2-powershell)).

```powershell
netsh int ipv4 show excludedportrange protocol=tcp
```

If the displayed range includes `8080` or `2101`, restarting WinNAT may release the reservation.

```powershell
net stop winnat
net start winnat
```

If it is not released, see [Change the port in use](#sec-troubleshooting-port-change).

### Change the port in use {#sec-troubleshooting-port-change}

Rewrite the values near the top of the following file to unused port numbers.

=== "Windows"

    `scripts\windows\lib\common.ps1`

    ```powershell
    $HostPort      = 8080   # web UI (MRTKLIB Console)
    $OutPort       = 2101   # TCP/IP output of the solution
    ```

=== "macOS"

    `scripts/macos/lib/common.sh`

    ```bash
    HOST_PORT=8080   # web UI (MRTKLIB Console)
    OUT_PORT=2101    # TCP/IP output of the solution
    ```

=== "Linux"

    `scripts/linux/lib/common.sh`

    ```bash
    HOST_PORT=8080   # web UI (MRTKLIB Console)
    OUT_PORT=2101    # TCP/IP output of the solution
    ```

!!! note "Note"

    These two values are defined only in this file and are referenced by both the prerequisite checks and the container startup. You do not need to edit any other file.

!!! danger "Important"

    If you change `$OutPort` (`OUT_PORT` on macOS / Linux), also match the TCP Server port number set in `Output Streams` in the UI to the same value. If the numbers do not match, external connections will not work.

## UI does not open in the browser {#sec-troubleshooting-browser-not-opening}

- **Fetching the image takes time on the first run** — Even if the startup wait times out, the container may still be running. Wait a moment, then manually open [http://localhost:8080](http://localhost:8080).
- **Check whether the container is running** — Check whether `mrtklib-web-ui` shows `Up` with the following command. If it is not listed, run the startup script (`start.bat` / `start.command` / `start.sh`) again.

    ```bash
    docker ps
    ```

    When it is running
    ```powershell
    CONTAINER ID   IMAGE                                    COMMAND                   CREATED          STATUS                    PORTS                                         NAMES
    afa58c127340   hatognss/mrtklib-docker-ui:0.5.3   "uvicorn mrtklib_web…"   47 seconds ago   Up 46 seconds (healthy)   127.0.0.1:8080->8000/tcp, 0.0.0.0:2101->2101/tcp   mrtklib-web-ui
    ```

    When it is not running
    ```powershell
    CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
    ```

## Positioning does not start / does not reach FIX {#sec-troubleshooting-no-fix}

- **Is the rover input receiving?** — Set `Rover` to Type `TCP Client`, Path `localhost:9000`, Format `Septentrio SBF` ([Using the UI](50-using-ui.md#sec-run-ppp-configure-rover)). The port number must match the TCP Server port set in `Streams`. Also check that the stream in `Streams` is running. With usbipd-win, it is Type `Serial`, Path `ttyACM0`.
- **Is the antenna obstructed?** — Satellites cannot be acquired indoors or in places where the sky is blocked. Place the antenna somewhere with a clear view of the sky.
- **Acquiring navigation data takes time on the first run** — Wait a few minutes for positioning to start.
- **Was the receiver configured with a preset from an earlier version?** — If the number of satellites stays at `0`, the receiver may still have the settings of a preset from mrtklib-docker-ui 0.5.2 or earlier. With those settings, the navigation data can take up to about two hours to arrive. Follow [Configuring the receiver](50-using-ui.md#sec-connect-receiver-config) to apply the preset and `Save to boot` again.
- **Is QZSS L6 being received?** — MADOCA-PPP requires the QZSS L6 correction data. Check QZS visibility (elevation) ([GNSS View](https://app.qzss.go.jp/GNSSView/gnssview.html)).

## When using usbipd-win {#sec-troubleshooting-usbipd}

The items below apply only when you use the method in [Passing the receiver into the container with usbipd-win](40-usbipd-windows.md) (`start-usbipd.bat`).

### Cannot install usbipd-win with winget {#sec-troubleshooting-winget}

If you cannot proceed when running `winget install ... dorssel.usbipd-win`, because of an error like the following.

```
Failed in attempting to update the source: winget
0x8a15000f : Data required by the source is missing
No package found matching input criteria.
```

This happens when winget's package source (the package list index) has not been initialized, or is not registered for the current user profile. Resolve it in the following order.

1. Reset the source and fetch it again.

    ```powershell
    winget source reset --force
    winget source update
    ```

2. Re-run the install, automatically accepting the terms of use.

    ```powershell
    winget install --interactive --exact dorssel.usbipd-win --accept-source-agreements --accept-package-agreements
    ```

If this does not resolve the issue, install manually without winget. Download the latest `usbipd-win_x.x.x.msi` from [usbipd-win's GitHub Releases](https://github.com/dorssel/usbipd-win/releases/latest) and double-click it to install.

!!! note "Note"

    This error also occurs when the winget source is not registered for the user profile that ran winget. In this case too, the manual install (`.msi`) above is the reliable option.

### usbipd attach fails (no WSL distribution) {#sec-troubleshooting-usbipd-attach}

If you see `usbipd attach failed`, or the following message.

```
usbipd: error: There is no WSL 2 distribution running; ...
```

`usbipd attach --wsl` requires an actual WSL2 distribution (Ubuntu, in this guide). Docker Desktop's internal distribution (`docker-desktop`) is not recognized as an attach target.

- **Install Ubuntu** — If it is not installed yet, follow the steps in [Ubuntu](40-usbipd-windows.md#sec-usbipd-install-ubuntu) to run `wsl --install -d Ubuntu` and complete the initial setup (username and password).
- **Check that it is running on WSL2** — Run the following command and confirm that `Ubuntu` is listed with `VERSION` set to `2`.

    ```powershell
    wsl -l -v
    ```

### Administrator privileges error (usbipd bind failed) {#sec-troubleshooting-permission-error}

If you see `usbipd bind failed` or a message that administrator privileges are required.

- `start-usbipd.bat` requests administrator privileges when it runs. For the prompt "Do you want to allow this app to make changes to your device?", select **Yes**. If you accidentally selected "No", run `start-usbipd.bat` again.

### SBF stream not detected {#sec-troubleshooting-sbf-not-detected}

If you see `No SBF stream detected on the receiver's ports`, or both ports show `0 bytes` during detection.

- **Is the SBF output set to `USB1`?** — If output is going to `COM1` (the physical serial port), it will not reach the USB side. `start-usbipd.bat` normally configures this automatically, but if you have overridden it with a manual configuration, check [Appendix: Receiver Setup](80-appendix-receiver-setup.md).
- **Is `QZSL6` tracking enabled?** — Check whether the correction data (`QZSRawL6D/E`) is being output; see the same appendix.
- **You see `permission denied for user ...`** — Serial devices inside WSL (`/dev/ttyACM*`) can only be read by root or a user in the `dialout` group, and whether you are in `dialout` depends on the Ubuntu version and setup method. `start-usbipd.bat` runs detection with root privileges (`wsl -u root`), so this error does not occur there, but it can appear if you run the detection script manually. To fix this permanently, run the following in the Ubuntu shell.

    ```bash
    sudo usermod -aG dialout $USER
    ```

    After running it, execute `wsl --shutdown` in PowerShell to apply the group change, then try again.

!!! note "Note"

    The SBF `Support` group is output even when positioning has not been achieved. If both ports show `0 bytes`, suspect the output port configuration rather than "satellites not visible".

!!! tip "Tip"

    You can check directly whether data from the receiver is reaching WSL with the following command (it reads both `ttyACM` ports in turn). The hex bytes `24 40` are the SBF sync bytes `$@`. Which port SBF appears on varies by environment, so do not judge based on checking only one. Also, if the container is running, it will be reading the same port and competing for the data, so stop it with `docker stop mrtklib-web-ui` before checking.

    ```powershell
    wsl -u root bash -c 'for p in /dev/ttyACM*; do echo $p:; timeout 3 cat $p | head -c 64 | od -An -tx1; done'
    ```

### Docker Desktop is not running on the WSL2 backend {#sec-troubleshooting-backend}

If either of the following errors is shown when running `docker run`.

```
docker: Error response from daemon: error gathering device information while adding custom device "/dev/ttyACM0": no such file or directory
```

```
docker: Error response from daemon: ... workspace: Access is denied.
```

If Docker Desktop is running on the **Hyper-V backend**, containers run on a virtual machine separate from WSL2. Because of this, the container cannot see the receiver device attached to WSL (Ubuntu) (`no such file or directory`), and mounting Windows folders can also be denied access (`Access is denied`).

First, check whether `docker-desktop` is registered with the following command.

```powershell
wsl -l -v
```

If `docker-desktop` is not listed, it is running on the Hyper-V backend.
Follow the steps in [Docker Desktop backend settings](40-usbipd-windows.md#sec-usbipd-install-backend) to enable `Use the WSL 2 based engine`, turn on `Ubuntu` under `WSL integration`, and then run `start-usbipd.bat` again.

!!! note "Note"

    You can check whether the usbipd attach itself succeeded with the following command.
    If `/dev/ttyACM0` and `/dev/ttyACM1` are listed, the devices have reached the WSL side successfully.

    ```powershell
    wsl ls /dev/ttyACM*
    ```

### Run Docker Desktop as administrator {#sec-troubleshooting-docker-admin}

If the logged-in user and the administrator user are different, **you need to run Docker Desktop as administrator.**
If Docker Desktop is already running, first stop it using [the steps below](#sec-troubleshooting-docker-admin-stop).

#### Stopping Docker Desktop {#sec-troubleshooting-docker-admin-stop}

Show the hidden icons from the `^` on the taskbar.
Hover over the 🐳 icon, right-click, and click `Quit Docker Desktop` to exit.

![](../assets/img/windows/docker-desktop-quit.png)

#### Starting Docker Desktop {#sec-troubleshooting-docker-admin-start}

Search for `Docker Desktop` in the Windows Start menu, right-click it, and click **Run as administrator**.

![](../assets/img/windows/docker-desktop-run-as-admin.png)

If you relaunched it as administrator, note that Docker Desktop settings are saved per user, so go through **[Configure the Docker Desktop backend](40-usbipd-windows.md#sec-usbipd-install-backend)** again.
