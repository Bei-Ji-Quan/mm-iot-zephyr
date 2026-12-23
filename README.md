# IoT Zephyr Module (Alpha Port)

## Overview

This alpha module includes drivers and sample applications to add Morse Micro HaLow Wi-Fi to the [Zephyr RTOS Project](https://www.zephyrproject.org/). The module is based on the 2.13.1 release of the [MM-IoT-SDK](https://github.com/MorseMicro/mm-iot-sdk).

## What is an Alpha Port

Morse Micro will provide Alpha ports of its software for some platforms. These ports are not part of the standard test and development cycle for a software release and may be incomplete in the set of supported features. They intend to provide a starting point for integrating Morse Micro software to projects based on these platforms.

# nRF Connect SDK Setup and HaLow Project Guide

This guide explains how to install VS Code, the nRF Connect SDK (NCS), and its toolchain on Windows, and how to build and flash HaLow samples from [Bei-Ji-Quan/mm-iot-zephyr](https://github.com/Bei-Ji-Quan/mm-iot-zephyr.git). The installation and project setup steps are described below.

## 1. Versions and Hardware

This guide uses **NCS v3.4.0 and its matching toolchain**. The samples have been built on Windows using this version and the following boards:

| Board | Host MCU | HaLow chip | Board Target |
| --- | --- | --- | --- |
| Heltec RC5468 | Nordic nRF54LM20A | MM6108 | `heltec_rc5468/nrf54lm20a/cpuapp` |
| Heltec RC5488 | Nordic nRF54LM20A | MM8108 | `heltec_rc5488/nrf54lm20a/cpuapp` |

Verify the chip model against your hardware and board definition. Use a USB cable that supports data transfer, and connect power, antennas, and the debug interface as required by the board. The instructions below use the onboard CMSIS-DAP debugger and serial settings of **115200 baud, 8N1, no flow control**.

## 2. Install VS Code, the SDK, and the Toolchain

### 2.1 Download and Install VS Code and Git

1. Open the [Visual Studio Code download page](https://code.visualstudio.com/download) and download the Windows installer.
2. Run the installer, complete the setup wizard, and start VS Code.
3. Download and install Git from the [Git for Windows download page](https://git-scm.com/download/win). Make sure Git is available from the command line.
4. Reopen the terminal after installation and run `git --version`. A version number indicates that Git is available.

![Example VS Code download page](docs/images/ncs-setup/vscode-download.png)

### 2.2 Install the nRF Connect Extension

1. Click **Extensions** in the VS Code activity bar, or press `Ctrl+Shift+X`.
2. Search for **nRF Connect for VS Code Extension Pack**, confirm that the publisher is Nordic Semiconductor, and click **Install**.
3. Wait for the extension pack and its dependencies to finish installing. The pack includes nRF Connect, Kconfig, DeviceTree, and other components. Reload the window if prompted.
4. Click the **nRF Connect** icon in the activity bar to open the nRF Connect view.

![Installing the nRF Connect extension pack in VS Code](docs/images/ncs-setup/extension-pack.png)

![Example components included in the nRF Connect extension pack](docs/images/ncs-setup/extension-components.png)

### 2.3 Install the nRF Connect SDK and Toolchain

1. In the nRF Connect view, select **Install SDK**, then select **nRF Connect SDK**.

   ![Selecting Install SDK in the nRF Connect view](docs/images/ncs-setup/install-sdk.png)

2. Find **v3.4.0** in the list of available SDKs.

   ![Example SDK version selection](docs/images/ncs-setup/sdk-selection.png)

   The screenshot illustrates the selection interface and shows v3.3.0; select v3.4.0 for this guide.

3. Install the toolchain: in the nRF Connect view, select **Install Toolchain**, then find **v3.4.0** in the list of available toolchains.

   ![Example toolchain version selection](docs/images/ncs-setup/install-toolchain.png)

4. Wait for the download and installation to finish. The packages are large, so maintain a network connection and allow sufficient disk space. If installation fails, retry from the management interface.

## 3. Get the Project and Submodules

It is recommended to place the SDK and repository on the same disk partition. The examples below use `C:`; adjust the paths for your environment. Open an nRF Terminal and run:

```powershell
git clone --recurse-submodules https://github.com/Bei-Ji-Quan/mm-iot-zephyr.git
```

The repository references submodules including `submodules/mm-iot-sdk` and `submodules/morse-firmware`. An incomplete download can cause build failures due to missing SDK source, firmware, or header files.

Common directories:

| Path | Purpose |
| --- | --- |
| `boards/heltec/` | RC5468 and RC5488 board definitions, BCF files, and debug scripts |
| `drivers/wifi/morsemicro/` | Morse Micro Zephyr driver |
| `samples/halow_client/` | STA connection, network shell, and throughput test sample |
| `samples/ap_mode/` | AP, DHCP server, and UDP echo sample |
| `samples/porting_assistant/` | Hardware porting checks |
| `submodules/mm-iot-sdk/` | Morse Micro SDK source and firmware |

## 4. Build and Flash Firmware

Use **File → Open Workspace from File…** to open `heltec-mm-iot-zephyr.code-workspace` in the repository.

### 4.1 Build a Sample

The **Applications** area lists several sample applications:

1. Select a sample and click **Add build configuration**.
2. Enter `heltec` in **Board Target** on the right, then select `heltec_rc5468/nrf54lm20a/cpuapp` from the list.
3. Click **Generate and Build**.

![Selecting a Heltec board and generating a build configuration](docs/images/ncs-setup/select-board.png)

Wait for the build to complete.

![Example successful build output](docs/images/ncs-setup/build-success.png)

### 4.2 Flash the Firmware

Connect the target board and verify that it appears under **Connected Devices**. Click **Flash** in the **Actions** area, select the target device, and click **OK**.

![Selecting the target device and flashing the firmware](docs/images/ncs-setup/flash.png)

Wait for flashing to complete.

![Example successful flash output](docs/images/ncs-setup/flash-success.png)

## 5. Run the STA and AP Samples

### 5.1 STA: Scan and Connect

Open the STA board's serial terminal and press Enter to access the Zephyr shell:

```text
wifi scan
```

Wait for `Scan request done`, then connect to a HaLow AP. For an open network:

```text
wifi connect -s MorseMicroAP
```

For an AP using WPA3-SAE, replace the SSID and password in the following example with your own:

```text
wifi connect -s "your-ssid" -p "your-password" -k 3 -w 2
```

Wait for `Connected` and the DHCP address message, then check:

```text
wifi status
net iface
```

`State: COMPLETED` indicates that the STA is associated; also check `net iface` for a valid IPv4 address. The shell may show `Band: UNKNOWN` for HaLow, which alone does not indicate a connection failure.

In the STA's `prj.conf`, `CONFIG_WIFI_MORSEMICRO_DISABLE_POWER_SAVE=n` means that 802.11 power save is not explicitly disabled. If the board has WAKE/BUSY pins, check the generated `build/.../zephyr/.config` for `CONFIG_WIFI_MORSEMICRO_POWERSAVE=y`. Set the former option to `y` to build a version with 802.11 power save disabled, then rebuild and reflash. The `wifi ps` query may fail with some driver versions, so it cannot by itself confirm the runtime power-save state.

### 5.2 AP: Automatic Startup and Configuration

On startup, `samples/ap_mode` creates an open AP, configures a static address, and starts a DHCP server. The current sample defaults are SSID `MorseMicroAP`, AP address `192.168.4.1/24`, and a DHCP pool starting at `192.168.4.2`. Use `net iface` on the serial terminal to inspect the AP interface.

AP settings including SSID, IP address, channel, and bandwidth are defined in `samples/ap_mode/Kconfig` and `samples/ap_mode/prj.conf`; the STA region is configured in `samples/halow_client/prj.conf`. The default samples use US settings. **Before deployment, select a region and channel that are legal for your location and supported by the BCF and hardware**, and ensure that both devices use compatible settings.

The current AP sample defaults to primary channel 41 and 8 MHz bandwidth. In one RC5488 AP / RC5468 STA test, the STA did not find the AP at 8 MHz; it connected after changing the AP bandwidth selection to `CONFIG_AP_BANDWIDTH_2MHZ=y`, rebuilding, and reflashing. This is an observation from a particular environment, not a general compatibility conclusion. Select only one `CONFIG_AP_BANDWIDTH_*` option when changing bandwidth.

### 5.3 Optional: Bidirectional TCP Test

The following assumes the AP is `192.168.4.1`, the STA is `192.168.4.2`, and zperf is enabled in the build. Enter each command in the appropriate board's serial terminal.

Start a receiver on the AP:

```text
zperf tcp download 5001 192.168.4.1
```

Upload from the STA to the AP for 10 seconds:

```text
zperf tcp upload 192.168.4.1 5001 10 1024
```

For the reverse direction, start the receiver on the STA, then upload from the AP:

```text
# STA serial terminal
zperf tcp download 5001 192.168.4.2

# AP serial terminal
zperf tcp upload 192.168.4.2 5001 10 1024
```

The lines beginning with `#` identify the serial terminal and do not need to be entered on the devices. Adjust the addresses to match the actual DHCP assignment. Run `zperf tcp --help` to see the options supported by the current firmware.

## 6. Measured Throughput

The following are observed rates from individual tests, not guaranteed performance. Results depend on radio conditions, bandwidth, configuration, traffic, and test duration.

With **MM6108 as AP**, **MM8108 as STA**, an **8 MHz** channel, and MM8108 802.11 power save disabled, short tests produced approximately:

| Protocol | STA → AP | AP → STA |
| --- | ---: | ---: |
| TCP | about 2 Mbit/s | about 1.6Mbit/s |
| UDP | about 3.5 Mbit/s | about  3 Mbit/s |

With **MM6108 as STA**, **MM8108 as AP**, and a **2 MHz** channel, a 15-minute observation included eight completed 10-second TCP tests in each direction. The STA build enabled power-save support and did not explicitly disable 802.11 power save; runtime mode could not be confirmed using `wifi ps`.

| Protocol | STA → AP | AP → STA |
| --- | ---: | ---: |
| TCP, average of eight tests | 1.69 Mbit/s | 1.57 Mbit/s |

The 2 MHz observation used intermittent TCP traffic, not a continuous 15-minute throughput test. No corresponding UDP result was recorded for that configuration.

## 7. Known Issues

- With MM8108 802.11 power save enabled, a `-32768` error has occasionally been observed around connection loss. The value is a generic SDK failure code, and the underlying cause has not been confirmed.

  Example of a complete error line captured from the MM8108 STA serial output:

  ```text
  E   250585 dr morse_yaps_hw_update_status[608] Error reading yaps status registers: -32768
  ```

  The same message appeared repeatedly in the captured output. The numeric timestamp is from that particular run.
