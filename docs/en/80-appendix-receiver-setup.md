# Appendix: Receiver Setup

<!-- Appendix: manual receiver configuration via RxControl.
     The receiver is normally configured in the UI (Receiver tab), or by
     start-usbipd.bat on the usbipd path; this chapter is for understanding
     the settings and for manual fallback / verification.
     Consolidates the former Windows/Linux and macOS receiver-setup chapters. -->

!!! note "Note"

    You normally configure the receiver in the `Receiver` tab of the UI ([Using the UI](50-using-ui.md#sec-connect-receiver-config)).
    If you use usbipd-win, the startup script (`start-usbipd.bat`) does it automatically.

    This chapter is a reference for when you want to **understand what those settings are**, or to **configure / verify them manually** with Septentrio's tool (RxControl).
    Installing RxTools, which this chapter uses, is optional; no other step of this guide needs it.

## Why this configuration is needed {#sec-appendix-why}

Positioning with MADOCA-PPP applies the **correction data** delivered from QZSS L6 to the **raw measurements** (pseudorange and carrier phase) measured by the receiver itself, and performs the computation.
Since the positioning computation is performed by the MRTKLIB engine inside the container, the receiver must be set to **output both in SBF format**.
The configuration below is the minimum setup for this.

| Setting | Why it's needed |
| --- | --- |
| **Track the QZSL6 signal** | Needed to track and receive the L6 signal. This provides `QZSRawL6E` (MADOCA-PPP: orbit, clock, and bias corrections) and `QZSRawL6D` (wide-area ionospheric correction). |
| **Track all constellations (All)** | Needed to obtain raw measurements for the augmented GPS / GLONASS / Galileo / BeiDou / QZSS constellations. |
| **Output SBF to a USB port (`USB1`)** | MRTKLIB receives SBF from the receiver's USB serial port. `COM1` is a physical serial port and is not exposed over USB. There are two USB ports, `USB1` and `USB2`; this chapter uses `USB1`. |
| **`Support` message group** | Bundles raw measurements (`MeasEpoch`), navigation data, and `QZSRawL6D/E`, providing the inputs required for PPP. |
| **Save to `Boot`** | Needed so the configuration persists after power-cycling. |

!!! note "How the UI preset differs"

    The `MADOCA-PPP (QZSS L6E)` preset in the `Receiver` tab of the UI selects the messages it needs one by one, instead of the `Support` group.
    It outputs them on the port you are connected to at that moment (`USB1` or `USB2`).
    Its navigation data covers GPS / Galileo / QZSS; navigation data for GLONASS and BeiDou is not included (mrtklib-docker-ui v0.5.1).

The following are the steps to manually configure the above using the RxControl GUI (common to Windows / Linux; screenshots are from Windows).

## Installing RxTools {#sec-win-rxtools}

### Download RxTools {#sec-win-rxtools-download}

From [https://www.septentrio.com/en/products/gps-gnss-receiver-software/rxtools#resources](https://www.septentrio.com/en/products/gps-gnss-receiver-software/rxtools#resources), download `RxTools v26.1.0 Installer (Windows 64-bit)`.

!!! note "Note"

    When downloading, you must enter the following information:

    Email address, name, country, affiliation, industry

### Install RxTools {#sec-win-rxtools-install}

Run the downloaded `RxTools v26.1.0 Installer (Windows 64-bit)` and follow the installer's prompts to proceed with the installation.

On the "Select Components" screen, leave everything checked and click "Next".

![](../assets/img/windows/rxtools-install-component.png)

As you proceed, "Ready to Install" is displayed; click "Install".

When the screen displays "Do you want to allow this app to make changes to your device?", select "Yes".

As the installation proceeds, the following popup is displayed; click "OK".

![](../assets/img/windows/rxtools-install-usb-driver.png)

This completes the installation of RxTools.

## Connecting the receiver (Windows, Linux) {#sec-appendix-connect}

!!! warning "Caution"

    Before reading this section, complete the "RxTools" installation ([Windows](#sec-win-rxtools)) first.

Using a USB cable, connect the receiver to a Windows or Linux PC.
When the connection succeeds, the receiver's PWR LED lights up red.

## Configuring the receiver (Windows, Linux) {#sec-appendix-config}

!!! note "Note"

    In RxControl, the naming of ports differs between dialogs (for example, `Port 2` in the connection setup versus `COM1` in the SBF output setup). This is how Septentrio's tool works. Since this can be confusing, at each step select exactly the port shown in the screenshot.

### Launching RxControl {#sec-appendix-config-rxcontrol}

Launch `RxControl`.

On first launch, the `Connection Setup` dialog appears.
Select `Serial Connection` > `Create New...`, then click `Next >`.

![](../assets/img/windows/rxcontrol-select-connection.png)

Two COM ports for the connected receiver are shown under `Serial Port`; select `Port 2`.
Set any name you like for `Connection Name`, then click `Finish`.

![](../assets/img/windows/rxcontrol-connection-setup.png)

When the connection succeeds, the `RxControl` main screen appears.

![](../assets/img/windows/rxcontrol.png)

### Configuring satellite and signal tracking {#sec-appendix-config-tracking}

Open `Navigation` > `Advanced User Settings` > `Tracking...`.

On the `Satellite Tracking` tab, check `All`.

![](../assets/img/windows/rxcontrol-satellite-tracking.png)

!!! note "Note"

    MADOCA-PPP supports `GPS`, `GLONASS`, `Galileo`, `BDS`, and `QZSS`.

Next, on the `Signal Tracking` tab, check `QZSL6`.

![](../assets/img/windows/rxcontrol-signal-tracking.png)

!!! note "Note"

    Using MADOCA-PPP requires `QZSRawL6E`.
    Here, since we perform PPP-AR/Iono positioning using the wide-area ionospheric correction that is under technical demonstration, `QZSRawL6D` is also required.
    Checking `QZSL6` enables reception of `QZSRawL6D` and `QZSRawL6E`.

Finally, click `Apply` > `OK` to apply the configuration.

### Configuring SBF output {#sec-appendix-config-sbf-output}

Open `Communication` > `Output Settings` > `SBF Output...`.

- Set `Ports` for `Stream 1` to `USB1`, and check `Support` under `SBF Messages`.
- Set `Interval` to `1 sec`.

!!! danger "Important"

    Do not select `COM1` as the output destination. It is a physical serial port, so SBF does not arrive over USB.

    With the standard steps (`start.bat`), the port you open in the web browser must match the output destination set here (`USB1`).
    The `Receiver` tab of the UI shows the name of the port you are connected to. If it shows `USB2`, select the other COM port instead.

![](../assets/img/windows/rxcontrol-sbf-output.png)

Finally, click `Apply` > `OK` to apply the configuration.

### Saving the receiver configuration {#sec-appendix-config-save}

Open `File` > `Copy Configuration`.

Set `Source` to `Current` and `Target` to `Boot`, then click `Apply` > `OK` to apply the configuration.

![](../assets/img/windows/rxcontrol-copy-configuration.png)

This completes the receiver configuration.

## Configuring the receiver (macOS) {#sec-appendix-config-macos}

On macOS, configure the receiver in the `Receiver` tab of the UI, as described in [Using the UI](50-using-ui.md#sec-connect-receiver-config).
