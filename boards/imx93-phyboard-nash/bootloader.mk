include $(ET_DIR)/boards/$(ET_BOARD_TYPE)/bootloader.mk

export IMX9_ATF_VERSION := lf-6.18.37-2.1.0
export IMX9_ATF_BL31_BIN ?= $(IMX9_ATF_DIR)/build/imx93/release/bl31.bin

export IMX9_DDR_VERSION := 8.21
export IMX9_DDR_FIRMWARE := $(IMX9_SOFTWARE_DIR)/firmware-imx-$(IMX9_DDR_VERSION).bin
export IMX9_DDR_FIRMWARE_DIR := $(IMX9_SOFTWARE_DIR)/firmware-imx-$(IMX9_DDR_VERSION)
export IMX9_AHAB_VERSION := 1.3.0-17945fc
export IMX9_AHAB_FIRMWARE := $(IMX9_SOFTWARE_DIR)/firmware-ele-imx-$(IMX9_AHAB_VERSION).bin
export IMX9_AHAB_FIRMWARE_DIR := $(IMX9_SOFTWARE_DIR)/firmware-ele-imx-$(IMX9_AHAB_VERSION)

define bootloader-depends-$(ET_BOARD)
	$(call bootloader-depends-$(ET_BOARD_TYPE))
endef

define bootloader-prepare-$(ET_BOARD)
	$(call bootloader-prepare-$(ET_BOARD_TYPE))
	@if ! [ -f $(IMX9_ATF_BL31_BIN) ]; then \
		(unset LDFLAGS; cd $(IMX9_ATF_DIR) && echo && \
			make ARCH=aarch64 CROSS_COMPILE=$(ET_CROSS_TUPLE)- \
				PLAT=imx93 \
				bl31); \
		if ! [ -f $(IMX9_ATF_BL31_BIN) ]; then \
			printf "\n***** [$(ET_BOARD)][$(ET_BOARD_TYPE)] Building i.MX ATF $(IMX9_ATF_VERSION) FAILED! *****\n\n"; \
			exit 2; \
		fi; \
	fi
	@cp -av $(IMX9_ATF_BL31_BIN) $(ET_BOOTLOADER_BUILD_DIR)/
	@if ! [ -f $(IMX9_DDR_FIRMWARE) ] || ! [ -f $(IMX9_DDR_FIRMWARE_DIR)/firmware/ddr/synopsys/lpddr4_dmem_1d_v202201.bin ]; then \
		if ! [ -f $(IMX9_DDR_FIRMWARE) ]; then \
			wget -c -O $(IMX9_DDR_FIRMWARE) https://www.nxp.com/lgfiles/NMG/MAD/YOCTO/firmware-imx-8.21.bin; \
			if ! [ -f $(IMX9_DDR_FIRMWARE) ]; then \
				printf "\n***** [$(ET_BOARD)][$(ET_BOARD_TYPE)] Getting i.MX93 DDR firmware $(IMX9_DDR_FIRMWARE) FAILED! *****\n\n"; \
				exit 2; \
			fi; \
		fi; \
		if ! [ -f $(IMX9_DDR_FIRMWARE_DIR)/firmware/ddr/synopsys/lpddr4_dmem_1d_v202201.bin ]; then \
			chmod +x $(IMX9_DDR_FIRMWARE); \
			(cd $(IMX9_SOFTWARE_DIR) && \
				$(IMX9_DDR_FIRMWARE) --auto-accept); \
			if ! [ -f $(IMX9_DDR_FIRMWARE_DIR)/firmware/ddr/synopsys/lpddr4_dmem_1d_v202201.bin ]; then \
				printf "\n***** [$(ET_BOARD)][$(ET_BOARD_TYPE)] i.MX93 DDR firmware $(IMX9_DDR_FIRMWARE) is INVALID! *****\n\n"; \
				exit 2; \
			fi; \
		fi; \
	fi
	@echo
	@cp -av $(IMX9_DDR_FIRMWARE_DIR)/firmware/ddr/synopsys/lpddr4*.bin $(ET_BOOTLOADER_BUILD_DIR)/
	@if ! [ -f $(IMX9_AHAB_FIRMWARE) ] || ! [ -f $(IMX9_AHAB_FIRMWARE_DIR)/mx93a1-ahab-container.img ]; then \
		if ! [ -f $(IMX9_AHAB_FIRMWARE) ]; then \
			wget -c -O $(IMX9_AHAB_FIRMWARE) https://www.nxp.com/lgfiles/NMG/MAD/YOCTO/firmware-ele-imx-1.3.0-17945fc.bin; \
			if ! [ -f $(IMX9_AHAB_FIRMWARE) ]; then \
				printf "\n***** [$(ET_BOARD)][$(ET_BOARD_TYPE)] Getting i.MX93 AHAB firmware $(IMX9_AHAB_FIRMWARE) FAILED! *****\n\n"; \
				exit 2; \
			fi; \
		fi; \
		if ! [ -f $(IMX9_AHAB_FIRMWARE_DIR)/mx93a1-ahab-container.img ]; then \
			chmod +x $(IMX9_AHAB_FIRMWARE); \
			(cd $(IMX9_SOFTWARE_DIR) && \
				$(IMX9_AHAB_FIRMWARE) --auto-accept); \
			if ! [ -f $(IMX9_AHAB_FIRMWARE_DIR)/mx93a1-ahab-container.img ]; then \
				printf "\n***** [$(ET_BOARD)][$(ET_BOARD_TYPE)] i.MX93 AHAB firmware $(IMX9_AHAB_FIRMWARE) is INVALID! *****\n\n"; \
				exit 2; \
			fi; \
		fi; \
	fi
	@echo
	@cp -av $(IMX9_AHAB_FIRMWARE_DIR)/mx9{1a0,3a1}-ahab-container.img $(ET_BOOTLOADER_BUILD_DIR)/
endef

define bootloader-finalize-$(ET_BOARD)
	$(call bootloader-finalize-$(ET_BOARD_TYPE))
endef

define bootloader-info-$(ET_BOARD)
	$(call bootloader-info-$(ET_BOARD_TYPE))
	@printf "========================================================================\n"
	@printf "IMX9_ATF_VERSION: $(IMX9_ATF_VERSION)\n"
	@printf "IMX9_DDR_VERSION: $(IMX9_DDR_VERSION)\n"
	@printf "IMX9_AHAB_VERSION: $(IMX9_AHAB_VERSION)\n"
endef
