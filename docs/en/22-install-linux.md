# Install (Linux)

<!-- Installing Docker Engine and the serial-port permission on Ubuntu. The apt
     steps follow https://docs.docker.com/engine/install/ubuntu/. Verified
     with a mosaic-G5 and Google Chrome. -->

This guide covers **Ubuntu 26.04 LTS**.
There are three things to prepare: installing **Docker Engine**, setting up **access to the serial port**, and a **web browser**.
You do not need to install a receiver driver or any Septentrio tools.

## Docker Engine {#sec-linux-docker}

Run the commands below in a terminal.
Commands that start with `sudo` ask for your login password.

### Install Docker Engine {#sec-linux-docker-install}

Register Docker's official apt repository.

```bash
# Add Docker's official GPG key:
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
```

Then install Docker Engine.

```bash
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

!!! note "Note"

    If you have already installed `docker.io` or other Docker packages distributed by Ubuntu, remove them first, because they conflict.
    See the [official Docker documentation](https://docs.docker.com/engine/install/ubuntu/) for this and for the latest steps.

## User permissions {#sec-linux-groups}

Add your user to two groups, so that you can use Docker and open the receiver's serial port as a normal user.

| Group | Why it is needed |
| --- | --- |
| `docker` | To use Docker without `sudo` |
| `dialout` | For the web browser to open the receiver's serial port (`/dev/ttyACM*`) |

```bash
sudo usermod -aG docker,dialout $USER
```

Then **restart the PC**. The group change does not take effect until you log in again.

After restarting, run the following command.

```bash
id -nG
```

If the list includes both `docker` and `dialout`, the setup is complete.

!!! warning "Caution"

    A user in the `docker` group can effectively do anything the administrator (root) can.
    On a PC you share with others, be careful about which users you add.

## Check that Docker works {#sec-linux-docker-verify}

Check that a container can actually start.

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

    - If you see `permission denied`, check that you have completed [User permissions](#sec-linux-groups) and restarted the PC.
    - If you see `Cannot connect to the Docker daemon`, start Docker with `sudo systemctl start docker`.

## Web browser {#sec-linux-browser}

In this guide, the web browser opens the receiver's USB serial port (Web Serial API).
The steps in this guide were verified with **Google Chrome**.

Download the `.deb` package from the [Google Chrome website](https://www.google.com/chrome/), and install it with the following command.

```bash
sudo apt install ~/Downloads/google-chrome-stable_current_amd64.deb
```

If you saved the file in another folder, change the path accordingly.

!!! warning "Caution"

    The Firefox that comes with Ubuntu is the snap version.
    Snap apps have restricted access to devices, so it may not be able to open the receiver's serial port.

    <!-- TODO: Verify with the Firefox snap (Chrome is verified). -->

## Next steps

- Go to [Run (Linux)](32-run-linux.md)
- If it doesn't work → [Troubleshooting](90-troubleshooting.md)
