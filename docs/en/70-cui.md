# Using the Command Line

<!-- Running MADOCA-PPP with the mrtk command, without Docker or the web UI.
     One shared page, not one per OS: only getting the binary and the port name
     differ. What was verified is noted in docs/ja/70-cui.md. -->

In this chapter, you run real-time MADOCA-PPP positioning with MRTKLIB's `mrtk` command, without Docker or the web UI.

It suits you if you want to:

- drive positioning from your own scripts or programs
- run positioning on a small Linux machine, such as a 64-bit Raspberry Pi
- keep positioning without leaving a web browser tab open

If this is your first time with MADOCA-PPP, we recommend the [web UI](50-using-ui.md), which shows the state on the screen.

!!! note "Supported OS"

    Most of the steps are the same on Windows, macOS, and Linux. The parts that differ are shown in tabs.

    There is no `mrtk` build for Windows, so on Windows you use the Linux build in Ubuntu on WSL2 and pass the receiver to Ubuntu with usbipd-win.

## Configuring the receiver {#sec-cui-receiver}

The receiver must be set to output observations and corrections in SBF.
Once you have configured it from the web UI and saved the settings, you can use it from the command line as it is.

If you have not configured it yet, follow [Configuring the receiver](50-using-ui.md#sec-connect-receiver-config): apply the `MADOCA-PPP (QZSS L6E)` preset and save it with `Save to boot`.

!!! warning "Caution"

    Only one application can use the receiver's port at a time.
    Before positioning from the command line, stop the stream in the MRTKLIB Console and close its tab.

    If a web browser opens the same port while the command line is positioning, positioning can stop without an error message (seen on macOS).

## Getting mrtk {#sec-cui-install}

Run the following commands in a terminal.
This chapter uses MRTKLIB v0.7.21.

=== "Windows"

    First install [Ubuntu](40-usbipd-windows.md#sec-usbipd-install-ubuntu) and [usbipd-win](40-usbipd-windows.md#sec-win-usbipd-install).

    Start `Ubuntu` from the Start menu, then download the prebuilt files and extract them.

    ```bash
    cd ~
    VER=v0.7.21
    ARCH=$(uname -m)
    curl -LO https://github.com/h-shiono/MRTKLIB/releases/download/$VER/mrtk-$VER-linux-$ARCH.tar.gz
    tar xzf mrtk-$VER-linux-$ARCH.tar.gz
    cd mrtk-$VER-linux-$ARCH
    ```

    Run the commands in this chapter in this Ubuntu window, except those marked `PowerShell`.

=== "macOS"

    Build it from the source code. You need the command line developer tools and [CMake](https://cmake.org/download/) (with Homebrew, `brew install cmake`).

    ```bash
    git clone --depth 1 --branch v0.7.21 https://github.com/h-shiono/MRTKLIB.git
    cd MRTKLIB
    cmake --preset default
    cmake --build build --target mrtk
    cp build/mrtk .
    ```

=== "Linux"

    Download the prebuilt files and extract them.

    ```bash
    VER=v0.7.21
    ARCH=$(uname -m)
    curl -LO https://github.com/h-shiono/MRTKLIB/releases/download/$VER/mrtk-$VER-linux-$ARCH.tar.gz
    tar xzf mrtk-$VER-linux-$ARCH.tar.gz
    cd mrtk-$VER-linux-$ARCH
    ```

    They work where `uname -m` shows `x86_64` or `aarch64`.

Run the remaining commands in this folder.
You are ready if the following command shows the version.

```bash
./mrtk --version
```

```text
mrtk (MRTKLIB ver.0.7.21 git v0.7.21)
```

## Preparing the configuration file {#sec-cui-config}

Copy the configuration file for MADOCA-PPP + wide-area ionospheric correction that comes with MRTKLIB.

```bash
cp conf/madocalib/rtkrcv_madoca_pppar_iono.toml madoca.toml
```

!!! note "Note"

    Within Japan, the wide-area ionospheric correction cannot be received yet ([About MADOCA-PPP](10-concepts.md#fig-madoca-ppp-iono-service-area)).
    The same configuration file still works there, as MADOCA-PPP without the wide-area ionospheric correction.

Find the name of the receiver's port.

=== "Windows"

    To open the port, your Ubuntu user must be in the `dialout` group.
    Type `id -nG` in the Ubuntu window. If it does not show `dialout`, add it with the following command.
    Then run `wsl --shutdown` in PowerShell, start Ubuntu again, and `cd` back to the `mrtk` folder.

    ```bash
    sudo usermod -aG dialout $USER
    ```

    Keep the Ubuntu window open, and pass the receiver to Ubuntu from PowerShell run as administrator ([how to start it](20-install-windows.md#sec-win-wsl2-powershell)).
    Replace `<BUSID>` with the number on the line where `usbipd list` shows `152a:8231` (for example, `1-4`).

    ```powershell
    usbipd list
    usbipd bind --busid <BUSID>
    usbipd attach --wsl --busid <BUSID>
    ```

    `usbipd bind` is needed only the first time. After you reconnect the receiver or shut down Ubuntu, run `usbipd attach` again.

    Back in the Ubuntu window, find the port name.

    ```bash
    ls /dev/ttyACM*
    ```

=== "macOS"

    ```bash
    ls /dev/cu.usbmodem*
    ```

=== "Linux"

    ```bash
    ls /dev/ttyACM*
    ```

    To open the port, your user must be in the `dialout` group.
    If `id -nG` does not show `dialout`, add it with the following command, restart the PC, and `cd` back to the `mrtk` folder.

    ```bash
    sudo usermod -aG dialout $USER
    ```

Two ports are shown; use one of them.
Open `madoca.toml` in a text editor, and set `path` under `[streams.input.rover]` to the port name without `/dev/`. Leave `:115200` and what follows as they are.

=== "Windows"

    ```toml
    [streams.input.rover]
    type = "serial"
    path = "ttyACM0:115200:8:n:1:off"
    format = "sbf"
    ```

=== "macOS"

    ```toml
    [streams.input.rover]
    type = "serial"
    path = "cu.usbmodem12345678901:115200:8:n:1:off"
    format = "sbf"
    ```

=== "Linux"

    ```toml
    [streams.input.rover]
    type = "serial"
    path = "ttyACM0:115200:8:n:1:off"
    format = "sbf"
    ```

Next, set `path` under `[streams.output.stream1]` as follows. The solution is then saved to a file named with the date and time the run started.

```toml
[streams.output.stream1]
type = "file"
path = "madoca_%Y%m%d_%h%M%S.pos"
format = "llh"
```

!!! note "Note"

    - With the original setting, every run **overwrites** the same file.
    - The date and time in the file name are in GPS time, which is within a minute of UTC.

## Running positioning {#sec-cui-run}

```bash
./mrtk run -s -o madoca.toml
```

`-s` starts positioning right away. `rtkrcv>` appears as below, and you can type commands.

```text
no navigation data: rtkrcv.nav
Error: vt is NULL

** rtkrcv(MRTKLIB ver.0.7.21 git v0.7.21) console (h:help) **
rtkrcv>
```

!!! note "Note"

    You can ignore the first two lines.
    `no navigation data` is shown when there is no navigation data saved by a previous run.

!!! warning "Caution"

    Positioning stops when the PC goes to sleep.
    On macOS, the following command keeps the Mac from going to sleep by itself while positioning. Keep the lid of a laptop open.

    ```bash
    caffeinate -i ./mrtk run -s -o madoca.toml
    ```

### Checking reception {#sec-cui-run-stream}

Type `stream` and press `Enter`.

```text
rtkrcv> stream
Stream       Type     Fmt   S    In-byte  In-bps   Out-byte Out-bps Path                     Message
input1       serial   sbf   C     170452   63619          0       0 cu.usbmodem12345678901:1 /dev/cu.usbmodem12345678901
```

The receiver's data is arriving if `In-byte` of `input1` keeps rising and `In-bps` is not `0`.

If it stays at `0`, exit with `shutdown` and change the port name in `madoca.toml` to the other one.
A receiver configured from the web UI outputs only on **the port it was connected to when you configured it**.

### Checking the positioning status {#sec-cui-run-status}

Type `status` to see the positioning status. The main items are as follows.

| Item | Meaning |
| --- | --- |
| `solution status` | The solution type. `PPP` is a float solution, including while it converges; `fix` is a solution with its ambiguities resolved |
| `# of satellites rover` | The number of satellites being received |
| `# of valid satellites` | The number of satellites used for positioning |
| `pos xyz float std (m) rover` | The standard deviation of the estimated position. It gets smaller as the solution converges |

With a number of seconds, as in `status 1`, the display is updated at that interval. Press `Ctrl` + `C` to stop updating.

!!! warning "Caution"

    For a while after positioning starts, the position can be off by several metres even when `fix` is shown.
    Wait until the position stops moving before you use the result.

## Positioning results {#sec-cui-output}

The solution is saved to a text file with a name like `madoca_20261229_080612.pos`, one line per second.

```text
%  GPST                  latitude(deg) longitude(deg)  height(m)   Q  ns   sdn(m)   sde(m)   sdu(m) ...
2026/12/29 08:09:15.000   35.xxxxxxxxx  139.xxxxxxxxx    xx.xxxx   6  14   0.3389   0.3510   0.6274 ...
```

| Column | Meaning |
| --- | --- |
| `Q` | The solution type. `1` is FIX, `6` is PPP |
| `ns` | The number of satellites used for positioning |
| `sdn` / `sde` / `sdu` | The standard deviations in the north, east and up directions |

!!! tip "Sending the solution to another application"

    Set `[streams.output.stream2]` as follows to output the solution as NMEA over TCP/IP.

    ```toml
    [streams.output.stream2]
    type = "tcpsvr"
    path = ":2101"
    format = "nmea"
    ```

    For how to check the connection, see [Appendix: Solution Output](81-appendix-output.md#sec-output-tcpsvr-verify).

!!! warning "Caution"

    This output has no authentication, and **other devices on the same LAN can connect to it**.
    On a network you do not trust, such as shared Wi-Fi, do not use it, or restrict connections to `2101` with the PC's firewall.
    The steps in the appendix that change what the start scripts expose are for Docker. They have no effect on `mrtk` run from the command line.

## Exiting {#sec-cui-stop}

Type `shutdown` and press `Enter`. `Ctrl` + `C` does not exit.

```text
rtkrcv> shutdown
rtk server shutdown ...
```

!!! note "On Windows"

    While the receiver is passed to Ubuntu, web browsers on Windows cannot use it.
    Before you use the web UI, run the following command in PowerShell to return the receiver to Windows.

    ```powershell
    usbipd detach --busid <BUSID>
    ```

This completes positioning from the command line.

## Learn more {#sec-cui-more}

- [Quick Start: MADOCA-PPP](https://h-shiono.github.io/MRTKLIB/guide/quickstart-madoca-ppp/) — steps for post-processing, and what the settings mean
- [CLI Reference](https://h-shiono.github.io/MRTKLIB/guide/cli/) — every `mrtk` command
- [Configuration (TOML)](https://h-shiono.github.io/MRTKLIB/guide/configuration/) — how to write the configuration file
- [Installation](https://h-shiono.github.io/MRTKLIB/getting-started/install/) — requirements and build details

These are in the MRTKLIB documentation.
