#
# phyBOARD®-Nash i.MX93, ARM Cortex-A55, board configuration file for 'etinker'
#
# Copyright (C) 2020-2026, Derald D. Woods <woods.technical@gmail.com>
#
# [references]
# ------------------------------------------------------------------------------
# https://www.phytec.in/en/produkte/development-kits/phyboard-nash/
# https://www.phytec.in/en/produkte/system-on-modules/phycore-imx-91/93/
# https://www.nxp.com/products/i.MX93
# https://github.com/phytec/linux-phytec-imx/tree/v6.18.54-2.2.0-phy/arch/arm64/configs
# https://docs.u-boot-project.org/en/latest/board/phytec/imx91-93-phycore.html
# https://git.u-boot-project.org/u-boot/u-boot/-/tree/main/board/phytec/phycore_imx91_93
# https://git.u-boot-project.org/u-boot/u-boot/-/blob/main/configs/imx93-phycore_defconfig
# https://git.u-boot-project.org/u-boot/u-boot/-/blob/main/dts/upstream/src/arm64/freescale/imx93-phyboard-nash.dts
# https://github.com/torvalds/linux/blob/master/arch/arm64/configs/defconfig
# https://github.com/torvalds/linux/blob/master/arch/arm64/boot/dts/freescale/imx93-phyboard-nash.dts
# ------------------------------------------------------------------------------
#
# This file is made available under the Creative Commons CC0 1.0
# Universal Public Domain Dedication.
#
# The person who associated a work with this deed has dedicated
# the work to the public domain by waiving all of his or her rights
# to the work worldwide under copyright law, including all related
# and neighboring rights, to the extent allowed by law. You can copy,
# modify, distribute and perform the work, even for commercial purposes,
# all without asking permission.
#
# The board configs are intended to be adapted for use with your project,
# which may be proprietary.  So unlike the project itself, they are
# licensed Public Domain.
#

export ET_BOARD_TYPE := imx9

ET_BOARD_ROOTFS_TYPE ?= $(ET_BOARD_TYPE)

include $(ET_DIR)/boards/$(ET_BOARD_TYPE)/etinker.mk

ET_BOARD_TOOLCHAIN_TREE ?= crosstool-ng
ET_BOARD_KERNEL_TREE ?= linux$(ET_KERNEL_VARIANT)
ET_BOARD_BOOTLOADER_TREE ?= u-boot$(ET_BOOTLOADER_VARIANT)
ET_BOARD_ROOTFS_TREE ?= buildroot

ET_BOARD_HOSTNAME ?= $(ET_BOARD)
ET_BOARD_GETTY_PORT ?= ttyLP0

ET_BOARD_KERNEL_DT ?= imx93-phyboard-nash

ET_BOARD_BOOTLOADER_DT ?= $(ET_BOARD_DT_PREFIX)$(ET_BOARD_KERNEL_DT)
