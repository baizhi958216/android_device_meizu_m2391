#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/meizu/m2391

# Inherit common SM8550 configuration
$(call inherit-product, device/meizu/sm8550-common/common.mk)

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 33

# Prioritize install completion; ART verifies/optimizes via background dexopt.
PRODUCT_SYSTEM_PROPERTIES += \
    pm.dexopt.install=skip

# Audio
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/resourcemanager_kalama_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_kalama/resourcemanager_kalama_mtp.xml \
    $(DEVICE_PATH)/configs/audio/usecaseKvManager.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usecaseKvManager.xml

# Display
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/display/display_port_130.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_port_130.xml

# Init
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/init/init.camera.m2391.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.camera.m2391.rc

# Media
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/media/media_profiles_m2391.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_m2391.xml

PRODUCT_SYSTEM_PROPERTIES += \
    media.settings.xml=/vendor/etc/media_profiles_m2391.xml

# Overlays
PRODUCT_PACKAGES += \
    M2391ApertureOverlay \
    M2391FrameworkOverlay \
    M2391SystemUIOverlay \
    M2391UwbOverlay

# Thermal
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/thermal/thermal-engine.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine.conf

# Vibrator
PRODUCT_PACKAGES += \
    android.hardware.vibrator-service.meizu

# Vendor configurations
$(call inherit-product, vendor/meizu/m2391/m2391-vendor.mk)
