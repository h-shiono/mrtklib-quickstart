# Using the UI

<!-- Connecting the receiver through the browser, configuring it, and running
     real-time PPP (the educational core). Written for the default path;
     40-usbipd-windows lists what differs when the receiver is passed into
     the container. -->

## Flow {#sec-flow}

In this chapter you connect and configure the receiver from the web browser, and run real-time PPP positioning.
The flow is as follows.

```mermaid
flowchart LR
  rcv(mosaic-G5) -- "USB (SBF)" --> browser["Web browser<br/>(Web Serial API)"]
  browser --> streams["Streams<br/>TCP Server :9000"]
  streams --> rt["Real-time<br/>Rover: TCP Client"]
```

1. In `Streams`, the data from the receiver port that the web browser opened is received and served over TCP.
2. In `Real-time`, that data is the rover input for PPP positioning.

!!! danger "Important"

    The connection to the receiver lasts **only while the tab showing the MRTKLIB Console is open**.
    Closing or reloading the tab disconnects the receiver, and positioning stops.
    Keep the tab open while positioning.

    On Windows, to keep positioning after the tab is closed, use the method in [Passing the receiver into the container with usbipd-win (Windows)](40-usbipd-windows.md).
    On macOS and Linux, you can run positioning without the web browser; see [Using the Command Line](70-cui.md).

## Connecting and configuring the receiver {#sec-connect-receiver}

### Creating a stream {#sec-connect-receiver-stream}

Open `Streams` from the top of the screen, and set the following values on `Stream 1`.

<figure class="md-table-figure" markdown id="tbl-setup-stream">
<figcaption>Settings of Stream 1</figcaption>

| Item | Value |
| --- | --- |
| Input Type | Browser serial |
| Input baud rate | `115200` |
| Outputs Type | TCP Server |
| Outputs Path | `:9000` |

</figure>

![](../assets/img/mrtklib-streams.png)

