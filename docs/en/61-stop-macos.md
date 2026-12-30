# Shutdown (macOS)

<!-- macOS teardown: stop the container. -->

When you are done, stop the container.
This stops the container that was running MRTKLIB and the web UI, and frees up the ports.

## Run `stop.command` {#sec-mac-stop-script}

In a terminal, move to the `mrtklib-quickstart` folder and run the script. If you downloaded it somewhere other than your home folder, change the path after `cd`.

```bash
cd ~/mrtklib-quickstart
./scripts/macos/stop.command
```

It is done once `[OK]` is displayed as shown below.

```text
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
```

!!! note "Note"

    - The data saved in the `mrtklib-quickstart-data` folder is kept.
    - Docker Desktop keeps running, so next time you can run `start.command` again as-is.
    - You can close the tab that showed the MRTKLIB Console.

This completes the shutdown process.

## Doing it manually {#sec-mac-stop-manual}

If you do not use `stop.command`, stop and remove the container with the following command.

```bash
docker rm -f mrtklib-web-ui
```

!!! note "Note"

    To quit Docker Desktop itself, choose `Quit Docker Desktop` from the Docker icon in the menu bar.
