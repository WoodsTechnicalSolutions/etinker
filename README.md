# etinker

Embedded Tinkerer Sandbox

This is a basic embedded software sandbox that can be used to experiment
with some of the essential open source components used in low-level
development. Generating production quality software BSP images is
**NOT** a goal here. Gaining some understanding of how things are really
built, or can be built, is the purpose behind the work. It is used to
evaluate upstream changes to toolchain components, Linux, U-Boot, and
Buildroot. Being close to upstream development helps with the task of
contributing back to those projects. As the name suggests, this is
about tinkering.

## Development Boards

- am335x-pocketbeagle [Octavo/TI Arm Cortex-A8]
- aml-s905x-cc [Amlogic Arm Cortex-A53]
- ek-tm4c123gxl [TI TivaC Arm Cortex-M4]
- ek-tm4c1294xl [TI TivaC Arm Cortex-M4]
- imx93-phyboard-nash [PHYTEC phyBOARD-Nash Cortex-A55] (pinned to `linux-phytec-imx` tree)
- k3-am62x-sk [TI SK-AM62B-P1 Arm Cortex-R5 / Cortex-A53]
- k3-j721e-sk [TI TDA4VM Arm Cortex-R5 / Cortex-A72]
- ls1043ardb [NXP Layerscape Arm Cortex-A53]
- nrf52840-dongle [Nordic Arm Cortex-M4] - (nrfx only)
- pynq-z2 [Xilinx Zynq-7020 Arm Cortex-A9]
- sama5d3-xpld [Arm Cortex-A5]arm-cortex
- visionfive2 [StarFive VisionFive 2 RISC-V 64-bit]

### Special Boards

#### Virtual Boards

These boards are not directly built, but rather provide common SOC
definitions used by higher level real boards. This tracks the Linux
kernel view of what is common to a given platform. Configuration
files for Linux, U-Boot, and Buildroot reside in the virtual boards.

- imx9 [imx93-phyboard-nash]
- k3 [k3-j721e-sk, k3-am62x-sk]
- layerscape [ls1043ardb]
- meson [aml-s905x-cc]
- omap2plus [am335x-pocketbeagle]
- sama5 [sama5d3-xpld]
- starfive [visionfive2]
- zynq [pynq-z2]

#### Toolchain Boards

These boards allow building toolchains in the same manner as a
higher level board. The configuration files for crosstool-ng reside
with the toolchain boards. This concept is useful for testing new
and/or variant toolchains.

- aarch64-cortexa53-linux-gnu [k3, layerscape, meson]
- aarch64-cortexa55-linux-gnu [imx9]
- aarch64-cortexa72-linux-gnu [k3]
- arm-cortexa5-linux-gnueabihf [sama5]
- arm-cortexa8-linux-gnueabihf [omap2plus]
- arm-cortexa9-linux-gnueabihf [zynq]
- arm-cortexr5-eabihf [k3]
- arm-none-eabihf [ek-tm4c123gxl, ek-tm4c1294xl, nrf52840-dongle, k3]
- arm-none-eabi
- riscv64-unknown-linux-gnu [starfive]

## Quick Start Guide

1. Clone etinker

```
$ git clone https://github.com/WoodsTechnicalSolutions/etinker
```

2. Install build dependencies (Assumes Ubuntu 22.04+ LTS or Arch Linux)

```
$ cd etinker
$ ./scripts/host/setup
```

3. Build your first board

```
$ ET_BOARD=am335x-pocketbeagle make sandbox
```

Depending on your workstation hardware, the build time could be 1.5
hours or greater. The GNU toolchain (C/C++ compiler, C library, and
debugger) is built, from source, by **crosstool-ng**. This will
account for at least half the build time typically. The build tools
need access to a network with a route to the Internet. All of the
source code will be pulled from online locations. Slow network
connections will also impact build time significantly, for the first
build. Repositories and tarballs are cached locally. The download
time penalty is paid only at the time of initial builds and upgrades.

4. Verify build artifacts

