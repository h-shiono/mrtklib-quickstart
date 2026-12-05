# Passing the receiver into the container with usbipd-win (Windows)

<!-- The alternative Windows path: attach the receiver to WSL with usbipd-win
     and pass it into the container, so positioning does not depend on a
     browser tab. This was the only path before mrtklib-docker-ui 0.5.0; the
     sections below were moved here from 20-install / 30-run / 60-stop. -->

In the standard steps of this guide, the web browser opens the receiver's port with the Web Serial API (called `Browser serial` in the UI).
That needs little preparation, but **closing the MRTKLIB Console tab disconnects the receiver**.

This chapter explains how to attach the receiver to WSL with usbipd-win and pass it straight into the container.
The container itself reads the receiver, so positioning and data recording continue after the web browser is closed.

<figure class="md-table-figure" markdown id="tbl-usbipd-compare">
<figcaption>The two ways to connect, compared</figcaption>

| | Standard (Web Serial API) | usbipd-win |
| --- | --- | --- |
| Suited to | A first try, a short session | Long positioning sessions, data recording |
| When the tab is closed | The receiver is disconnected | Positioning continues |
| Additional installation | None | Ubuntu, usbipd-win |
| Administrator privileges | Not needed | Needed at every start |
| Receiver configuration | In the `Receiver` tab of the UI | Done automatically by the startup script |
| Start with | `start.bat` | `start-usbipd.bat` |
| Rover input | TCP Client `localhost:9000` | Serial `ttyACM0` |

</figure>

!!! warning "Caution"

    The steps in this chapter were verified with mrtklib-docker-ui v0.3.0-alpha.
    The startup script has been updated to start v0.5.0, but **the combination with v0.5.0 has not been verified yet**.

## Additional installation {#sec-usbipd-install}

In addition to the steps in [Install (Windows)](20-install-windows.md), you need the following.

### Ubuntu {#sec-usbipd-install-ubuntu}

`usbipd attach --wsl` requires an actual WSL2 distribution as the attach target.
Docker Desktop's internal distribution (`docker-desktop`) is not accepted as a target, so install Ubuntu.

