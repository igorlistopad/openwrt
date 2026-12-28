DEVICE_VARS += UBOOT

include common.mk

define Device/Default
  PROFILES := Default
  FILESYSTEMS := squashfs ext4
  KERNEL_INSTALL := 1
  KERNEL_SUFFIX := -uImage
  KERNEL_NAME := zImage
  KERNEL := kernel-bin | uImage none
ifeq ($(CONFIG_TARGET_ROOTFS_INITRAMFS_SEPARATE),y)
  KERNEL_INITRAMFS :=
endif
  KERNEL_LOADADDR := 0x80008000
  DTS_DIR := $(DTS_DIR)/nxp/imx
  IMAGES :=
endef

define Device/geniatech_gtw360
  DEVICE_VENDOR := Geniatech
  DEVICE_MODEL := GTW360
  DEVICE_DTS := imx6ull-gtw360
  IMAGES := sysupgrade.bin dtb rootfs.bin
  IMAGE/dtb := install-dtb
  IMAGE/rootfs.bin := append-rootfs
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
  KERNEL := kernel-bin | fit none $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb
  KERNEL_SUFFIX := -zImage
  DEVICE_PACKAGES := kmod-brcmfmac kmod-button-hotplug kmod-input-gpio-keys \
    kmod-leds-gpio kmod-pps-gpio kmod-fs-vfat kmod-phy-micrel \
    broadcom-43455-fmac broadcom-4345C0-hci \
    wpa-supplicant ca-certificates hostapd \
    kmod-bluetooth bluez-daemon bluez-libs bluez-utils
endef
TARGET_DEVICES += geniatech_gtw360

define Device/technexion_imx7d-pico-pi
  DEVICE_VENDOR := TechNexion
  DEVICE_MODEL := PICO-PI-IMX7D
  UBOOT := pico-pi-imx7d
  DEVICE_DTS := imx7d-pico-pi
  DEVICE_PACKAGES := kmod-sound-core kmod-sound-soc-imx kmod-sound-soc-imx-sgtl5000 \
	kmod-can kmod-can-flexcan kmod-can-raw kmod-leds-gpio \
	kmod-input-touchscreen-edt-ft5x06 kmod-usb-hid kmod-btsdio \
	kmod-brcmfmac brcmfmac-firmware-4339-sdio cypress-nvram-4339-sdio
  FILESYSTEMS := squashfs
  IMAGES := combined.bin sysupgrade.bin
  IMAGE/combined.bin := append-rootfs | pad-extra 128k | imx-sdcard-raw-uboot
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef
TARGET_DEVICES += technexion_imx7d-pico-pi

define Device/lumi_lm16-igw
  DEVICE_PACKAGES := \
	kmod-button-hotplug kmod-input-gpio-keys \
	kmod-ledtrig-activity kmod-ledtrig-oneshot \
	kmod-ledtrig-transient kmod-ledtrig-gpio \
	kmod-i2c-core kmod-iio-core kmod-iio-vf610 \
	kmod-hid kmod-sound-core kmod-sound-soc-imx \
	kmod-sound-soc-tfa9882 lumi-alsa-config \
	wpa-supplicant ca-certificates hostapd \
	nand-utils kobs-ng fitblk

  KERNEL_INSTALL :=
  KERNEL_NAME := Image
  KERNEL_SUFFIX := -kernel.bin
  KERNEL := kernel-bin | gzip
  KERNEL_INITRAMFS := kernel-bin | lzma | \
	fit lzma $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb with-initrd | pad-to 64k
  KERNEL_INITRAMFS_SUFFIX := -recovery.itb
  UBOOTENV_IN_UBI := 1
  IMAGES := sysupgrade.itb
  IMAGE_SIZE := $$(shell expr 64 + $$(CONFIG_TARGET_ROOTFS_PARTSIZE))m
  IMAGE/sysupgrade.itb := append-kernel | fit gzip $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb external-with-rootfs | pad-rootfs | append-metadata
ifeq ($(IB),)
  ARTIFACTS := factory.ubi factory-no-recovery.ubi
  ARTIFACT/factory.ubi := ubinize-image fit squashfs-sysupgrade.itb
  ARTIFACT/factory-no-recovery.ubi := ubinize-image fit squashfs-sysupgrade.itb
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  RECOVERY_SIZE_MIB := 16
  $(KDIR)/tmp/$$(DEVICE_IMG_PREFIX)-factory.ubi: override UBINIZE_PARTS := \
	recovery=:$(KDIR)/tmp/$$(KERNEL_INITRAMFS_IMAGE)=$$(RECOVERY_SIZE_MIB)
endif
endef

define Device/xiaomi_dgnwg05lm
  DEVICE_VENDOR := Xiaomi
  DEVICE_MODEL := DGNWG05LM
  DEVICE_DTS := imx6ull-xiaomi-dgnwg05lm
  $(Device/lumi_lm16-igw)
  DEVICE_PACKAGES += kmod-rtw88-8723bs rtl8723bs-bt-firmware \
	kmod-bluetooth kmod-hci-uart bluez-daemon bluez-libs bluez-utils
endef
TARGET_DEVICES += xiaomi_dgnwg05lm

define Device/aqara_zhwg11lm
  DEVICE_VENDOR := Aqara
  DEVICE_MODEL := ZHWG11LM
  DEVICE_DTS := imx6ull-aqara-zhwg11lm
  $(Device/lumi_lm16-igw)
  DEVICE_PACKAGES += kmod-rtw88-8189es
endef
TARGET_DEVICES += aqara_zhwg11lm
