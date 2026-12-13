# Porting, modifying, and building drivers for other printers

[中文版](PRINTER_PORTING.md) · [Project README](../README_EN.md)

This guide targets OpenWrt 25.12.x, CUPS, and the MT7621 MIPSLE SDK. It uses this repository's package layout as an example. **The HP1010 filter is specific to its expected data stream and must not be assumed to work with another printer.**

## 1. Identify the printer language first

Record the exact model (including suffix), USB VID/PID, supported print languages, interfaces, upstream driver and its license before writing code.

| Printer capability | Typical approach | Caution |
|---|---|---|
| IPP Everywhere / AirPrint / Mopria | Prefer driverless IPP | Verify actual supported formats such as PWG Raster or URF |
| PCL 5e / PCL 6 (PCL-XL) | Use a matching filter or generator | PCL 5e and PCL-XL are different data streams |
| PostScript | Submit PostScript or render with Ghostscript | Confirm the printer really supports PostScript |
| Vendor-private / host-based | Port the vendor filter or implement the documented stream | Similar model names do not prove compatibility; check licensing |
| Legacy proprietary USB | May require a model-specific USB filter or firmware | USB enumeration does not mean it can print |

Use the OpenPrinting database, printer manuals, vendor driver packages, and upstream projects as evidence. Do not infer support from a product listing or a similar model number.

## 2. Repository layout

```text
package/
  cups/          # CUPS service, configuration, init script
  ghostscript/   # PDF/PostScript renderer
  hp1010/        # HP1010-specific PPD and filters
```

Add a separate directory such as `package/myprinter/` for a new model. Avoid mixing unrelated printer logic into `hp1010-driver`.

A typical package contains:

- `Makefile`: version, source, license, dependencies, build and install rules.
- `files/*.ppd`: legacy CUPS PPD, if required.
- `files/filter`: conversion from CUPS input formats to the printer's native language.
- `src/`: C/C++ source that must be cross-compiled.
- `tests/`: known input/output samples, edge cases, and regression tests.

## 3. Create an OpenWrt package

The following is a structural example, not a universal drop-in driver:

```make
include $(TOPDIR)/rules.mk

PKG_NAME:=myprinter-driver
PKG_VERSION:=1.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT

include $(INCLUDE_DIR)/package.mk

define Package/myprinter-driver
  SECTION:=utils
  CATEGORY:=Utilities
  SUBMENU:=Printing
  TITLE:=My Printer CUPS driver
  DEPENDS:=+cups +my-runtime-library
endef

define Build/Compile
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \\
		-o $(PKG_BUILD_DIR)/my-filter src/my-filter.c
endef

define Package/myprinter-driver/install
	$(INSTALL_DIR) $(1)/usr/lib/cups/filter
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/my-filter $(1)/usr/lib/cups/filter/my-filter
	$(INSTALL_DIR) $(1)/usr/share/cups/model
	$(INSTALL_DATA) ./files/MyPrinter.ppd $(1)/usr/share/cups/model/MyPrinter.ppd
endef

$(eval $(call BuildPackage,myprinter-driver))
```

Important points:

- Use `$(TARGET_CC)` / `$(TARGET_CXX)` for target binaries, never the host compiler.
- Declare every runtime shared-library dependency in `DEPENDS` and verify that the target SDK provides it.
- Do not package host binaries, build paths, or temporary files.
- Confirm redistribution rights before shipping proprietary drivers.

## 4. Write or modify a PPD

A PPD describes printer capabilities, options, and the filter chain. The declared filter input/output formats must match the real program interface. Merely changing `NickName`, `ModelName`, or the product name does not port a driver.

Common declaration shapes include:

```text
*cupsFilter: "application/vnd.cups-pdf 0 my-filter"
*cupsFilter: "application/vnd.cups-postscript 0 my-filter"
```

These are format examples only. Write the actual PPD based on the input MIME type, page description language, and filter contract. A filter should follow the CUPS filter argument convention, read job data from stdin, write printer data to stdout, and send diagnostics to stderr. Never write logs to stdout; doing so corrupts the print stream.