In a PowerShell with administrator privileges ([Run PowerShell as administrator](20-install-windows.md#sec-win-wsl2-powershell)), run the following command.

```powershell
wsl --install -d Ubuntu
```

After the installation, launch `Ubuntu` from the Start menu and complete the first-time setup (setting a UNIX username and password).

### Docker Desktop backend settings {#sec-usbipd-install-backend}

!!! danger "Important"

    usbipd-win attaches the receiver's USB to WSL2, and the container reads that device. If Docker Desktop runs on the Hyper-V backend, the container runs in a virtual machine separate from WSL2, cannot see the device, and `docker run` fails. **This setting is required.**

#### Enabling the WSL2 backend {#sec-win-docker-backend-engine}

Launch Docker Desktop and open `Settings` from the gear icon in the upper right.
Select `General` and check `Use the WSL 2 based engine`.

![](../assets/img/windows/docker-desktop-wsl2-engine.png)

If you changed the setting, click `Apply & restart` in the lower right to restart Docker Desktop.

#### Enabling WSL Integration {#sec-win-docker-backend-integration}

Next, open `Settings` > `Resources` > `WSL integration`.
Confirm that `Enable integration with my default WSL distro` is enabled, and turn on `Ubuntu` in the list.

![](../assets/img/windows/docker-desktop-wsl-integration.png)

Click `Apply & restart` to restart Docker Desktop.

#### Verifying the settings {#sec-usbipd-install-backend-verify}

Run the following command in PowerShell.

```powershell
wsl -l -v
```

If, as shown below, both `Ubuntu` and `docker-desktop` are listed with `VERSION` `2`, the configuration is correct.

```powershell
  NAME              STATE           VERSION
* Ubuntu            Running         2
  docker-desktop    Running         2
```

!!! note "Note"

    If `docker-desktop` is not displayed, Docker Desktop is still running on the Hyper-V backend.
    Recheck the `Use the WSL 2 based engine` setting.

This completes the installation and backend configuration of Docker Desktop.

### usbipd-win {#sec-win-usbipd-install}

Use the Windows Package Manager (winget) to install usbipd-win.

```powershell
winget install --interactive --exact dorssel.usbipd-win
```

!!! note "Note"

    If you omit `--interactive`, the computer may restart immediately.

This completes the installation of usbipd-win.

## Starting {#sec-usbipd-run}

With the receiver connected by USB and Docker Desktop running, double-click `scripts/windows/start-usbipd.bat` to run it.

Get past the security warning by clicking "Run", as in [Run (Windows)](30-run-windows.md#sec-win-mrtklib-run-batch).
The screen then asks "Do you want to allow this app to make changes to your device?"; select "Yes".

!!! danger "Important"

    If your login user and the administrator user are different, you need to launch Docker Desktop with administrator privileges.
    See [Run Docker Desktop as administrator](90-troubleshooting.md#sec-troubleshooting-docker-admin).

The batch file performs the following steps.

1. **Prerequisite checks**
2. **Receiver configuration**: configures the mosaic-G5 to receive the QZS L6 signal and to output raw data.
3. **USB attach**: attaches the USB device from Windows to WSL2 with usbipd.
4. **Starting the Docker container**: starts it with the attached receiver passed in.
5. **Launching the web browser**

### Prerequisite checks {#sec-usbipd-run-prereq-check}

Confirm that `[OK]` is displayed.

```powershell
==> Starting prerequisite checks
[OK] Administrator privileges
[OK] WSL2 distribution: Ubuntu
[OK] Docker Desktop is running
[OK] Docker Desktop is using the WSL2 backend
[OK] usbipd-win 5.3.0
[OK] mosaic-G5 found at BusId 1-4
[OK] Ports 8080, 2101 are free
[OK] Prerequisite checks passed
```

!!! note "Note"

    If any item does not show `[OK]`, the **missing items are listed together** as shown below, and processing is interrupted.
    Follow the displayed `Next step` to resolve the issue, then run `start-usbipd.bat` again.

    ```powershell
    [ERROR] Prerequisite checks failed (2 problem(s))
      1. Cannot reach the Docker daemon
         Next step: Start Docker Desktop and wait for 'Docker Desktop running'. ...
      2. mosaic-G5 (VID_152A&PID_8231) is not connected
         Next step: Connect the receiver by USB and check Device Manager ...
    ```

### Receiver configuration {#sec-win-mrtklib-run-receiver}

Confirm that `[OK]` is displayed.

```powershell
==> Configuring the receiver over COM
[OK] Using receiver COM port COM9
[OK]   setSignalTracking,+QZSL6
[OK]   setSatelliteTracking,all
[OK]   setSBFOutput,Stream1,USB1,Support,sec1
[OK]   setDataInOut,USB1, ,+SBF
[OK]   exeCopyConfigFile,Current,Boot
[OK] Receiver configured and saved to boot configuration
```

### USB attach {#sec-win-mrtklib-run-usb-attach}

Confirm that `[OK]` is displayed.

```powershell
==> Attaching the USB device (mosaic-G5) to WSL
[OK] Found mosaic-G5 at BusId 1-4
==> Binding BusId 1-4 (usbipd bind)
usbipd: info: Device with busid '1-4' was already shared.
==> Attaching BusId 1-4 to WSL (usbipd attach --wsl)
usbipd: info: Using WSL distribution 'Ubuntu' to attach; the device will be available in all WSL 2 distributions.
usbipd: info: Detected networking mode 'nat'.
usbipd: info: Using IP address 172.24.80.1 to reach the host.
[OK] mosaic-G5 attached to WSL (BusId 1-4); both COM ports are now available in WSL
```

### Starting the Docker container {#sec-usbipd-run-container}

Confirm that `[OK]` is displayed.

```powershell
==> Starting the mrtklib-docker-ui container
==> Detecting the SBF serial port in WSL
  /dev/ttyACM0: 4096 bytes, SBF sync '$@' x24
  /dev/ttyACM1: 0 bytes, SBF sync '$@' x0
[OK] SBF stream detected on /dev/ttyACM0
[OK] Passing device: /dev/ttyACM0 -> /dev/ttyACM0 (as seen in the container)
```

!!! note "Note"

    The receiver has two virtual COM ports, and depending on the environment, the one carrying SBF may be either `ttyACM0` or `ttyACM1`.
    The batch file passes only the detected port through, always as **`/dev/ttyACM0` inside the container**.
    Because of this, the path you set later in the UI is always `ttyACM0`.

## UI settings {#sec-usbipd-ui}

The startup script has already configured the receiver, and the receiver is passed straight into the container.
You can therefore skip "Connecting and configuring the receiver" in [Using the UI](50-using-ui.md).
After loading the preset in `Real-time`, set `Rover` to the following values.

<figure class="md-table-figure" markdown id="tbl-usbipd-rover">
<figcaption>Rover settings (usbipd-win)</figcaption>

| Item | Value |
| --- | --- |
| Type | Serial |
| Path | `ttyACM0` |
| Format | Septentrio SBF |

</figure>

!!! note "Note"

    `Path` is always `ttyACM0`. Whichever of the receiver's virtual COM ports carries SBF, the startup script passes it so that it appears as `/dev/ttyACM0` inside the container, so you never need to change it for your environment.
    The leading `/dev/` is not needed.

## Shutdown {#sec-usbipd-stop}

Running `scripts/windows/stop.bat` stops the container and then returns the receiver that was attached to WSL back to Windows.

```powershell
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
==> Detaching the USB device (mosaic-G5) from WSL
==> Detaching BusId 1-4 (usbipd detach)
[OK] mosaic-G5 detached from WSL (BusId 1-4); the COM ports return to Windows
```

To detach only, by hand, run `scripts\windows\detach.bat`.

!!! warning "Caution"

    While the receiver is attached to WSL, Windows cannot see its COM ports.
    Before going back to the standard steps (`start.bat`), run `stop.bat` or `detach.bat` first.

## If something goes wrong

- [Troubleshooting](90-troubleshooting.md)
