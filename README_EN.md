# MIPSLE CUPS: Network Printing on OpenWrt Routers

[简体中文](README.md) · [GitHub Releases](https://github.com/ywk20190318/mipsle-cups/releases) · [Printer porting guide](docs/PRINTER_PORTING_EN.md)

This is an independent OpenWrt package project for the **JDCloud RE-SP-01B (MediaTek MT7621)**. The target is OpenWrt 25.12.5, `ramips/mt7621`, `mipsel_24kc`, MIPS little-endian with musl soft-float ABI.

> **Status:** The project now contains four packages: CUPS, Ghostscript, the HP1010 driver, and a LuCI graphical management interface. GitHub Actions validates the SDK build and static UI payload; CI also runs a host-side test for the HP1010 PCL-XL stream injector. The packages have **not** yet passed end-to-end printing on a physical HP LaserJet 1010. Other printer models are not supported merely by installing these packages.

## Downloads

Download the four APKs from [GitHub Releases](https://github.com/ywk20190318/mipsle-cups/releases):

| Package | Purpose |
|---|---|
| `cups-2.2.12-r1.apk` | CUPS scheduler/server, IPP service, USB backend, and command-line tools |
| `ghostscript-10.08.0-r1.apk` | PDF/PostScript interpreter; the HP1010 filter uses its `pxlmono` device |
| `hp1010-driver-1.0-r1.apk` | HP LaserJet 1010 PPD, filter wrapper, and PCL-XL session-sequence injector |
| `luci-app-cups` | LuCI printer management page: USB discovery, queue add/delete/enable/disable, job cancellation, service controls, and logs |

Each Release includes a `SHA256SUMS` file. Verify checksums before installation and confirm that your router uses `mipsel_24kc`. These are not universal OpenWrt packages for every architecture.

## Components

- **CUPS 2.2.12**: print scheduler, IPP, USB backend, command-line tools, and procd service script.
- **Ghostscript 10.08.0**: PDF/PostScript rendering and the `pxlmono` device used by the HP1010 compatibility path.
- **HP1010 Driver 1.0**: HP LaserJet 1010 PPD, Ghostscript wrapper, and a filter that inserts the specific eight-byte PCL-XL session sequence.
- **LuCI CUPS interface**: after installation, open **Services → Printer Management** in LuCI to manage common printing tasks.
- **Avahi service record**: DNS-SD metadata for announcing a shared IPP queue on the LAN. Android/Mopria discovery and printing still require real-world validation.

## Target and limitations

| Item | Value |
|---|---|
| Router | JDCloud RE-SP-01B / MediaTek MT7621 |
| Target | OpenWrt `ramips/mt7621`, `mipsel_24kc` |
| ABI | MIPS little-endian, musl, soft-float |
| OpenWrt SDK | 25.12.5 |
| Printer model | HP LaserJet 1010 (not 1018/1020) |
| Physical printer test | Not completed |
| Android / Mopria | Avahi record included; end-to-end testing pending |

The HP LaserJet 1010 is a host-based printer. A generic PCL5e driver or a driver for a nearby model is not a safe substitute. This project uses Ghostscript `pxlmono` plus an HP1010-specific PCL-XL session-sequence workaround. Do not infer HP1010 support from HP LaserJet 1018/1020 support.

## Installation overview

1. Download the four APKs and checksum file from Releases.
2. Transfer the APKs to the router and verify SHA256.
3. Install them with OpenWrt 25.12's `apk` package manager and resolve runtime dependencies from compatible feeds.
4. Open **Services → Printer Management** in LuCI and confirm CUPS status and detected USB devices.
5. Select the USB device and driver, then create the queue. The page also supports queue enable/disable/delete and job cancellation.
6. Print a simple PDF, then a multi-page PDF; inspect CUPS error logs and printer status.
7. Only then test LAN IPP, Avahi/mDNS, and Android system print service discovery.

**Never expose TCP 631 to the WAN.** Restrict CUPS management and IPP access to trusted LAN clients. Publish mDNS only on the intended LAN interface.

See the [printer porting and build guide](docs/PRINTER_PORTING_EN.md) for detailed checks and troubleshooting.

## Porting drivers for other printers

These APKs do not include drivers for arbitrary printer models. A new model normally needs its own:

1. Exact model identification and print-language/data-stream documentation (PCL, PostScript, PCL-XL, PWG Raster, URF, or vendor-private language).
2. PPD for a legacy CUPS driver, or verified IPP Everywhere/PWG Raster support for driverless printing.
3. Required filters/renderers and their runtime dependencies.
4. USB/network backend URI, device permissions, and queue configuration.
5. Automated sample tests and physical print validation.

Start with [docs/PRINTER_PORTING_EN.md](docs/PRINTER_PORTING_EN.md). It explains how to add an OpenWrt package, edit a PPD/filter, declare dependencies, add CI checks, and decide whether an existing Ghostscript path can be reused. Do not claim a driver port is complete just by renaming a PPD.

## Build from source

The GitHub Actions workflow downloads and verifies the official OpenWrt 25.12.5 MT7621 SDK, then cross-compiles CUPS, Ghostscript, and the HP1010 driver. See the repository's **Actions** tab for logs and build artifacts.

Basic commands inside the matching official SDK:

```sh
make defconfig
make package/ghostscript/compile V=s -j2
make package/cups/compile V=s -j2
make package/hp1010/compile V=s -j2
make package/luci-app-cups/compile V=s -j2
```

Different OpenWrt releases, targets, architectures, libc/ABIs, and package formats are not interchangeable. Download the matching SDK and rebuild all dependencies when changing targets.

## Licensing and contributions

Respect the upstream license of each component. Ghostscript is AGPL-3.0-only; consult the package metadata and upstream source for CUPS and the HP1010 filter licensing details. For a new printer model, include the exact model, evidence for its data stream, PPD/filter, dependencies, and reproducible test samples.

Issues and reproducible test reports are welcome.


## One-file offline installation (recommended)

Download one complete ZIP archive on your computer:

[**Download the complete CUPS + HP1010 offline installer (ZIP)**](https://github.com/ywk20190318/mipsle-cups/releases/download/v1.0.0/cups-hp1010-offline-v1.0.0.zip)

The archive contains everything needed:

- All four APK packages: CUPS, Ghostscript, HP1010 driver, and LuCI interface
- `install-cups.sh`: the installer
- `SHA256SUMS`: checksums for the four APK files

You do not need to download the APKs or installer separately. The router does not need to access GitHub.

Upload the ZIP to `/tmp` on the router, then run as root:

```sh
cd /tmp && unzip -o cups-hp1010-offline-v1.0.0.zip -d cups-install && cd cups-install && sh install-cups.sh
```

The installer reads all four APKs from the extracted directory. Checksums detect damaged or replaced files; installation proceeds only after verification. `apk update` still requires access to the configured OpenWrt package feeds. The installer itself does not download from GitHub, use a proxy, format storage, or write to `/dev/mtd*`.

If the ZIP asset is not yet visible on the Release page, the automatic packaging workflow has not finished. Refresh the Release page later; do not fall back to the old five-file procedure.

**Security and testing:** Never expose CUPS TCP port 631 to the WAN. Successful builds and checksum verification do not prove physical printing; HP LaserJet 1010 output and Android/Mopria discovery still require hardware testing.
