#
# NXP i.MX9x (R) Processors, ARM Cortex-A55 variants, board configuration file for 'etinker'
#
# Copyright (C) 2026-2027, Derald D. Woods <woods.technical@gmail.com>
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

ifeq ($(ET_BOARD),imx9)
$(error [ 'etinker' board 'imx9' is virtual ] ***)
endif

ifndef ET_BOARD_TYPE
$(error [ ET_BOARD_TYPE is undefined ] ***)
endif

ifneq ($(ET_BOARD_TYPE),imx9)
$(error [ ET_BOARD_TYPE is NOT 'imx9' ] ***)
endif

ET_BOARD_DT_PREFIX := freescale/

ET_BOARD_KERNEL_ARCH := arm64
ET_BOARD_KERNEL_VENDOR := $(ET_BOARD_DT_PREFIX)
ET_BOARD_KERNEL_LOADADDR ?= 0x88000000

ET_BOARD_BOOTLOADER_IMAGE := flash.bin

# pull in a board toolchain
ET_BOARD_TOOLCHAIN_TYPE := aarch64-cortexa55-linux-gnu
include $(ET_DIR)/boards/$(ET_BOARD_TOOLCHAIN_TYPE)/etinker.mk

# pin the kernel tree to the PHYTEC version
ET_KERNEL_VARIANT ?= -phytec-imx

# Disable these to enable human exploration
#ifeq ($(ET_KERNEL_VARIANT),-phytec-imx)
#ET_KERNEL_DEFCONFIG_N := upstream-drivers.config
#ET_KERNEL_DEFCONFIG_Y := imx.config
#endif
