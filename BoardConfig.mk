#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/meizu/m2391

include build/make/target/board/BoardConfigMainlineCommon.mk

TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_BOARD_PLATFORM := kalama
TARGET_BOOTLOADER_BOARD_NAME := kalama
TARGET_NO_BOOTLOADER := true
TARGET_NO_RECOVERY := false
TARGET_SCREEN_WIDTH := 1440
TARGET_SCREEN_HEIGHT := 3200

# Kernel
TARGET_KERNEL_SOURCE := kernel/meizu/m2391
TARGET_KERNEL_CONFIG := gki_defconfig m2391.config
TARGET_KERNEL_VERSION := 6.18
TARGET_KERNEL_CLANG_VERSION := r596125
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_KERNEL_DTB := dtbs
TARGET_DTB_LIST_WILDCARD := meizu/m2391

BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_CMDLINE := video=vfb:640x400,bpp=32,memsize=3072000 \
    firmware_class.path=/vendor/firmware bootconfig
BOARD_BOOTCONFIG := androidboot.hardware=qcom androidboot.memcg=1 \
    androidboot.usbcontroller=a600000.dwc3
BOARD_MKBOOTIMG_ARGS += --header_version 4 --kernel_offset 0x00008000 \
    --ramdisk_offset 0x01000000 --tags_offset 0x00000100 --dtb_offset 0x01f00000
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_DTBO_CFG := $(TARGET_KERNEL_SOURCE)/arch/arm64/boot/dts/meizu/dtbo.cfg

# Kernel modules (inline out-of-tree build)
TARGET_AUTO_COLLECT_KERNEL_MODULE_DEPS := true
TARGET_MODULE_ALIASES := kiwi_v2.ko:qca_cld3_kiwi_v2.ko

BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/configs/modules/modules.load.vendor_ramdisk))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/configs/modules/modules.load.recovery))
BOOT_KERNEL_MODULES := $(sort $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD) $(BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD))
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/configs/modules/modules.load.vendor_dlkm))
BOARD_SYSTEM_KERNEL_MODULES_LOAD := false
BOARD_DO_NOT_STRIP_VENDOR_MODULES := true
BOARD_DO_NOT_STRIP_VENDOR_RAMDISK_MODULES := true
BOARD_VENDOR_KERNEL_MODULES_BLOCKLIST_FILE := $(DEVICE_PATH)/configs/modules/modules.blocklist.vendor_dlkm
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_BLOCKLIST_FILE := $(DEVICE_PATH)/configs/modules/modules.blocklist.vendor_ramdisk

TARGET_KERNEL_EXT_MODULE_ROOT := kernel/meizu/m2391-modules
TARGET_KERNEL_EXT_MODULES := \
    meizu/system \
    qcom/opensource/touch-drivers/mz_gesture \
    meizu/power-notify \
    meizu/storage \
    meizu/tof-ai11ba \
    meizu/tof-vl53l1 \
    meizu/pwm-ir \
    meizu/audio-dummy \
    meizu/cs35l45 \
    meizu/cirrus-calibration \
    meizu/power-logger \
    meizu/power-thermal \
    meizu/power-interface \
    meizu/power-battery-logger \
    meizu/power-manager \
    meizu/power-charger \
    qcom/opensource/pmic-haptics \
    qcom/opensource/touch-drivers \
    qcom/opensource/mmrm-driver \
    qcom/opensource/securemsm-kernel/smcinvoke \
    qcom/opensource/securemsm-kernel/qrng \
    qcom/opensource/securemsm-kernel/crypto-qti \
    qcom/opensource/securemsm-kernel/hdcp \
    meizu/boot-mode \
    meizu/haptic-hv \
    nxp/opensource/uwb \
    nxp/opensource/driver \
    qcom/opensource/mm-drivers/msm_ext_display \
    qcom/opensource/mm-drivers/sync_fence \
    qcom/opensource/mm-drivers/hw_fence \
    qcom/opensource/display-drivers/msm \
    qcom/opensource/graphics-kernel \
    qcom/opensource/audio-kernel \
    qcom/opensource/dataipa \
    qcom/opensource/camera-kernel \
    qcom/opensource/video-driver \
    qcom/opensource/eva-kernel \
    qcom/opensource/wlan/platform \
    qcom/opensource/wlan/qcacld-3.0 \
    qcom/opensource/bt-kernel \
    qcom/opensource/datarmnet/core \
    qcom/opensource/datarmnet-ext/aps \
    qcom/opensource/datarmnet-ext/offload \
    qcom/opensource/datarmnet-ext/perf \
    qcom/opensource/datarmnet-ext/perf_tether \
    qcom/opensource/datarmnet-ext/sch \
    qcom/opensource/datarmnet-ext/shs \
    qcom/opensource/datarmnet-ext/wlan

include vendor/meizu/m2391/BoardConfigVendor.mk

TARGET_FS_CONFIG_GEN := $(DEVICE_PATH)/configs/config.fs

# Stock QSEE/camera/display binaries use the legacy ION allocator ABI.
$(call soong_config_set_bool,libion,legacy_impl,true)

