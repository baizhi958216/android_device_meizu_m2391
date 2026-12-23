# SPDX-License-Identifier: Apache-2.0
DEVICE_PATH := device/meizu/m2391

$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)
$(call inherit-product, $(DEVICE_PATH)/source-packages.mk)

# Qualcomm Boot HAL preserves the GPT-based A/B slot attributes.
# Export upstream namespace roots. Matching vendor prebuilts use prefer: true
# to replace source placeholders, including PAL's libPeripheralStateUtils.
PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH) hardware/qcom-caf/bootctrl \
    hardware/qcom-caf/sm8550 hardware/qcom-caf/thermal hardware/qcom-caf/wlan \
    hardware/qcom-caf/wlan/qcwcn vendor/qcom/opensource/commonsys/display \
    vendor/qcom/opensource/commonsys-intf/display \
    vendor/qcom/opensource/dataservices

PRODUCT_SHIPPING_API_LEVEL := 33
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_USE_DYNAMIC_PARTITION_SIZE := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression.mk)

AB_OTA_UPDATER := true
AB_OTA_PARTITIONS := \
    boot dtbo init_boot odm product recovery system system_dlkm system_ext \
    vbmeta vbmeta_system vendor vendor_boot vendor_dlkm

PRODUCT_BUILD_BOOT_IMAGE := true
PRODUCT_BUILD_INIT_BOOT_IMAGE := true
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := true
PRODUCT_BUILD_RECOVERY_IMAGE := true
PRODUCT_BUILD_VENDOR_IMAGE := true
PRODUCT_BUILD_ODM_IMAGE := true
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := true
PRODUCT_BUILD_SYSTEM_DLKM_IMAGE := true
PRODUCT_BUILD_DEBUG_BOOT_IMAGE := false
PRODUCT_BUILD_DEBUG_VENDOR_BOOT_IMAGE := false
PRODUCT_BUILD_CACHE_IMAGE := false
PRODUCT_BUILD_USERDATA_IMAGE := false
PRODUCT_BUILD_SYSTEM_OTHER_IMAGE := false
PRODUCT_BUILD_SUPER_PARTITION := true

PRODUCT_EXTRA_VNDK_VERSIONS := 33

# Prioritize install completion; ART can verify code at runtime and optimize
# apps later through background dexopt. Overrides runtime_libart.mk's default.
PRODUCT_SYSTEM_PROPERTIES += \
    pm.dexopt.install=skip

# Native libbinder needs this LLNDK library, absent from the VNDK 33 list.
PRODUCT_VENDOR_LINKER_CONFIG_FRAGMENTS += $(DEVICE_PATH)/configs/linker.config.json
PRODUCT_COMPATIBLE_PROPERTY_OVERRIDE := true
PRODUCT_ENFORCE_VINTF_MANIFEST := true
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := true

PRODUCT_PACKAGES += \
    android.hardware.biometrics.face-service.m2391 \
    android.hardware.graphics.mapper@4.0-impl-qti-display \
    android.hardware.ir-service.m2391 \
    android.hardware.vibrator-service.m2391 \
    init.qti.display_boot.rc \
    init.qti.display_boot.sh \
    vendor.qti.hardware.display.allocator-service \
    vendor.qti.hardware.display.composer-service \
    vendor.qti.hardware.display.demura-service \
    M2391Gestures \
    M2391ApertureOverlay \
    M2391FrameworkOverlay \
    M2391SettingsOverlay \
    M2391LineageOverlay \
    M2391TelephonyOverlay \
    M2391SystemUIOverlay \
    M2391TetheringOverlay \
    M2391TetheringOverlayGoogle \
    M2391WifiOverlay \
    M2391UwbOverlay \
    android.hidl.allocator@1.0-service \
    android.frameworks.sensorservice@1.0 \
    m2391_framework_compatibility_matrix_7 \
    update_engine \
    update_verifier \
    bootctl

# IServiceManager's C++ ABI must match the source-built vendor libbinder.
PRODUCT_PACKAGES += vndservicemanager

# Legacy XMLDocument ABI used by the proprietary display and power stack.
PRODUCT_PACKAGES += libtinyxml2-v34

# Linux 6.18 provides ashmem for the API 33 vendor and sandboxed apps.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/init/init.m2391-memfd.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/init.m2391-memfd.rc

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/init/zz-vndservicemanager.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-vndservicemanager.rc

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/keylayout/main_touch.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/main_touch.kl

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/permissions/privapp-permissions-m2391-gestures.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-m2391-gestures.xml

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/display/display_port_130.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_port_130.xml

# Default built-in voice call TX graphs to dual-mic endfire matching stock ACDB.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/resourcemanager_kalama_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_kalama/resourcemanager_kalama_mtp.xml \
    $(DEVICE_PATH)/configs/audio/usecaseKvManager.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usecaseKvManager.xml

# Thermal, PerfHAL, init, and post-boot overrides tuned for Linux 6.18.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/thermal/thermal-engine.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine.conf \
    $(DEVICE_PATH)/configs/init/init.target.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.target.rc \
    $(DEVICE_PATH)/configs/perf/targetresourceconfigs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/perf/targetresourceconfigs.xml \
    $(DEVICE_PATH)/configs/init/init.kernel.post_boot-kalama_default_3_4_1.sh:$(TARGET_COPY_OUT_VENDOR)/bin/init.kernel.post_boot-kalama_default_3_4_1.sh \
    $(DEVICE_PATH)/configs/init/init.qcom.post_boot.sh:$(TARGET_COPY_OUT_VENDOR)/bin/init.qcom.post_boot.sh \
    $(DEVICE_PATH)/configs/init/init.qcom.sh:$(TARGET_COPY_OUT_VENDOR)/bin/init.qcom.sh

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.biometrics.face.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.biometrics.face.xml

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/init/init.camera.m2391.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.camera.m2391.rc \
    $(DEVICE_PATH)/configs/init/init.m2391-charger.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.m2391-charger.rc \
    $(DEVICE_PATH)/configs/init/init.m2391-display.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.m2391-display.rc \
    $(DEVICE_PATH)/configs/init/init.m2391-usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.m2391-usb.rc

