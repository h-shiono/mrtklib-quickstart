# Shutdown (Windows)

<!-- Windows teardown: stop the container. Detaching USB only applies to the
     usbipd path. -->

When you are done, stop the container.
This stops the container that was running MRTKLIB and the web UI, and frees up the ports.

## Run `stop.bat` {#sec-win-stop-batch}

Double-click `scripts/windows/stop.bat` to run it.

It is done once `[OK]` is displayed as shown below.

```powershell
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
```

!!! note "Note"

    - `stop.bat` does not require administrator privileges.
    - Docker Desktop remains running, so you can run `start.bat` again next time as-is.
    - The receiver stays connected to Windows. There is nothing to do except unplug it.
    - You can close the tab that showed the MRTKLIB Console.

This completes the shutdown process.

!!! note "If you use usbipd-win"

    On a PC with usbipd-win installed, `stop.bat` goes on to return the receiver that was attached to WSL back to Windows ([Passing the receiver into the container with usbipd-win (Windows)](40-usbipd-windows.md#sec-usbipd-stop)).

## Doing it manually {#sec-win-stop-manual}

You can also clean up manually without using `stop.bat`.

### Stop the container {#sec-win-stop-manual-container}

Open Docker Desktop and, under `Containers`, click `Stop` and then `Delete` for `mrtklib-web-ui`.

!!! note "Note"

    If you want to quit Docker Desktop itself, select `Quit Docker Desktop` from the Docker Desktop menu.