```
$ tree -L 2 toolchain bootloader kernel rootfs
toolchain
├── arm-cortexa8-linux-gnueabihf
│   ├── arm-cortexa8-linux-gnueabihf
│   ├── bin
│   ├── build.log.bz2
│   ├── include
│   ├── lib
│   ├── libexec
│   └── share
├── build
│   └── arm-cortexa8-linux-gnueabihf
└── generator

bootloader
├── am335x-pocketbeagle
│   └── arm-cortexa8-linux-gnueabihf
└── build
    └── am335x-pocketbeagle

kernel
├── am335x-pocketbeagle
│   └── arm-cortexa8-linux-gnueabihf
└── build
    └── omap2plus

rootfs
├── am335x-pocketbeagle
│   └── arm-cortexa8-linux-gnueabihf
└── build
    └── omap2plus

$ tree -L 3 rootfs/am335x-pocketbeagle/
rootfs/am335x-pocketbeagle/
└── arm-cortexa8-linux-gnueabihf
    └── images
        └── rootfs.tar

$ du -chs etinker
84G     etinker
84G     total
```

5. Format SD/MMC card

The provided **mksdcard** script is used to setup the 'etinker'
preferred disk layout:

Partition | Type  | Size (MiB) | Label  | Mount Point
----------|-------|------------|--------|------------
RAW       |       | 68         |        |
1         | fat32 | 550        | BOOT   | /media/BOOT
2         | ext4  | 4000       | rootfs | /media/rootfs
3         | ext4  | remaining  | data   | /media/data

Makefile tooling and scripts expect this arrangement.

```
$ sudo ./scripts/mksdcard am335x-pocketbeagle /dev/sdX
```

The **/dev/sdX** depends on the media that you have chosen. It can
be an MMC block device also. ( i.e. **/dev/mmcblkXpY**) The resultant
SD/MMC will have four partitions. [16 GiB SD/MMC used as example]
**NOTE:** Use higher quality SD/MMC cards (Class 10, UHS-1 or better)

```
$ sudo parted --list
[...]
Model: Generic MassStorageClass (scsi)
Disk /dev/sdX: 16.0GB
Sector size (logical/physical): 512B/512B
Partition Table: msdos
Disk Flags:

Number  Start   End     Size    File system  Name     Flags
 1      71.3MB  648MB   577MB   fat32        primary  boot, lba
 2      648MB   4842MB  4194MB  ext4         primary
 3      4842MB  16.0GB  11.1GB  ext4         primary
[...]
```

You should properly unmount and eject the SD/MMC card and re-insert to
verify partitions were created correctly. You will need to mount each
partition in the '/media' directory. The disk partitions can be found
using the 'ls -l /dev/disk/by-label' command.

```
$ df
Filesystem  1K-blocks  Used Available Use% Mounted on
[...]
/dev/sdX1      562080     4    562076   1% /media/BOOT
/dev/sdX2     3950176    24   3892808   1% /media/rootfs
/dev/sdX3    10596592    24  10471448   1% /media/data
[...]
```

6. Setup SD/MMC card for booting

The media is expected to be partitioned, formatted, and have
'/media/BOOT', '/media/rootfs', and '/media/data' as the mount points.
The following make commands will populate the media:

```
$ ET_BOARD=am335x-pocketbeagle make rootfs-sync-mmc
$ ET_BOARD=am335x-pocketbeagle make bootloader-sync-mmc
$ ET_BOARD=am335x-pocketbeagle make kernel-sync-mmc
$ ET_BOARD=am335x-pocketbeagle make overlay-sync-mmc

OR simply

$ ET_BOARD=am335x-pocketbeagle make sync
```

Each make command, shown above, results in a 'sync' of the fileystem.
So it may take a minute or two to complete, depending on file sizes.

Your SD/MMC card is now ready to boot your board. Enjoy.

### Board-Specific Customizations

A directory can be populated with additional files for the generated
rootfs. The Buidroot infrastructure will overlay the `custom/<boardname>`
directory into the target rootfs. This directory is ignored by Git.

#### Example am335x-pocketbeagle Overlay

These additional configurations, and scripts, provide a more complete
environment for the target device. For the case of the am335x-pocketbeagle,
this means proper setup of USB Gadget networking.

1. etinker Configuration (etinker.conf)
2. DHCP Server (dnsmasq.conf)
3. NFS Server (exports)
4. USB Gadget Firewall/IP Routing (S90gadget-firewall)
5. Network Configuration (interfaces)

