# MIPSLE CUPS: Network Printing on OpenWrt Routers

[简体中文](README.md) · [Source packages](package/) · [Printer porting guide](docs/PRINTER_PORTING_EN.md)

This project packages CUPS, Ghostscript, an HP LaserJet 1010-specific driver, and a LuCI management page for a specific OpenWrt target.

> **Fixed archive: v1.0.5.** Automatic SDK builds and automatic Release publishing are disabled. Download the fixed files directly from this repository root. GitHub Release v1.0.5 is retained as the build source and validation record.

## 1. Supported platform

| Item | Target |
|---|---|
| Router | JDCloud RE-SP-01B |
| SoC | MediaTek MT7621 |
| OpenWrt | 25.12.5 |
| Target | `ramips/mt7621` |
| Architecture | `mipsel_24kc` |
| ABI | MIPS little-endian / musl / soft-float |
| Package manager | OpenWrt 25.12 `apk` |

Check the router:

```sh
grep -E '^(DISTRIB_RELEASE|DISTRIB_TARGET|DISTRIB_ARCH)=' /etc/openwrt_release
apk --print-arch
```

The release, target, and architecture must match. Do not force-install packages on another firmware or architecture.

## 2. Downloads from the repository root

All files are stored directly in the repository root. The complete ZIP is recommended.

**Complete bundle**
- [cups-hp1010-offline.zip](cups-hp1010-offline.zip) — four APKs, both shell scripts, checksums, and reports.
- [cups-hp1010-offline.zip.sha256](cups-hp1010-offline.zip.sha256) — SHA-256 of the ZIP.

**Four APKs**
| File | Purpose |
|---|---|
| [cups-2.2.12-r10.apk](cups-2.2.12-r10.apk) | CUPS print service |
| [ghostscript-10.08.0-r1.apk](ghostscript-10.08.0-r1.apk) | PDF/PostScript rendering |
| [hp1010-driver-1.0-r1.apk](hp1010-driver-1.0-r1.apk) | HP LaserJet 1010 driver |
| [luci-app-cups-1.0-r2.apk](luci-app-cups-1.0-r2.apk) | LuCI management page |

**Installer scripts**
| File | Purpose |
|---|---|
| [install-cups.sh](install-cups.sh) | **One-click installer**: checks the platform, verifies APKs, and installs all components |
| [install-hp1010.sh](install-hp1010.sh) | Local printer setup: creates the HP1010 queue after CUPS is installed |

**Checksums and reports**
- [SHA256SUMS](SHA256SUMS): SHA-256 manifest for the four APKs.
- [BUILD-REPORT.txt](BUILD-REPORT.txt): build source and target.
- [VALIDATION-REPORT.txt](VALIDATION-REPORT.txt): static APK validation.
- [OFFLINE-BUNDLE-REPORT.txt](OFFLINE-BUNDLE-REPORT.txt): ZIP contents and validation.

## 3. Recommended installation

1. Download [cups-hp1010-offline.zip](cups-hp1010-offline.zip) on a PC and extract it.
2. Transfer all extracted files to one router directory, e.g. `/tmp/cups-hp1010-offline/`, using WinSCP, SFTP, or SCP.
3. Verify the APKs over SSH:

```sh
cd /tmp/cups-hp1010-offline
sha256sum -c SHA256SUMS
```

All four APKs must report `OK`. Stop if any file is missing or fails verification.

4. Run the one-click installer:

```sh
sh ./install-cups.sh
```

The script checks root access, OpenWrt release, target, architecture, and APK checksums; runs `apk update`; installs the local APKs and dependencies; and checks the installed packages and CUPS service.

### Optional: create the HP1010 queue

After CUPS is installed and the HP LaserJet 1010 is connected and powered on:

```sh
sh ./install-hp1010.sh
```

This script only discovers the USB printer and creates the CUPS queue. It does not install the packages.

## 4. Network requirements

**The ZIP contains this project's four APKs and scripts, but it is not a complete OpenWrt dependency closure and is not guaranteed to install fully offline.** The installer runs `apk update`; some system dependencies still come from package feeds matching the installed firmware. The router therefore needs access to those feeds during installation. Do not bypass dependency checks or install packages for another architecture.

## 5. Packages and support boundaries

| Package | Version | Purpose |
|---|---:|---|
| CUPS | 2.2.12-r10 | Print scheduling, IPP, USB backend, and service |
| Ghostscript | 10.08.0-r1 | PDF/PostScript interpretation and rendering |
| HP1010 Driver | 1.0-r1 | HP1010 PPD, filters, and PCL-XL session handling |
| LuCI App | 1.0-r2 | OpenWrt graphical management page |

The HP LaserJet 1010 is a host-based printer. This driver uses Ghostscript's `pxlmono` output path and a dedicated filter. Compatibility with HP1018, HP1020, or other models is not implied.

## 6. Post-install checks

```sh
for p in cups ghostscript hp1010-driver luci-app-cups; do
    apk info -e "$p" >/dev/null 2>&1 && echo "[installed] $p" || echo "[missing] $p"
done
/etc/init.d/cupsd status
wget -qO- http://127.0.0.1:631/ | head
lpinfo -v
lpstat -t
```

Native CUPS page: `http://ROUTER-IP:631/`. LuCI entry: **Services → Printer Management**. These are separate interfaces.

CI static validation does not replace a physical HP1010 print test and does not prove Android/Mopria discovery or printing end-to-end. Test with the actual printer.

## 7. Project maintenance

- Fixed archive: **v1.0.5**.
- Automatic SDK builds, automatic version increments, and automatic Release publishing are disabled.
- Root-level APKs, ZIP, scripts, checksums, and reports are the fixed download archive.
- Future package updates require an explicit manual build, validation, and archive operation. Ordinary source or documentation commits will not create a new version.

## 8. Source and printer porting

Sources and package definitions are in [package/](package/). The SDK workflow is manual-only. Porting another printer requires identifying its exact model, print language, data stream, PPD/IPP capabilities, and runtime dependencies, followed by real print testing. See the [printer porting guide](docs/PRINTER_PORTING_EN.md).

## 9. Security, licenses, and issue reports

- Do not expose TCP 631 to the public Internet; restrict it to trusted LAN clients.
- Enable Avahi/mDNS only when local discovery is needed.
- Components retain their respective upstream licenses; consult package metadata and source license files.
- Include router model, firmware release, architecture, archive version, installation log, and exact printer model in issue reports. Do not upload private print documents.
