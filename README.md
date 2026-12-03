# mipsle-cups

A standalone build project for a CUPS printing service targeting OpenWrt
`ramips/mt7621` / `mipsel_24kc` (MIPS little-endian, musl).

The initial target device is the JDCloud RE-SP-01B running OpenWrt 25.12.5.
This repository is independent: it is not based on, forked from, or installed
inside another personal OpenWrt repository.

## Build plan

1. Use the matching official OpenWrt 25.12.5 MT7621 SDK and toolchain.
2. Build CUPS and its required runtime libraries as OpenWrt packages.
3. Add print filters and service discovery only after their MIPSLE
   dependencies are verified.
4. Publish versioned package artifacts and, if practical, a MIPSLE OCI image.

The first CI run validates that the official SDK can be downloaded, verified,
and exposes the expected MIPSLE compiler. It is a toolchain bootstrap check,
not yet a completed CUPS build.

## Important hardware / driver note

The intended printer is an **HP LaserJet 1010**. It is a host-based printer;
having CUPS itself running does not prove that the required rendering/filter
driver works. HP LaserJet 1010 support must be tested separately on the actual
printer. Support for nearby models such as the 1018 or 1020 must not be assumed
to imply 1010 support.

## Target

| Item | Value |
|---|---|
| OpenWrt | 25.12.5 |
| SDK target | `ramips/mt7621` |
| OpenWrt architecture | `mipsel_24kc` |
| ABI | MIPS little-endian, musl, soft-float |
| Device | JDCloud RE-SP-01B |

## CI

Open **Actions → MIPSLE SDK bootstrap** and run the workflow manually, or push
a change to the repository. The job verifies the official SDK checksum and
checks the compiler target before later package-build stages are added.

## Safety

This project builds packages and userspace artifacts only. It does not build
or flash router firmware, modify partitions, or write to MTD devices.