The etinker concept does not use the traditional model of having the
target device connect to an NFS server on the development host. Instead,
etinker devices use NFS to serve their rootfs to the development host.
This simplied development workflows for U-Boot, Linux kernel, and BIOS.
It also means that etinker is not compatible with many BSP frameworks.
This is by design. (section 1 of this readme) We are tinkering!

**NOTE 1:**
After populating the custom overlay, you will need to update your rootfs
build.
```
$ ET_BOARD=am335x-pocketbeagle make update
```
or
```
$ ET_BOARD=am335x-pocketbeagle make sandbox
```

**NOTE 2:**
If you need multiples, of the same device, connected to a single PC,
one could simply increment the IPv4 subnet. A template based script
could accomplish this task.

**Directory Tree**
```
custom/am335x-pocketbeagle/
└── etc
    ├── dnsmasq.conf
    ├── etinker.conf
    ├── exports
    ├── init.d
    │   └── S90gadget-firewall
    └── network
        └── interfaces
```

**/etc/etinker.conf**
```
{
	"usbcdc": {
		"serialnumber": "27d00ad30461",
		"manufacturer": "Human Centered Organization",
		"product": "CDC ACM and NCM",
		"acm": "0 1",
		"ncm": [
			{
				"host_addr": "27:d0:0a:d3:04:61",
				"dev_addr": "f9:d5:15:4f:72:61"
			}
		]
	}
}
```

**/etc/dnsmaq.conf**
```
# https://www.linux.com/topic/networking/advanced-dnsmasq-tips-and-tricks/
# https://www.linux.com/training-tutorials/dnsmasq-easy-lan-name-services/
#
## Gadget USB CDC-NCM IPv4
listen-address=192.168.0.1
bind-interfaces
## DHCP
dhcp-authoritative
dhcp-range=192.168.0.2,192.168.0.2,2m
## DHCP default gateway
dhcp-option=3,192.168.0.1
## DHCP DNS server
dhcp-option=6,192.168.0.1
## DNS
port=0
server=<ipv4-of-your-router>
server=/opendns.com/208.67.222.222
server=/google.com/8.8.8.8
server=/google.com/8.8.4.4
expand-hosts
domain=hco.ncm
local=/hco.ncm/
domain-needed
bogus-priv
no-resolv
```

**/etc/exports**
```
/ 192.168.0.0/24(rw,async,no_root_squash,no_subtree_check,insecure)
/media/BOOT 192.168.0.0/24(rw,async,no_root_squash,no_subtree_check,insecure)
/media/rootfs 192.168.0.0/24(rw,async,no_root_squash,no_subtree_check,insecure)
/media/data 192.168.0.0/24(rw,async,no_root_squash,no_subtree_check,insecure)
```

**/etc/network/interfaces**
```
auto lo
iface lo inet loopback

auto usb0
iface usb0 inet static
        wait delay 5
        address 192.168.0.1
        gateway 192.168.0.2
        broadcast 192.168.0.255
        netmask 255.255.255.0
```

**/etc/init.d/S90gadget-firewall**
```
#!/bin/sh

if ! [ -L "/sys/class/net/usb0" ]; then
	exit 0
fi

if ! [ -f "/usr/sbin/ip-route-device.sh" ]; then
	exit 0
fi

subnet="$(ip a s usb0|grep -e "inet\ "|cut -d ' ' -f 6|cut -d '/' -f 1|cut -d '.' -f 1-3)"

start () {
	echo "=================================================="
	/usr/sbin/ip-route-device.sh $subnet
	/etc/init.d/S48sntp restart
	echo "=================================================="
}

stop () {
	echo -n
}

case "$1" in
start)
	echo "Starting usb0 firewall"
	start
	;;
stop)
	echo "Stoping usb0 firewall"
	stop
	;;
restart)
	echo "Restarting usb0 firewall"
	stop
	start
	;;
*)
	exit 1
	;;
esac

exit 0
```

To enable the target device to reach the Internet, you must run the
`ip-route-host.sh` script on the development host.
(assuming native Linux PC)

**Host:**
```
$ sudo scripts/host/ip-route-host.sh 192.168.0
```
