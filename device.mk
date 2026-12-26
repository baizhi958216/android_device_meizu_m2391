#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/meizu/m2391

# Common definitions
$(call inherit-product, hardware/qcom-caf/common/common.mk)
$(call inherit-product, frameworks/native/build/phone-xhdpi-6144-dalvik-heap.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)
$(call inherit-product, $(DEVICE_PATH)/source-packages.mk)

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 33

# Dynamic partitions & Virtual A/B
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_USE_DYNAMIC_PARTITION_SIZE := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=erofs \
    POSTINSTALL_OPTIONAL_vendor=true

PRODUCT_BUILD_BOOT_IMAGE := true
PRODUCT_BUILD_INIT_BOOT_IMAGE := true
PRODUCT_BUILD_ODM_IMAGE := true
PRODUCT_BUILD_RECOVERY_IMAGE := true
PRODUCT_BUILD_SUPER_PARTITION := true
PRODUCT_BUILD_SYSTEM_DLKM_IMAGE := true
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := true
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := true
PRODUCT_BUILD_VENDOR_IMAGE := true
PRODUCT_BUILD_USERDATA_IMAGE := false

# VNDK & VINTF
PRODUCT_COMPATIBLE_PROPERTY_OVERRIDE := true
PRODUCT_ENFORCE_VINTF_MANIFEST := true
PRODUCT_EXTRA_VNDK_VERSIONS := 33
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := true
PRODUCT_VENDOR_LINKER_CONFIG_FRAGMENTS += $(DEVICE_PATH)/configs/linker.config.json

# Audio
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/resourcemanager_kalama_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_kalama/resourcemanager_kalama_mtp.xml \
    $(DEVICE_PATH)/configs/audio/usecaseKvManager.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usecaseKvManager.xml

# Compatibility libraries
PRODUCT_PACKAGES += \
    android.frameworks.sensorservice@1.0 \
    android.hidl.allocator@1.0-service \
    libtinyxml2-v34 \
    m2391_framework_compatibility_matrix_7 \
    vndservicemanager

# Display
PRODUCT_PACKAGES += \
    android.hardware.graphics.mapper@4.0-impl-qti-display \
    init.qti.display_boot.rc \
    init.qti.display_boot.sh \
    vendor.qti.hardware.display.allocator-service \
    vendor.qti.hardware.display.composer-service \
    vendor.qti.hardware.display.demura-service

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/display/display_port_130.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_port_130.xml

# Fstab & Init
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/fstab.qcom:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.qcom \
    $(DEVICE_PATH)/configs/fstab.qcom:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.qcom \
    $(DEVICE_PATH)/configs/init/init.camera.m2391.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.camera.m2391.rc \
    $(DEVICE_PATH)/configs/init/init.kernel.post_boot-kalama_default_3_4_1.sh:$(TARGET_COPY_OUT_VENDOR)/bin/init.kernel.post_boot-kalama_default_3_4_1.sh \
    $(DEVICE_PATH)/configs/init/init.m2391-charger.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.m2391-charger.rc \
    $(DEVICE_PATH)/configs/init/init.m2391-display.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.m2391-display.rc \
    $(DEVICE_PATH)/configs/init/init.m2391-memfd.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/init.m2391-memfd.rc \
    $(DEVICE_PATH)/configs/init/init.m2391-usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.m2391-usb.rc \
    $(DEVICE_PATH)/configs/init/init.qcom.post_boot.sh:$(TARGET_COPY_OUT_VENDOR)/bin/init.qcom.post_boot.sh \
    $(DEVICE_PATH)/configs/init/init.qcom.sh:$(TARGET_COPY_OUT_VENDOR)/bin/init.qcom.sh \
    $(DEVICE_PATH)/configs/init/init.recovery.qcom.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.qcom.rc \
    $(DEVICE_PATH)/configs/init/init.target.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.target.rc \
    $(DEVICE_PATH)/configs/init/zz-vndservicemanager.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-vndservicemanager.rc

# Gestures & Input
PRODUCT_PACKAGES += \
    M2391Gestures

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/keylayout/main_touch.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/main_touch.kl \
    $(DEVICE_PATH)/configs/permissions/privapp-permissions-m2391-gestures.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-m2391-gestures.xml

# IFAA
PRODUCT_PACKAGES += \
    IFAAService

# IR & Vibrator
PRODUCT_PACKAGES += \
    android.hardware.ir-service.m2391 \
    android.hardware.vibrator-service.m2391

# Media
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/media/media_profiles_m2391.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_m2391.xml

PRODUCT_SYSTEM_PROPERTIES += \
    media.settings.xml=/vendor/etc/media_profiles_m2391.xml

# Mountpoints
PRODUCT_PACKAGES += \
    vendor_bt_firmware_mountpoint \
    vendor_dsp_mountpoint \
    vendor_firmware_mnt_mountpoint

# Overlays
PRODUCT_PACKAGES += \
    M2391ApertureOverlay \
    M2391CarrierConfigOverlay \
    M2391FrameworkOverlay \
    M2391LineageOverlay \
    M2391SecureElementOverlay \
    M2391SettingsOverlay \
    M2391SystemUIOverlay \
    M2391TelephonyOverlay \
    M2391TetheringOverlay \
    M2391TetheringOverlayGoogle \
    M2391UwbOverlay \
    M2391WifiOverlay

# Perf & Thermal
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/perf/targetresourceconfigs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/perf/targetresourceconfigs.xml \
    $(DEVICE_PATH)/configs/thermal/thermal-engine.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine.conf

# Recovery & Update engine
PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti.recovery \
    android.hardware.fastboot-service.example_recovery \
    android.hardware.health-service.example_recovery \
    bootctl \
    otapreopt_script \
    update_engine \
    update_engine_sideload \
    update_verifier

# Telephony & IMS
PRODUCT_PACKAGES += \
    ims \
    ims-ext-common \
    ims_ext_common.xml \
    m2391_qcril_database \
    qti-telephony-hidl-wrapper \
    qti-telephony-utils \
    qti_telephony_hidl_wrapper.xml \
    qti_telephony_utils.xml \
    QtiTelephonyService

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/permissions/privapp-permissions-m2391-ims.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-m2391-ims.xml

PRODUCT_SYSTEM_PROPERTIES += \
    ro.telephony.default_network=26,26

# Wi-Fi
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/wifi/qcom-hals.xml:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/vendor_hals/qcom.xml

# Vendor configurations
$(call inherit-product, vendor/meizu/m2391/m2391-vendor.mk)

# Vendor symlinks
PRODUCT_PACKAGES += \
    m2391_link_firmware_wlan_qca_cld_kiwi_v2_WCNSS_qcom_cfg_ini \
    m2391_link_firmware_wlan_qca_cld_kiwi_v2_wlan_mac_bin \
    m2391_link_firmware_wlanmdsp_otaupdate \
    m2391_link_lib64_libEGL_adreno_so \
    m2391_link_lib64_libGLESv2_adreno_so \
    m2391_link_lib64_libq3dtools_adreno_so
