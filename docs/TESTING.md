# Bring-up and validation

## Current implementation

- CUPS 2.2.12 server package for OpenWrt.
- USB printing backend via libusb.
- HP LaserJet 1010 PPD and a Ghostscript `pxlmono` compatibility filter.
- A binary stream filter that inserts the eight-byte session sequence documented by the Foomatic `pxl1010` recipe.
- Avahi DNS-SD service advertisement for the CUPS queue.
- Native LuCI page for USB device discovery, queue management, print-job cancellation, service control, and log viewing.

## Required runtime components

The HP1010 filter calls `/usr/bin/gs`. Install a MIPSLE Ghostscript build that includes
the `pxlmono` device before creating the queue. A Ghostscript 10.08.0 package recipe is included and CI attempts to cross-compile it.
Upstream notes that Ghostscript cross-compilation is not fully supported, so the
actual SDK build result must be checked before installing the package. Do not treat a successful package build
as proof of printing compatibility.

The OpenPrinting pxl1010 recipe documents the insertion sequence
`c2 11 20 70 68 f8 91 46` after the PCL-XL BeginSession marker. The filter
fails closed if the expected header is not found; it does not silently send an
unpatched stream.

## Router setup

1. Install the generated CUPS, `hp1010-driver`, and `luci-app-cups` packages and their dependencies.
2. Open LuCI → Services → Printer Management. Confirm service status and USB printer discovery; create a queue using the correct driver.
3. Install/enable Avahi (`avahi-daemon`) from the matching OpenWrt 25.12.5 package feed.
4. Connect the printer directly to the router USB port and verify `dmesg` and `lpinfo -v`.
5. Run `/root/install-hp1010.sh` as root if using the command-line setup path; otherwise create the queue in LuCI.
6. Confirm the queue with `lpstat -t` and print a one-page PDF test file.
7. Confirm the service is visible from Android on the same LAN. Try the Android system print service / Mopria service and select the shared queue.

## Network and security

CUPS listens on TCP 631 and the supplied configuration limits requests to local
networks (`@LOCAL`). Do not forward TCP 631 from the WAN. Use the OpenWrt
firewall to allow TCP 631 only from the LAN zone. Avahi must be enabled on the
LAN interface for mDNS discovery.

## Hardware acceptance checklist

- [ ] USB device enumerates reliably after router reboot.
- [ ] `lpinfo -v` shows the printer URI.
- [ ] CUPS queue stays enabled after reboot.
- [ ] A one-page PDF prints without `Unsupported Personality: PCL`.
- [ ] Multiple-page PDF prints fully.
- [ ] Android discovers the queue through mDNS and prints a PDF.
- [ ] Router memory use and spool cleanup are acceptable.