!!! note "Note"

    If you cannot select `Browser serial`, see [Browser serial cannot be selected](90-troubleshooting.md#sec-troubleshooting-browser-serial-disabled).

### Choosing the receiver's port {#sec-connect-receiver-port}

Click `Start All` to start the stream.
The web browser shows a dialog for choosing a serial port.

Select a port labeled `Septentrio USB Device` from the list, and click **Connect** (「接続」 in the Windows and macOS screenshots).

=== "Windows"

    ![](../assets/img/windows/edge-serial-port.png)

=== "macOS"

    ![](../assets/img/macos/chrome-serial-port.png)

    `cu.Bluetooth-Incoming-Port`, `cu.debug-console`, and the names of Bluetooth devices are not the receiver. Do not select them.

=== "Linux"

    ![](../assets/img/linux/chrome-serial-port.png)

    `ttyS0` and similar entries are the PC's own serial ports, not the receiver. Do not select them.

!!! note "Note"

    The receiver appears as two ports (for example `COM4` and `COM5` on Windows, two names starting with `cu.usbmodem` on macOS, or `ttyACM0` and `ttyACM1` on Linux).
    The receiver configuration in the next step sets the receiver **to output SBF on the port you connected to**, so you can choose either the first time. From the second time on, choose the port you configured.

    This guide was verified on one of the two ports.
    If it does not work, stop the stream and choose the other port.

### Configuring the receiver {#sec-connect-receiver-config}

With the stream still running, open the `Receiver` tab.
The receiver model (`mosaic-G5`) and its current settings are read, and the name of the port you are connected to (`USB1` or `USB2`) is shown.

1. Select `MADOCA-PPP (QZSS L6E)` from `Preset`.
2. Leave `into Stream…`, to its right, as it is first selected, and click `Load`.
3. `… commands to send` and `Apply` appear at the bottom. Click `Apply` to send the settings to the receiver.
4. Click `Save to boot`, then `Save` in the confirmation, to save the settings in the receiver.

![](../assets/img/mrtklib-receiver.png)

!!! note "Note"

    - The number in `into Stream…` is **the number of an SBF output of the receiver**. It is not the MRTKLIB Console's `Stream 1` that you set up in [Creating a stream](#sec-connect-receiver-stream).
    - The one selected at first is the stream that outputs to the port you are connected to. The preset replaces what it outputs. If there is none, an unused number (marked `(new)`) is selected.
    - If you select a stream that outputs to another port, it keeps outputting to that port, and no messages arrive.
    - Click `… commands to send` to see the commands.
    - The `MADOCA-PPP (QZSS L6E)` preset sets up tracking of the QZSS L6 signal and output of the messages MADOCA-PPP needs (observations, navigation data, the L6E corrections and the L6D wide-area ionospheric corrections).
    - After `Save to boot`, the settings survive a power cycle of the receiver. **From the second time on, you can skip this section if you choose the port you configured.** No messages arrive on the other port until you repeat the steps in this section with it.
    - To learn what the settings are in detail, see [Appendix: Receiver Setup](80-appendix-receiver-setup.md).

### Checking reception {#sec-connect-receiver-verify}

Open the `Messages` tab and confirm that messages from the receiver (`MeasEpoch`, `QZSRawL6E` and so on) are arriving.

![](../assets/img/mrtklib-messages.png)

!!! note "Note"

    - Click a message in the list to see its reception per satellite on the right.
    - Messages whose names end in `Nav`, such as `GPSNav` and `QZSNav`, arrive only when their content is updated. It is fine if they do not appear in the list right away.

If no messages arrive, see [No messages arrive from the receiver](90-troubleshooting.md#sec-troubleshooting-no-messages).

## Running real-time PPP positioning {#sec-run-ppp}

### Loading the configuration file {#sec-run-ppp-load-preset}

Open `Real-time` from the top of the screen, and click the bookmark icon to open `Presets`.

Load the preset labeled `QZSS MADOCA (PPP-Kinematic)` (the one marked `BUILT-IN`) by clicking the ↓ icon to its right, then `Load` in the confirmation.
The list cuts the name off, as in `QZSS MADO...`.

![](../assets/img/mrtklib-presets.png)

!!! note "Note"

    A preset sets the positioning mode and the kind of corrections, but it does not change the input streams, which you set next.

### Configuring the rover {#sec-run-ppp-configure-rover}

In `Rover` under `I/O Streams`, set the following values.

<figure class="md-table-figure" markdown id="tbl-setup-rover">
<figcaption>Rover settings</figcaption>

| Item | Value |
| --- | --- |
| Type | TCP Client |
| Path | `localhost:9000` |
| Format | Septentrio SBF |

</figure>

![](../assets/img/mrtklib-rover.png)

!!! note "Note"

    The port number in `Path` (`9000`) must match the TCP Server port you set in [Creating a stream](#sec-connect-receiver-stream).
    The corrections arrive in the same SBF stream as the observations, so there is no `Correction` input to set.

### Starting positioning {#sec-run-ppp-start}

Click `Start` to begin positioning.
On the first run, it takes a little time before positioning starts because navigation data must be acquired.

At the bottom of the screen, confirm that the input is *receiving*.
The number of satellites rises, and the solution type moves from `Single` to `PPP` (a float solution) and then `Fix`.

The following is an example of the screen with a FIX solution, from a mosaic-G5 P3 with an open sky view. The configuration panel on the left is collapsed.

![](../assets/img/mrtklib-realtime.png)

Where the [wide-area ionospheric correction](10-concepts.md#fig-madoca-ppp-iono-service-area) can be received, it takes less time to get a FIX solution. Within Japan, it cannot be received until QZS7 starts its services (planned for late February 2027).
Where the sky is obstructed, the solution may stay float and not reach FIX.

!!! warning "Caution"

    For a while after positioning starts, the position can be off by several metres even when `Fix` is shown.
    Wait until the position in the `2D` view stops moving before you use the result.

### Switching charts {#sec-run-ppp-chart}

In `Chart`, you can show or hide `2D` / `Map` / `Sky / SNR` / `Time series` by clicking each of them.

![](../assets/img/mrtklib-chart.png)

### Checking the positioning parameters {#sec-run-ppp-processing-config}

Open each item of the configuration to check the details of the positioning parameters.

!!! note "Note"

    The settings cannot be changed while positioning runs (they are read-only).
    To change a setting, stop positioning with `Stop` first.

## This completes the MADOCA-PPP experience 🎉

When you're finished, follow the shutdown steps ([Windows](60-stop-windows.md) / [macOS](61-stop-macos.md) / [Linux](62-stop-linux.md)) to stop the container.

!!! tip "Tip"

    If you are running this tutorial within Japan, you can also try CLAS (PPP-RTK) positioning.
    Just switch the receiver preset to `CLAS PPP-RTK (QZSS L6D)` and the `Real-time` preset to `QZSS CLAS (PPP-RTK)`.
    Try it and see how it differs from MADOCA-PPP.

For services other than MADOCA-PPP and CLAS, such as Galileo HAS, see [Other open correction services](11-other-services.md).

If you want to learn more, refer to the following links.

- [Michibiki Website](https://qzss.go.jp/index.html)
- [Septentrio mosaic-G5 P6](https://www.septentrio.com/ja/products/gnss-receivers/gnss-receiver-modules/mosaic-G5-P6)
    - Evaluation kit
        - 🇯🇵: [4-Frequency Compass & Full RTK Feature Compact Module](https://shop.cqpub.co.jp/hanbai/books/I/I100637.htm)
        - 🇬🇧: [mosaic-go G5 P6 GNSS module receiver evaluation kit](https://shop.septentrio.com/en/shop/mosaic-go-g5-p6-gnss-module-receiver-evaluation-kit)
- MRTKLIB:
    - [MRTKLIB (Overview)](https://hatognss.dev/oss/mrtklib/)
        - [MRTKLIB (GitHub)](https://github.com/h-shiono/MRTKLIB) ([documentation](https://h-shiono.github.io/MRTKLIB/))
        - [mrtklib-docker-ui (GitHub)](https://github.com/h-shiono/mrtklib-docker-ui) ([documentation](https://h-shiono.github.io/mrtklib-docker-ui/))
        - [mrtklib-quickstart (GitHub)](https://github.com/h-shiono/mrtklib-quickstart) ([documentation](https://h-shiono.github.io/mrtklib-quickstart/))
    - [Zenn (hato.GNSS)](https://zenn.dev/hatognss) (technical articles by the MRTKLIB maintainer)

## If something goes wrong

- [Troubleshooting](90-troubleshooting.md)
