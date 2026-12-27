#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Include the common OEM chipset BoardConfig.
include device/meizu/sm8550-common/BoardConfigCommon.mk

DEVICE_PATH := device/meizu/m2391

# Display
TARGET_SCREEN_HEIGHT := 3200
TARGET_SCREEN_WIDTH := 1440

# Kernel
TARGET_KERNEL_ADDITIONAL_FLAGS += CONFIG_MEIZU_M2391_DTB=y
TARGET_DTB_LIST_WILDCARD := vendor/meizu/m2391/m2391
BOARD_DTBO_CFG := kernel/meizu/sm8550-devicetrees/meizu/m2391/dtbo.cfg

# Kernel modules (device-specific)
BOARD_VENDOR_KERNEL_MODULES_LOAD += \
    ai11ba.ko \
    cirrus_cali_dlkm.ko \
    cs35l45_dlkm.ko \
    haptic_hv.ko \
    nxp-sr100.ko \
    vl53l1.ko \
    xcharge_chg_manager.ko

BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD += \
    xcharge_chg_manager.ko

TARGET_KERNEL_EXT_MODULES += \
    meizu/tof-ai11ba \
    meizu/tof-vl53l1 \
    meizu/cs35l45 \
    meizu/cirrus-calibration \
    meizu/haptic-hv \
    nxp/opensource/uwb

# OTA
TARGET_OTA_ASSERT_DEVICE := m2391,meizu20Pro

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/configs/properties/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/configs/properties/vendor.prop

# Security
BOARD_SHIPPING_API_LEVEL := 33

# SEPolicy
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# VINTF
DEVICE_MANIFEST_KALAMA_FILES += \
    $(sort $(wildcard $(DEVICE_PATH)/configs/vintf/manifest/*.xml))

# Inherit proprietary vendor BoardConfig
include vendor/meizu/m2391/BoardConfigVendor.mk