# The stock QTI audio service was 64-bit (android.hardware.audio.service_64) and the
# Qualcomm AudioReach stack (GSL/AGM/PAL) only works from a 64-bit process: in a
# 32-bit one its gsl_init() fails with "ar_shmem_alloc failed" -> AGM init fails ->
# adev_open() fails -> loadHwModule("primary") returns -ENODEV -> no primary output
# at all, i.e. no sound.  The AOSP audio service defaults to compile_multilib
# "prefer32", so force the 64-bit variant so it loads /vendor/lib64/hw/*.
$(call soong_config_set_bool,android_hardware_audio,run_64bit,true)

# AudioReach, Codec2 audio and SoundTrigger are hosted by 64-bit services.
# Keep the unrelated 32-bit OMX, external camera and application stacks.
$(call soong_config_set,soundtrigger,audioserver_multilib,64)
$(call soong_config_set,qtiaudio,feature_agm_hidl,true)
$(call soong_config_set,qtiaudio,feature_pal_hidl,true)
$(call soong_config_set,qtiaudio,feature_hal_v7,true)
$(call soong_config_set,qtiaudio,feature_sound_trigger,true)

BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 25165824
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 104857600
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_PAGESIZE := 4096
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_USES_RECOVERY_AS_BOOT := false
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := false
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := false
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_RAMDISK_USE_LZ4 := true
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)
# Recovery keeps no OS-version override: releasetools appends the platform
# version arguments after the board recovery arguments, so an override here
# would only reach the standalone build and the OTA payload would disagree.
BOARD_RECOVERY_MKBOOTIMG_ARGS := --header_version 4
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
# Match the 1080-pixel recovery display mode with readable high-density resources.
TARGET_RECOVERY_DENSITY := xxhdpi
TARGET_RECOVERY_UI_SCREEN_WIDTH := 1080
BOARD_USES_METADATA_PARTITION := true
# dex_preopt_config.mk treats any nonempty value (including "false") as enabled.
BOARD_USES_SYSTEM_OTHER_ODEX :=

BOARD_SUPER_PARTITION_SIZE := 8589934592
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 8585740288
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    odm product system system_dlkm system_ext vendor vendor_dlkm

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
# Recovery add-ons need writable system filesystems.
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USES_VENDOR_DLKMIMAGE := true
BOARD_USES_SYSTEM_DLKMIMAGE := true
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
# Reserve 3 GiB in product, 256 MiB in system and 128 MiB in system_ext
# for recovery add-ons and their future updates.
BOARD_SYSTEMIMAGE_PARTITION_RESERVED_SIZE := 268435456
BOARD_SYSTEM_EXTIMAGE_PARTITION_RESERVED_SIZE := 134217728
BOARD_PRODUCTIMAGE_PARTITION_RESERVED_SIZE := 3221225472
# Let mke2fs size inode tables for the whole filesystem, including free space.
# The build default otherwise trims spare inodes too tightly for recovery add-ons.
BOARD_SYSTEMIMAGE_EXTFS_INODE_COUNT := -1
BOARD_SYSTEM_EXTIMAGE_EXTFS_INODE_COUNT := -1
BOARD_PRODUCTIMAGE_EXTFS_INODE_COUNT := -1

# Generate AVB metadata for all rebuilt partitions on an unlocked device.
BOARD_AVB_ENABLE := true
BOARD_AVB_RECOVERY_ADD_HASH_FOOTER_ARGS += --rollback_index 1
BOARD_AVB_ROLLBACK_INDEX := 0
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true
BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := 0
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 1

# Shipping level and firmware patch level of the proprietary hardware stack.
BOARD_SHIPPING_API_LEVEL := 33
VENDOR_SECURITY_PATCH := 2023-10-01
BOOT_SECURITY_PATCH := 2023-10-01
include device/qcom/sepolicy_vndr/SEPolicy.mk

SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/system_ext/private
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

DEVICE_MANIFEST_SKUS := kalama
DEVICE_MANIFEST_KALAMA_FILES := \
    $(DEVICE_PATH)/configs/vintf/manifest_kalama.xml \
    $(sort $(wildcard $(DEVICE_PATH)/configs/vintf/manifest/*.xml))
DEVICE_MATRIX_FILE := $(DEVICE_PATH)/configs/vintf/compatibility_matrix.xml

DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += $(DEVICE_PATH)/configs/vintf/framework_compatibility_matrix.xml
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/configs/properties/system.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/configs/properties/system_ext.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/configs/properties/vendor.prop
TARGET_ODM_PROP += $(DEVICE_PATH)/configs/properties/odm.prop
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/configs/fstab.qcom

# Point source-built Power and Display HALs at the QSSI display interfaces.
$(call soong_config_set,qtidisplay,headers_namespace,vendor/qcom/opensource/commonsys-intf/display)
$(call soong_config_set,qtidisplay,libdisplayconfig_qti_namespace,hardware/qcom-caf/sm8550)
$(call soong_config_set,qtidisplay,default,true)
$(call soong_config_set,qtidisplay,drmpp,true)
$(call soong_config_set,qtidisplay,gralloc4,true)
$(call soong_config_set,qtidisplay,gralloc_handle_has_custom_content_md_reserved_size,true)
$(call soong_config_set,qtidisplay,gralloc_handle_has_reserved_size,true)
$(call soong_config_set,qtidisplay,gralloc_handle_has_ubwcp_format,false)

# Wi-Fi (source-built wpa_supplicant, hostapd, and QCOM Wi-Fi HAL)
BOARD_WLAN_DEVICE := qcwcn
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_DEFAULT := qca_cld3
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X
