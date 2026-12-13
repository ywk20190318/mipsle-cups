# MIPSLE CUPS: Network Printing on OpenWrt Routers

[简体中文](README.md) · [Latest stable release](https://github.com/ywk20190318/mipsle-cups/releases/latest) · [All releases](https://github.com/ywk20190318/mipsle-cups/releases) · [Printer porting guide](docs/PRINTER_PORTING_EN.md)

This project packages CUPS, Ghostscript, an HP LaserJet 1010-specific driver, and a LuCI management page for a specific OpenWrt target.

> **Recommended for normal users: download the complete \`cups-hp1010-offline.zip\` bundle.** Do not mix APKs, checksums, or installer scripts from different releases. The links below use GitHub's \`latest\` release paths so they follow the current stable release.

## 1. Supported platform

| Item | Target |
|---|---|
| Router | JDCloud RE-SP-01B |
| SoC | MediaTek MT7621 |
| OpenWrt | 25.12.5 |
| Target | \`ramips/mt7621\` |
| Package architecture | \`mipsel_24kc\` |
| ABI | MIPS little-endian / musl / soft-float |
| Package manager | OpenWrt 25.12 \`apk\` |
| Required privilege | root |

Check the router before installing:

\`\`\`sh
grep -E '^(DISTRIB_RELEASE|DISTRIB_TARGET|DISTRIB_ARCH)=' /etc/openwrt_release
\`\`\`

These packages are built for the exact platform above. A device having a MIPS CPU is not sufficient: the OpenWrt release, target, architecture, and ABI must match. Stop if they do not match.

## 2. Downloads

**Recommended: complete offline bundle**

[Download cups-hp1010-offline.zip from the latest stable release](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/cups-hp1010-offline.zip)

[Open the latest stable release and its assets](https://github.com/ywk20190318/mipsle-cups/releases/latest)

The release contains these individual assets:

| File | Purpose |
|---|---|
| \`cups-hp1010-offline.zip\` | Recommended bundle: installer, four APKs, checksums, and reports |
| \`cups-2.2.12-r10.apk\` | CUPS print service |
| \`ghostscript-10.08.0-r1.apk\` | Ghostscript PDF/PostScript renderer |
| \`hp1010-driver-1.0-r1.apk\` | HP LaserJet 1010-specific driver |
| \`luci-app-cups-1.0-r2.apk\` | LuCI management page |
| \`SHA256SUMS\` | SHA-256 checksums for the four APKs |
| \`cups-hp1010-offline.zip.sha256\` | Checksum of the ZIP itself, when present in the release |
| \`BUILD-REPORT.txt\` | Build report |
| \`VALIDATION-REPORT.txt\` | Package validation report |

Individual latest-release links:

- [CUPS APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/cups-2.2.12-r10.apk)
- [Ghostscript APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/ghostscript-10.08.0-r1.apk)
- [HP1010 driver APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/hp1010-driver-1.0-r1.apk)
- [LuCI APK](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/luci-app-cups-1.0-r2.apk)
- [SHA256SUMS](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/SHA256SUMS)

Use the ZIP whenever possible. It contains the installer script built alongside the APK set; the script is not a separately versioned release asset.

## 3. Offline bundle contents and validation

The ZIP uses a flat layout: all files are at the archive root. The bundle workflow assembles:

1. \`install-cups.sh\`
2. \`cups-2.2.12-r10.apk\`
3. \`ghostscript-10.08.0-r1.apk\`
4. \`hp1010-driver-1.0-r1.apk\`
5. \`luci-app-cups-1.0-r2.apk\`
6. \`SHA256SUMS\`
7. \`BUILD-REPORT.txt\`
8. \`VALIDATION-REPORT.txt\`
9. \`OFFLINE-BUNDLE-REPORT.txt\`

Before creating the archive, GitHub Actions downloads the four APKs and reports from the same latest release, checks the APK count, checks that required reports exist, requires PASS in the validation report, verifies all four APK checksums, copies the installer, and runs \`sh -n\` on it. The archive validation step checks ZIP CRC, the exact expected file list, and the SHA-256 values of the APKs inside the ZIP. The ZIP is uploaded to that same release.

## 4. Recommended installation: download on a PC, then transfer to the router

### Step 1: Download and extract

Download [the latest offline ZIP](https://github.com/ywk20190318/mipsle-cups/releases/latest/download/cups-hp1010-offline.zip) on your PC and extract it with Windows Explorer or another ZIP utility.

Make sure the extracted directory contains \`install-cups.sh\`, all four APKs, and \`SHA256SUMS\`.

### Step 2: Transfer the extracted files

Use WinSCP, SFTP, or SCP to upload **all extracted files** to one directory on the router, for example:

\`/tmp/cups-hp1010-offline/\`

Upload the files, not just the ZIP. Do not add another nested directory level.

### Step 3: Verify the APK checksums

Log in to the router over SSH as root:

\`\`\`sh
cd /tmp/cups-hp1010-offline
ls -lh
sha256sum -c SHA256SUMS
\`\`\`

All four APK entries must report \`OK\`. If any file is missing or reports \`FAILED\`, stop and re-download/re-transfer the complete ZIP.

If the release provides \`cups-hp1010-offline.zip.sha256\`, verify the ZIP on the PC as well:

\`\`\`sh
sha256sum -c cups-hp1010-offline.zip.sha256
\`\`\`

On Windows PowerShell, run \`Get-FileHash .\\cups-hp1010-offline.zip -Algorithm SHA256\` and compare the result with the release sidecar file.

### Step 4: Run the installer

\`\`\`sh
cd /tmp/cups-hp1010-offline
sh ./install-cups.sh
\`\`\`

Run the script as a separate process using \`sh\`; do not paste its body directly into the interactive SSH shell.

The script checks root access and the exact OpenWrt release/target/architecture, checks the four APKs and checksum file, verifies APK SHA-256 values, runs \`apk update\`, installs the four local APKs with \`apk add\`, verifies package installation, then enables and restarts \`cupsd\`.

The script uses \`set -eu\`: a failed system check, checksum, feed update, or installation stops the script. Review the complete terminal output.

## 5. What “offline installer” means

**The ZIP is an offline bundle of this project's four APKs and installer; it is not a complete offline copy of every OpenWrt dependency.**

The router does not need to fetch the four project APKs from GitHub when you transfer the extracted bundle from a PC. However, the installer runs \`apk update\`, and some runtime dependencies are provided by the configured OpenWrt package feeds. The package manager may still need network access to retrieve dependencies that are not included in the four project APKs.

- Download the ZIP on a PC and transfer it over the LAN if the router cannot reach GitHub.
- The router still needs access to compatible OpenWrt feeds during installation.
- A completely disconnected router may fail at \`apk update\` or dependency resolution. This bundle must not be described as a fully self-contained, no-network dependency image.
- Do not bypass dependency checks or install packages built for another architecture.

## 6. Package components

| Package | Version | Purpose |
|---|---:|---|
| CUPS | 2.2.12-r10 | Print scheduler, IPP service, USB backend, command-line tools, and service configuration |
| Ghostscript | 10.08.0-r1 | PDF/PostScript interpreter and renderer; the HP1010 path uses \`pxlmono\` |
| HP1010 Driver | 1.0-r1 | HP LaserJet 1010-specific PPD, filter, and PCL-XL session-sequence handling |
| LuCI App | 1.0-r2 | OpenWrt graphical management page |

Package dependencies are declared in APK metadata and resolved by \`apk\`. The HP1010 driver depends on CUPS, Ghostscript, and Avahi; the LuCI app depends on the LuCI runtime and printing components.

The HP LaserJet 1010 is a host-based printer. This project uses Ghostscript's \`pxlmono\` path and an HP1010-specific filter for its PCL-XL session sequence. This is not a generic PCL5e driver and does not imply compatibility with the HP1018, HP1020, or other models.

## 7. Post-install checks

Check the four packages:

\`\`\`sh
for p in cups ghostscript hp1010-driver luci-app-cups; do
    if apk info -e "$p" >/dev/null 2>&1; then
        echo "[installed] $p"
    else
        echo "[missing] $p"
    fi
done
\`\`\`

Check CUPS and its local web page:

\`\`\`sh
/etc/init.d/cupsd status
wget -qO- http://127.0.0.1:631/ | head
\`\`\`

Then open \`http://ROUTER-IP:631/\` from a trusted LAN client. This is the native CUPS web interface.

In LuCI, open **Services → Printer Management**. The page provides CUPS service controls, USB printer discovery, queue creation/management, unfinished-job listing/cancellation, and error-log viewing.

LuCI and the native CUPS TCP 631 interface are separate entry points. Opening one does not prove the other or the complete print path works.

Check USB discovery and queues:

\`\`\`sh
lpinfo -v
lpstat -t
logread | grep -i cups
\`\`\`

USB detection, a working web page, and successful queue creation do not prove that a physical printer has printed successfully. Connect the exact printer model and run a real test job.

## 8. Troubleshooting

### System or architecture mismatch

Run \`cat /etc/openwrt_release\` and verify OpenWrt 25.12.5, \`ramips/mt7621\`, and \`mipsel_24kc\`. Stop if any value differs.

### Missing files or checksum failures

Ensure all files came from one latest release and that the ZIP was fully extracted. Do not mix APKs, checksum files, or installer scripts from different releases.

### \`apk update\` or dependency download fails

Check DNS, network connectivity, and \`/etc/apk/repositories\`. Feeds must match the installed OpenWrt release and architecture. Fix feed connectivity before retrying.

### CUPS web page does not open

\`\`\`sh
/etc/init.d/cupsd status
logread | grep -i cups
wget -qO- http://127.0.0.1:631/ | head
\`\`\`

If localhost works but LAN clients cannot connect, inspect LAN routing and firewall rules. Never expose TCP 631 directly to the public Internet.

### No USB printer is found

Check printer power, cable, USB port, and kernel-level device detection. An Avahi service file does not prove a physical USB printer is connected or that mDNS/Android/Mopria discovery works end to end.

### Queue exists but nothing prints

Make sure the queue uses the HP LaserJet 1010 driver rather than a Raw queue. Check CUPS logs, job status, and printer status. Package installation or queue creation alone is not physical print validation.

## 9. Validation and support scope

Use \`BUILD-REPORT.txt\` and \`VALIDATION-REPORT.txt\` attached to the corresponding release for build and package-check results. Static CI checks are not a substitute for hardware printing.

| Item | Status |
|---|---|
| Four APK build and package checks | See the matching release validation report |
| APK SHA-256 | Provided by that release's \`SHA256SUMS\` |
| Offline ZIP contents and checks | See the matching bundle workflow run and release assets |
| CUPS service and web page | Basic checks have been performed on the target router |
| Physical HP LaserJet 1010 printing | Requires real hardware testing; not established by CI alone |
| Android/Mopria discovery and printing | End-to-end testing remains necessary |
| Other printer models | Not included in the default support claim |

## 10. Build from source

This section is for developers; normal users do not need to compile the packages. Use the matching OpenWrt 25.12.5 MT7621 SDK:

\`\`\`sh
./scripts/feeds update -a
./scripts/feeds install -a
make defconfig
make package/ghostscript/compile V=s -j2
make package/cups/compile V=s -j2
make package/hp1010/compile V=s -j2
make package/luci-app-cups/compile V=s -j2
\`\`\`

GitHub Actions performs the SDK build, package validation, release publication, and offline-bundle assembly. Do not mix SDK outputs from other OpenWrt releases or architectures.

## 11. Porting another printer

The HP1010 driver is not a universal printer driver. A new model requires exact model identification, print-language/data-stream research, an appropriate PPD or verified driverless IPP support, filters and runtime dependencies, data-stream tests, and physical print validation.

See the [printer driver porting and build guide](docs/PRINTER_PORTING_EN.md).

## 12. Security, licenses, and issue reports

- Keep CUPS TCP 631 restricted to trusted LAN clients; do not expose it to WAN/public networks.
- Enable Avahi/mDNS only when LAN discovery is required.
- CUPS, Ghostscript, and driver components retain their respective upstream licenses. The Ghostscript package uses AGPL-3.0-only; check each package's metadata and upstream license for the other components.
- When filing an issue, include router model, OpenWrt release, target/architecture, release tag, installation logs, exact printer model, connection method, and actual test results. Do not upload print streams containing private document content.