# The generic default only covers cameras 0/1 and omits 4K. Include the physical
# auxiliaries and logical camera 4 using modes exposed by this device's HAL.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/media/media_profiles_m2391.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_m2391.xml
PRODUCT_SYSTEM_PROPERTIES += \
    media.settings.xml=/vendor/etc/media_profiles_m2391.xml

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/wifi/qcom-hals.xml:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/vendor_hals/qcom.xml

# Fingerprint payment app-to-HAL bridge (ordinary fingerprint unlock is separate).
PRODUCT_PACKAGES += IFAAService

# IMS userspace and its source-built Qualcomm extension library.
PRODUCT_PACKAGES += m2391_qcril_database QtiTelephonyService ims ims-ext-common ims_ext_common.xml M2391CarrierConfigOverlay \
    qti-telephony-hidl-wrapper qti-telephony-utils \
    qti_telephony_hidl_wrapper.xml qti_telephony_utils.xml
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/permissions/privapp-permissions-m2391-ims.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-m2391-ims.xml

# Dual-SIM default (NR/LTE/GSM/WCDMA).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.telephony.default_network=26,26

# Vendor filesystem and source-generated SELinux policy.
PRODUCT_PACKAGES += \
    fs_config_dirs_nonsystem \
    fs_config_files_nonsystem \
    vendor_firmware_mnt_mountpoint \
    vendor_bt_firmware_mountpoint \
    vendor_dsp_mountpoint \
    vendor_compatibility_matrix.xml

PRODUCT_PACKAGES += \
    adbd.recovery \
    cgroups.recovery.json \
    charger.recovery \
    init_second_stage.recovery \
    ld.config.recovery.txt \
    linker.recovery \
    otacerts.recovery \
    recovery \
    update_engine_sideload \
    servicemanager.recovery \
    shell_and_utilities_recovery \
    watchdogd.recovery \
    android.hardware.boot-service.qti.recovery \
    android.hardware.fastboot-service.example_recovery \
    android.hardware.health-service.example_recovery

PRODUCT_VENDOR_PROPERTIES += \
    ro.recovery.usb.vid?=18D1 \
    ro.recovery.usb.adb.pid?=D001 \
    ro.recovery.usb.fastboot.pid?=4EE0

PRODUCT_HOST_PACKAGES += \
    e2fsdroid \
    mke2fs \
    sload_f2fs \
    make_f2fs

# Use the same partition layout in Android, first-stage init and recovery.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/fstab.qcom:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.qcom \
    $(DEVICE_PATH)/configs/fstab.qcom:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.qcom \
    $(DEVICE_PATH)/configs/init/init.recovery.qcom.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.qcom.rc

# Preserve upstream notices alongside the notices generated for this build.
PRODUCT_COPY_FILES += \
    vendor/meizu/m2391/proprietary/vendor/etc/NOTICE.xml.gz:$(TARGET_COPY_OUT_VENDOR)/etc/NOTICE.stock.xml.gz \
    vendor/meizu/m2391/proprietary/odm/etc/NOTICE.xml.gz:$(TARGET_COPY_OUT_ODM)/etc/NOTICE.stock.xml.gz \
    vendor/meizu/m2391/proprietary/vendor_dlkm/etc/NOTICE.xml.gz:$(TARGET_COPY_OUT_VENDOR_DLKM)/etc/NOTICE.stock.xml.gz \
    vendor/meizu/m2391/proprietary/system_dlkm/etc/NOTICE.xml.gz:$(TARGET_COPY_OUT_SYSTEM_DLKM)/etc/NOTICE.stock.xml.gz

$(call inherit-product, vendor/meizu/m2391/m2391-vendor.mk)

# COW v2/gzip matches the supported Android 12.1-based recovery.
PRODUCT_VIRTUAL_AB_COW_VERSION := 2
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := gz

# Device-specific overlays and filesystem links.
PRODUCT_PACKAGES += \
    m2391_qesdk_vendor_lib \
    m2391_ConnectivityResCommon_Vendor_Mz \
    m2391_FrameworksResCommon_Vendor_Mz \
    m2391_FrameworksResTarget_Vendor \
    m2391_MeizuFrameworksResTarget \
    m2391_NetworkStackResCommon_Vendor_Mz \
    m2391_SecureElementResTarget_Vendor \
    m2391_WifiResCommon_Vendor_Mz \
    m2391_WifiResTarget \
    m2391_WifiResTarget_spf \
    m2391_link_firmware_wlan_qca_cld_kiwi_v2_WCNSS_qcom_cfg_ini \
    m2391_link_firmware_wlan_qca_cld_kiwi_v2_wlan_mac_bin \
    m2391_link_firmware_wlanmdsp_otaupdate \
    m2391_link_lib_libEGL_adreno_so \
    m2391_link_lib_libGLESv2_adreno_so \
    m2391_link_lib_libq3dtools_adreno_so \
    m2391_link_lib64_libEGL_adreno_so \
    m2391_link_lib64_libGLESv2_adreno_so \
    m2391_link_lib64_libq3dtools_adreno_so
