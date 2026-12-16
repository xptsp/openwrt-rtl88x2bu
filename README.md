# OpenWrt RTL88x2BU driver package

This repository contains an OpenWrt kernel package for the out-of-tree Realtek
RTL8812BU/RTL8822BU USB Wi-Fi driver from
[morrownr/88x2bu-20210702](https://github.com/morrownr/88x2bu-20210702).

The package is intended for OpenWrt 25.12.6. It builds the driver as a kernel
module (`88x2bu.ko`) against the selected OpenWrt build's kernel and wireless
headers. The module is set to load automatically when the device is detected.

This project grew out of a move from Ubuntu to OpenWrt as the base operating
system. The adapter setup that worked in a general-purpose Ubuntu installation
needed a separate OpenWrt package, built for OpenWrt's kernel and package
system.

## Requirements

- An OpenWrt 25.12.6 build environment for the target device and architecture
- USB support enabled in the OpenWrt build configuration
- The OpenWrt kernel build tree and wireless backports headers from that same
  build
- A USB adapter based on a chipset supported by the upstream 88x2bu driver

Kernel modules must be built for the exact OpenWrt kernel build they will run
on. A module built for a different OpenWrt release, target, or kernel
configuration may fail to install or load.

## Build

Add this package to an OpenWrt build tree. For example, to place it under the
standard `package` directory:

```sh
cp -a /path/to/openwrt-rtl88x2bu \
  /path/to/openwrt/package/kernel/rtl88x2bu
```

From the OpenWrt build root, select the package and build it:

```sh
make menuconfig
```

In `menuconfig`, select **Kernel modules → Wireless Drivers → kmod-rtl88x2bu**,
save the configuration, then run:

```sh
make package/kernel/rtl88x2bu/compile V=s
```

The resulting `kmod-rtl88x2bu` package will be placed in the OpenWrt build
output directory for the target. The exact output path depends on the target
and build configuration.

## Install

Transfer the generated package to the OpenWrt device and install it with `apk`:

```sh
apk add --allow-untrusted /tmp/kmod-rtl88x2bu_*.apk
```

The package depends on USB core and cfg80211 kernel support. Those dependencies
must be present in the image or available from a matching package repository.
Use a package built for the same OpenWrt release, target, and kernel build as
the device. Reboot the device or load the module with `modprobe 88x2bu` after
installation.

## Source and compatibility patch

The package recipe pins the upstream driver source revision in `Makefile`.
`patches/001-backports-6.17-cfg80211-ops.patch` adjusts cfg80211 callback
signatures for OpenWrt builds using Linux 6.17 wireless backports. The build
also enables the corresponding backports compatibility define.

The package is configured with OpenWrt USB and cfg80211 dependencies and
builds the module with OpenWrt's kernel build flags. Adapter support still
depends on the specific USB device ID being supported by the upstream driver.

## License

The package declares GPL-2.0, following the driver source license. Refer to the
upstream repository for the driver's license and notices.
