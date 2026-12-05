# Other open correction services

<!-- Other free, satellite-broadcast correction services the same receiver and
     UI can run. A signpost and a comparison; the step-by-step lives in the
     mrtklib-docker-ui docs, so it is linked rather than repeated here. -->

This guide is built around MADOCA-PPP, but MRTKLIB can also use other **correction data that satellites broadcast free of charge**.
Read this chapter if you are outside the MADOCA-PPP service area, or if you have tried MADOCA-PPP and want to try another service.

Every service here delivers its corrections from satellites.
You need no base station and no communication link, and you can try each one with the same receiver and the same UI as MADOCA-PPP.

## Comparing the services {#sec-other-services-comparison}

<figure class="md-table-figure" markdown id="tbl-other-services">
<figcaption>Satellite-broadcast correction services available in MRTKLIB</figcaption>

| Service | Provider | Service area | Positioning mode | Augmented GNSS | Broadcast signal |
| --- | --- | --- | --- | --- | --- |
| **MADOCA-PPP** | Japan (QZSS) | Asia and Oceania | PPP / PPP-AR / PPP-AR + wide-area ionospheric correction | GPS, GLONASS, Galileo, BeiDou, QZSS | QZSS L6E (ionospheric correction on L6D) |
| [CLAS](#sec-other-services-clas) | Japan (QZSS) | Japan | PPP-RTK | GPS, Galileo, QZSS | QZSS L6D |
| [Galileo HAS](#sec-other-services-has) | Europe (Galileo) | Global ([currently reduced](#sec-other-services-has)) | Float PPP | GPS, Galileo | Galileo E6-B |
| [BeiDou PPP-B2b](#sec-other-services-b2b) | China (BeiDou) | China and the surrounding region | Float PPP | BeiDou (BDS-3) | B2b of the BDS-3 GEOs |
| [SouthPAN PVS](#sec-other-services-pvs) | Australia and New Zealand | Australia and New Zealand | Float PPP | GPS, Galileo | SBAS L5 (PRN 122) |

</figure>

- "Positioning mode" and "Augmented GNSS" are what MRTKLIB runs with the service. It does not necessarily use everything the service broadcasts.
- For MADOCA-PPP itself, see [About MADOCA-PPP](10-concepts.md).

!!! note "Float PPP and convergence time"

    Galileo HAS, BeiDou PPP-B2b and SouthPAN PVS do not broadcast carrier-phase bias corrections.
    MRTKLIB therefore runs them as **Float PPP**, estimating the ambiguities as real values (see [Float PPP and PPP-AR/Iono](10-concepts.md#sec-ppp-modes)).
    Convergence takes tens of minutes, and the solution does not become a FIX as it does with PPP-AR or PPP-RTK.

    For the accuracy and convergence time each service publishes, refer to its official documents.

## The services {#sec-other-services-each}

### QZSS CLAS {#sec-other-services-clas}

The Centimeter Level Augmentation Service (CLAS) is broadcast on the QZSS L6D signal, for use within Japan.
In addition to satellite orbit, clock and bias corrections, it delivers ionospheric and tropospheric corrections, so **PPP-RTK** reaches centimeter-level accuracy in about 1 minute.

How it compares with MADOCA-PPP is explained in [Correction data delivered by QZSS and how it fits in](10-concepts.md#sec-qzss-corrections).

- Official information: [Centimeter Level Augmentation Service (CLAS)](https://qzss.go.jp/en/overview/services/sv06_clas.html) (QZSS website)

### Galileo HAS {#sec-other-services-has}

The Galileo High Accuracy Service (HAS) is provided free of charge by Europe's Galileo.
It broadcasts orbit, clock and code bias corrections for GPS and Galileo on the Galileo E6-B signal.
It is being built as a global service, so it may be available where QZSS is not visible.

!!! note "Note"

    HAS is currently in its Initial Service phase, with reduced coverage and performance compared with the final objectives.
    Phase biases are not provided yet[^has].
    Check the official information below for whether your region is inside the current service area.

- Official information: [Galileo High Accuracy Service (HAS)](https://www.gsc-europa.eu/galileo/services/galileo-high-accuracy-service-has) (European GNSS Service Centre)

[^has]: What is Galileo HAS?, European GNSS Service Centre, https://www.gsc-europa.eu/galileo/services/galileo-high-accuracy-service-has, accessed 2026-12-05

### BeiDou PPP-B2b {#sec-other-services-b2b}

PPP-B2b is provided free of charge by China's BeiDou.
The BDS-3 geostationary (GEO) satellites broadcast orbit, clock and code bias corrections on the B2b signal.
The service area is China and the surrounding region, and the GEOs that broadcast it are also visible from Japan.

!!! note "Note"

    - MRTKLIB positions with **BeiDou only** on PPP-B2b. The service also broadcasts orbit and clock corrections for GPS, but no GPS code biases.
    - To receive the corrections, the receiver must track the GEOs that broadcast them (C01–C04 since the PRN reassignment of April 2026).

- Official information: [BeiDou Navigation Satellite System](http://en.beidou.gov.cn/)

### SouthPAN PVS {#sec-other-services-pvs}

PVS (Precise Point Positioning Via SouthPAN) is one of the services of SouthPAN, the SBAS that Australia and New Zealand operate jointly.
It broadcasts orbit and clock corrections for GPS and Galileo on the SBAS L5 signal of a geostationary satellite (PRN 122).
SouthPAN has been available as early Open Services since September 2022[^southpan].

!!! warning "Caution"

    The signal of PRN 122 can be received in Japan too, but the corrections are generated for the service area.
    You need to be inside the service area for meaningful accuracy.

    PVS has also not yet been checked in mrtklib-docker-ui from inside the service area.

- Official information: [Southern Positioning Augmentation Network (SouthPAN)](https://www.ga.gov.au/scientific-topics/positioning-navigation/positioning-australia/about-the-program/southpan) (Geoscience Australia)

[^southpan]: Southern Positioning Augmentation Network (SouthPAN), Geoscience Australia, https://www.ga.gov.au/scientific-topics/positioning-navigation/positioning-australia/about-the-program/southpan, accessed 2026-12-05

## Trying a service {#sec-other-services-try}

The flow is the same as for MADOCA-PPP for every service. Only two things change.

1. **Receiver output**: set the receiver to track the service's signal and to output its correction messages in SBF.
2. **Positioning settings**: load the preset for the service.

<figure class="md-table-figure" markdown id="tbl-other-services-presets">
<figcaption>Settings per service (mrtklib-docker-ui v0.5.0)</figcaption>

| Service | Receiver output preset (Streams > Receiver) | Positioning preset (Real-time) |
| --- | --- | --- |
| MADOCA-PPP | `MADOCA-PPP (QZSS L6E)` | `QZSS MADOCA (PPP-Kinematic)` |
| CLAS | `CLAS PPP-RTK (QZSS L6D)` | `QZSS CLAS (PPP-RTK)` |
| Galileo HAS | `Galileo HAS (E6)` | `Galileo HAS (PPP-Kinematic)` |
| BeiDou PPP-B2b | `BeiDou PPP-B2b` | `BeiDou PPP-B2b (PPP-Kinematic)` |
| SouthPAN PVS | `SouthPAN PVS (SBAS L5)` | `SouthPAN PVS (PPP-Kinematic)` |

</figure>

For every service the rover input is `Septentrio SBF`, as with MADOCA-PPP.
Observations, navigation data and corrections all arrive in one SBF stream, so there is no separate correction input to set.

For the detailed steps, see [Real-time with open correction services](https://h-shiono.github.io/mrtklib-docker-ui/guides/realtime-services/) in the mrtklib-docker-ui documentation.

!!! warning "Caution"

    The table above describes **mrtklib-docker-ui v0.5.0**.
    The launch scripts of this guide currently start an earlier version (v0.3.0-alpha).
    That version has no presets for Galileo HAS, BeiDou PPP-B2b or SouthPAN PVS, and no receiver configuration in the UI.
    The launch scripts will be updated to v0.5.0.

!!! note "Supported receivers"

    The mosaic-G5 P3 and P6 have been confirmed to receive the QZSS L6, Galileo E6, BeiDou B2b and SouthPAN PVS (SBAS L5) signals.

### A service delivered over the internet {#sec-other-services-internet}

It is not broadcast from satellites, but MRTKLIB also supports the IGS Real-Time Service (IGS-RTS).
It delivers its corrections over NTRIP, so it needs a communication link, but it runs Float PPP in any region.
See the mrtklib-docker-ui documentation linked above for details.

## Next steps

- Starting for the first time → Install for your OS
([Windows](20-install-windows.md) / [macOS](21-install-macos.md) / [Linux](22-install-linux.md))
- Second time onward → Run for your OS
([Windows](30-run-windows.md) / [macOS](31-run-macos.md) / [Linux](32-run-linux.md))
