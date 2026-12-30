# Shutdown (Linux)

<!-- Linux teardown: stop the container. -->

When you are done, stop the container.
This stops the container that was running MRTKLIB and the web UI, and frees up the ports.

## Run `stop.sh` {#sec-linux-stop-script}

In a terminal, move to the `mrtklib-quickstart` folder and run the script. If you downloaded it somewhere other than your home folder, change the path after `cd`.

```bash
cd ~/mrtklib-quickstart
./scripts/linux/stop.sh
```

It is done once `[OK]` is displayed as shown below.

```text
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
```

!!! note "Note"

    - The data saved in the `mrtklib-quickstart-data` folder is kept.
    - Next time, you can run `start.sh` again as-is.
    - You can close the tab that showed the MRTKLIB Console.

This completes the shutdown process.

## Doing it manually {#sec-linux-stop-manual}

If you do not use `stop.sh`, stop and remove the container with the following command.

```bash
docker rm -f mrtklib-web-ui
```
