#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Keep the stock 32-bit OMX service from vendor instead of AOSP's source build.
TARGET_SUPPORTS_OMX_SERVICE := false

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, device/meizu/m2391/device.mk)
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_m2391
PRODUCT_DEVICE := m2391
PRODUCT_MANUFACTURER := meizu
PRODUCT_BRAND := Meizu
PRODUCT_MODEL := MEIZU 20 Pro

PRODUCT_GMS_CLIENTID_BASE := android-meizu

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="meizu_20Pro_CN-user 16 BQ2A.251016.001-BP2A.250605.031.A3 1764145455 release-keys" \
    BuildFingerprint=meizu/meizu_20Pro_CN/meizu20Pro:16/BQ2A.251016.001-BP2A.250605.031.A3/1764145455:user/release-keys
