# mipsle-cups

Standalone OpenWrt package project for the JDCloud RE-SP-01B (MediaTek MT7621), targeting OpenWrt 25.12.5 `ramips/mt7621` / `mipsel_24kc` (MIPS little-endian, musl, soft-float). This repository is independent and is not a fork of another personal OpenWrt project.

## What is in this repository

- `package/cups`: CUPS 2.2.12 server package, USB backend, IPP listener and OpenWrt procd init service.
- `package/ghostscript`: Ghostscript 10.08.0 package recipe with the `pxlmono` device needed by the HP1010 compatibility filter.
- `package/hp1010`: HP LaserJet 1010 PPD, a Ghostscript `pxlmono` filter wrapper, and a small binary filter that inserts the documented PCL-XL session bytes used by the historical `pxl1010` workaround.
- `package/hp1010/files/cups.service`: Avahi DNS-SD service record for the shared IPP queue.
- `package/hp1010/files/install-hp1010.sh`: helper to discover the USB URI and create the CUPS queue.
- `.github/workflows/sdk-bootstrap.yml`: downloads and verifies the matching official SDK, checks the MIPSLE compiler, builds both local OpenWrt packages, and uploads package artifacts.

## Build target

| Item | Value |
|---|---|
| OpenWrt | 25.12.5 |
| SDK target | `ramips/mt7621` |
| OpenWrt architecture | `mipsel_24kc` |
| ABI | MIPS little-endian, musl, soft-float |
| Device | JDCloud RE-SP-01B |
| Printer | HP LaserJet 1010 |

## Build

Open **Actions → MIPSLE SDK bootstrap** and run the workflow manually. The workflow compiles `ghostscript`, `cups` and `hp1010-driver` for the official SDK and uploads the resulting `.apk` packages (OpenWrt 25.12 uses APK packaging). Build logs are the authoritative status; an artifact is not published as a verified printer solution merely because package compilation succeeds.

## Important HP1010 driver limitation

The HP LaserJet 1010 PPD/filter path uses Ghostscript's `pxlmono` device and applies the eight-byte session sequence documented by the Foomatic `pxl1010` recipe. The filter expects `/usr/bin/gs` to exist and provide `pxlmono`. A Ghostscript 10.08.0 package recipe is now included and is built in CI; Ghostscript cross-compilation still needs CI validation because upstream documents cross-compiling as not fully supported. The actual HP 1010 printer must also be tested before claiming end-to-end compatibility.

The filter fails closed if it cannot find the expected PCL-XL header. Do not substitute an HP LaserJet 1018/1020 driver; those models use different driver paths.

## Router setup (after Ghostscript is available)

1. Install the generated CUPS and HP1010 driver packages and their runtime dependencies.
2. Install Avahi from the matching OpenWrt 25.12.5 package repository; copy `cups.service` to `/etc/avahi/services/`.
3. Connect the printer directly over USB and confirm it appears in `lpinfo -v`.
4. Run `/usr/sbin/install-hp1010.sh` as root.
5. Print a one-page PDF, then a multi-page PDF. Check that the printer does not report `Unsupported Personality: PCL`.
6. On Android, use the system print service / Mopria on the same LAN and check mDNS discovery.

## Network safety

CUPS listens on TCP 631 and the supplied configuration restricts requests to local networks (`@LOCAL`). Do not forward TCP 631 from WAN. Permit TCP 631 only from the LAN zone. Avahi/mDNS must be available on the LAN interface for discovery.

## Safety

This project builds userspace packages only. It does not build or flash router firmware, repartition eMMC, or write to MTD devices.
