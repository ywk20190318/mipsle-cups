# MIPSLE CUPS: Network Printing on OpenWrt Routers

[简体中文](README.md) · [Source packages](https://github.com/ywk20190318/mipsle-cups/tree/main/package) · [Printer porting guide](docs/PRINTER_PORTING_EN.md)

This project packages CUPS, Ghostscript, an HP LaserJet 1010-specific driver, and a LuCI management page for a specific OpenWrt target.

> **Fixed archive: v1.0.5.** Automatic SDK builds and automatic releases have been disabled. Download the files directly from the repository root; you no longer need to follow a changing “latest release” URL. GitHub Release v1.0.5 is retained as the source build and validation record.

## 1. Supported platform

| Item | Target |
|---|---|
| Router | JDCloud RE-SP-01B |
| SoC | MediaTek MT7621 |
| OpenWrt | 25.12.5 |
| Target | `ramips/mt7621` |
| Package architecture | `mipsel_24kc` |
| ABI | MIPS little-endian / musl / soft-float |
| Package manager | OpenWrt 25.12 `apk` |
| Required privilege | root |

Check the router before installing:

```sh
grep -E '^(DISTRIB_RELEASE|DISTRIB_TARGET|DISTRIB_ARCH)=' /etc/openwrt_release
apk --print-arch
```

The release, target, and architecture must match OpenWrt 25.12.5, ramips/mt7621, and mipsel_24kc. Do not force-install these APKs on a different firmware or architecture.

## 2. Downloads from the repository root

All files below are stored directly in the repository root. Click a filename to view or download it. The complete ZIP is recommended.

### Complete installer bundle

- [cups-hp1010-offline.zip](cups-hp1010-offline.zip) — four APKs, both shell scripts, checksums, and reports.
- [cups-hp1010-offline.zip.sha256](cups-hp1010-offline.zip.sha256) — SHA-256 checksum of the ZIP itself.

### Four packages

| File | Purpose |
|---|---|
| [cups-2.2.12-r10.apk](cups-2.2.12-r10.apk) | CUPS print service |
| [ghostscript-10.08.0-r1.apk](ghostscript-10.08.0-r1.apk) | Ghostscript PDF/PostScript renderer |
| [hp1010-driver-1.0-r1.apk](hp1010-driver-1.0-r1.apk) | HP LaserJet 1010-specific driver |
| [luci-app-cups-1.0-r2.apk](luci-app-cups-1.0-r2.apk) | LuCI management page |

### Installer scripts

| File | Purpose |
|---|---|
| [install-cups.sh](install-cups.sh) | **One-click installer**: checks the platform, verifies all four APKs, updates package indexes, and installs the components |
| [install-hp1010.sh](install-hp1010.sh) | Local printer setup: creates the HP1010 CUPS queue after CUPS is installed and the USB printer is connected |

### Checksums and reports

- [SHA256SUMS](SHA256SUMS) — SHA-256 manifest for the four APKs.
- [BUILD-REPORT.txt](BUILD-REPORT.txt) — build source and target platform.
- [VALIDATION-REPORT.txt](VALIDATION-REPORT.txt) — static APK validation report.
- [OFFLINE-BUNDLE-REPORT.txt](OFFLINE-BUNDLE-REPORT.txt) — ZIP contents and validation record.

## 3. Recommended installation: transfer the ZIP to the router

1. Download [cups-hp1010-offline.zip](cups-hp1010-offline.zip) on a PC and extract it.
2. Use WinSCP, SFTP, or SCP to upload **all extracted files** to one router directory, for example `/tmp/cups-hp1010-offline/`.
3. Connect to the router over SSH and verify the APKs:

```sh
cd /tmp/cups-hp1010-offline
sha256sum -c SHA256SUMS
```

All four APKs must report `OK`. Stop and download the bundle again if any file is missing or fails verification.

4. Run the one-click installer:

```sh
sh ./install-cups.sh
```

The script checks root access, OpenWrt release, target, and architecture; verifies all four APKs; runs `apk update`; installs the local APKs and their required dependencies with `apk add`; checks the installed packages; and enables/restarts CUPS.

### Optional: create the HP1010 printer queue

After CUPS is installed, connect and power on the HP LaserJet 1010, then run:

```sh
sh ./install-hp1010.sh
```

This script only discovers the USB printer and creates its CUPS queue. It does not install the packages; CUPS commands, the HP1010 PPD, and the USB printer must already be available.

## 4. Network requirements of the offline bundle

**The ZIP contains this project's four APKs and installer scripts, but it is not a complete OpenWrt dependency closure and is not guaranteed to install with the router fully offline.**

The installer runs `apk update`; some system dependencies are supplied by the configured OpenWrt package feeds. Therefore:
- Download the project files on a PC and transfer them over the LAN if preferred.
- During installation, the router still needs access to package feeds matching its firmware.
- A fully disconnected router may fail during index updates or dependency resolution.
- Do not bypass dependency checks, remove dependencies, or install packages for another architecture.

## 5. Package overview

| Package | Version | Purpose |
|---|---:|---|
| CUPS | 2.2.12-r10 | Print scheduling, IPP service, USB backend, command-line tools, and service configuration |
| Ghostscript | 10.08.0-r1 | PDF/PostScript interpretation and rendering |
| HP1010 Driver | 1.0-r1 | HP LaserJet 1010 PPD, filters, and PCL-XL session handling |
| LuCI App | 1.0-r2 | OpenWrt graphical management page |

The HP LaserJet 1010 is a host-based printer. This driver uses Ghostscript's `pxlmono` output path and a dedicated filter for the HP1010 PCL-XL session sequence. Compatibility with HP1018, HP1020, or other models is not implied.

## 6. Post-install checks

Check the packages:

```sh
for p in cups ghostscript hp1010-driver luci-app-cups; do
    apk info -e "$p" >/dev/null 2>&1 && echo "[installed] $p" || echo "[missing] $p"
done
```

Check the service and native CUPS page:

```sh
/etc/init.d/cupsd status
wget -qO- http://127.0.0.1:631/ | head
```

From a LAN browser, open `http://ROUTER-IP:631/`. The LuCI entry is **Services → Printer Management**. The LuCI page and native CUPS TCP 631 page are separate interfaces.

Check USB discovery and queues:

```sh
lpinfo -v
lpstat -t
logread | grep -i cups
```

CI static APK validation does not replace a physical HP1010 print test and does not prove Android/Mopria discovery or printing end-to-end. Real printing must be tested with the printer attached.

## 7. Project status and maintenance

- Current archive: **v1.0.5**.
- Automatic SDK builds, automatic version increments, and automatic Release publishing are disabled.
- APKs, ZIP, scripts, checksums, and reports in the repository root are the fixed download archive.
- Any future package update requires an explicit maintainer-initiated build, validation, and archive operation. Ordinary source or documentation commits will not create a new version.

## 8. Build from source

Normal users do not need to build the packages. Developers must use the matching OpenWrt 25.12.5 MT7621 SDK, target, and architecture. Build definitions are in `package/`; the SDK workflow is `.github/workflows/sdk-bootstrap.yml`. Automatic builds are disabled; the workflow can only be started manually.

## 9. Printer driver porting

The current HP1010 driver is not a generic printer driver. Porting another model requires identifying its exact model, print language and data stream, preparing the appropriate PPD or IPP capabilities, porting filters and runtime dependencies, and testing both data output and physical printing.

See the [printer driver porting guide](docs/PRINTER_PORTING_EN.md).

## 10. Security, licenses, and issue reports

- Do not expose the CUPS TCP 631 management port to WAN/the public Internet; restrict access to trusted LAN clients.
- Enable Avahi/mDNS only when local network discovery is needed.
- CUPS, Ghostscript, and driver components retain their respective upstream licenses; consult package metadata and upstream license files.
- When filing an issue, include the router model, OpenWrt release, target/architecture, archive version, installation log, and exact printer model. Do not upload private print documents.