PPD options (media, resolution, duplex, trays, color) must reflect real device capabilities. If the printer supports IPP Everywhere, consider driverless printing instead of maintaining a legacy PPD.

## 5. Filter implementation checklist

A robust filter should:

1. Validate arguments and input format.
2. Create temporary files securely and clean them up on exit.
3. Check child-process exit codes, I/O errors, and free disk space.
4. Keep diagnostic output off stdout.
5. Handle empty files, truncated streams, large jobs, and invalid headers.
6. Never silently disguise one printer language as another.
7. Fail clearly on unsupported input and write actionable diagnostics to stderr.

If using Ghostscript, run `gs -h` on the target and verify the required device exists. Render a real PDF and inspect the output stream. Available Ghostscript devices depend on build configuration; a successful package build alone does not prove a device is enabled.

## 6. Build and inspect the APK

Use the OpenWrt SDK matching the firmware exactly: release, target, subtarget, architecture, and ABI.

```sh
./scripts/feeds update -a
./scripts/feeds install -a
make defconfig
make package/myprinter-driver/compile V=s -j2
```

Then inspect the output:

```sh
find bin/packages -type f -name '*myprinter*.apk' -print
file path/to/myprinter-driver.apk
```

Also inspect APK dependencies and installed file lists. OpenWrt 25.12 uses APK packaging; IPK packages from older OpenWrt releases are not interchangeable.

## 7. CI test recommendations

Add these checks to GitHub Actions:

- Host unit tests for filter input/output, edge cases, and exit codes.
- Target architecture checks for ELF format and ABI.
- Package checks for APK presence, dependencies, PPD and filter install paths.
- Ghostscript checks on target/emulation: run `gs -h` and verify required devices.
- Data-stream tests: send a fixed PDF through the complete filter chain and inspect the output format/header.
- Hardware acceptance: USB enumeration, queue creation, single/multi-page output, and error recovery.

Host-side tests validate automatable logic only. They do not replace testing on the actual printer.

## 8. Validate on the router

After installation, inspect:

```sh
apk info -e cups
lpinfo -v
lpinfo -m
lpstat -t
logread | grep -i cups
```

Confirm the USB URI, model/PPD, and filter paths before creating a queue. Submit a test job and inspect the CUPS error log. Exact queue commands depend on the CUPS configuration and driver interface installed by the package.

For network sharing, keep TCP 631 restricted to trusted LAN clients. If using Avahi, verify the service record, mDNS interface, and that clients are on the same broadcast domain. Android/Mopria compatibility requires real client testing.

## 9. Modify this repository's HP1010 driver

The model-specific implementation is located at:

- `package/hp1010/files/HP-LaserJet_1010-PXL1010.ppd`
- `package/hp1010/files/hp1010-filter`
- `package/hp1010/src/pxl1010-inject.c`
- `package/hp1010/Makefile`

Guidelines:

- Keep the PPD limited to verified HP1010 capabilities and its actual filter chain.
- The shell filter invokes Ghostscript and connects the stages; propagate pipeline failures.
- The C injector must only process the expected PCL-XL input. Never inject bytes blindly into another printer's stream.
- Any change to the session sequence needs a documented source and an independent regression sample.
- For a new model, create its own package/PPD/filter unless identical stream compatibility has been demonstrated.

HP LaserJet 1010, 1012, 1018, and 1020 are not interchangeable. Do not reuse a driver solely because the model names look similar.

## 10. Information to include in a porting request

- Exact printer model and hardware revision;
- USB VID/PID or network interface details;
- Documented print languages/protocols;
- Known working Linux/Windows driver name and license;
- Sanitized sample stream (never include private document content);
- Target OpenWrt release and architecture;
- Build log, CUPS error log, and actual print result.

## Safety

Do not format router storage, rebuild extroot, write SPI NOR/MTD, or flash firmware for a mismatched architecture just to install a printer driver. Never expose the print service directly to the public Internet.
