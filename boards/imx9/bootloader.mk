export ET_BOOTLOADER_ARCH := arm

export IMX9_SOFTWARE_DIR := $(ET_SOFTWARE_DIR)/imx9
export IMX9_ATF_DIR := $(IMX9_SOFTWARE_DIR)/atf

define bootloader-depends-$(ET_BOARD_TYPE)
endef

define bootloader-prepare-$(ET_BOARD_TYPE)
	@mkdir -p $(IMX9_SOFTWARE_DIR)
	@if ! [ -d $(IMX9_ATF_DIR) ]; then \
		(cd $(IMX9_SOFTWARE_DIR) && \
			git clone https://github.com/nxp-imx/imx-atf.git $(IMX9_ATF_DIR)); \
		if ! [ -d $(IMX9_ATF_DIR) ]; then \
			printf "\n***** [$(ET_BOARD)][$(ET_BOARD_TYPE)] Cloning i.MX 'atf' repository FAILED! *****\n\n"; \
			exit 2; \
		fi; \
	fi
endef

define bootloader-finalize-$(ET_BOARD_TYPE)
endef

define bootloader-info-$(ET_BOARD_TYPE)
endef
