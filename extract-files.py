#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from camera_multicam_fixup import fix_camera_multicam

from extract_utils.fixups_blob import blob_fixup
from extract_utils.fixups_lib import lib_fixups
from extract_utils.main import ExtractUtils, ExtractUtilsModule

module = ExtractUtilsModule(
    'm2391',
    'meizu',
    add_firmware_proprietary_file=True,
    lib_fixups=lib_fixups,
    namespace_imports=[
        'device/meizu/m2391',
        'device/meizu/sm8550-common',
        'hardware/qcom-caf/sm8550',
        'hardware/qcom-caf/thermal',
        'hardware/qcom-caf/wlan/qcwcn',
        'hardware/qcom-caf/wlan',
        'vendor/meizu/sm8550-common',
        'vendor/qcom/opensource/commonsys/display',
        'vendor/qcom/opensource/commonsys-intf/display',
        'vendor/qcom/opensource/dataservices',
    ],
    blob_fixups={
        'vendor/etc/izat.conf': blob_fixup().regex_replace(
            r'(PROCESS_NAME=lowi-server\nPROCESS_ARGUMENT=\n)PROCESS_STATE=DISABLED\n',
            r'\1PROCESS_STATE=ENABLED\n\n',
        ),
        # Retain caller receive buffer capacity instead of overwriting w2 with 4.
        'vendor/lib64/uwb_uci.helios.nxp4mz.so': blob_fixup().sig_replace(
            'c0 03 00 b4 82 00 80 52 f3 03 01 aa 50 38 00 94',
            'c0 03 00 b4 1f 20 03 d5 f3 03 01 aa 50 38 00 94',
        ),
        # The logical m2391 rear camera advertises three sensors but its stock
        # default MCX table omits tele. Retain its sensor/calibration mapping.
        'vendor/lib64/hw/com.qti.chi.override.so':
            blob_fixup().call(fix_camera_multicam),
        # The three-camera SAT engine uses the same wrapper ABI. Keep the dual
        # zoom translator: replacing it with the triple translator breaks crops.
        'vendor/lib64/libarcsoft_dual_sat.so': blob_fixup().binary_regex_replace(
            rb'libarcsoft_triple_sat\.so\x00',
            b'libarcsoft_dual_sat.so\x00\x00\x00',
        ),
        # On Linux 6.18 physical_package_id returns 0 for all 8 CPUs while
        # cluster_id returns 0/1/2. Read cluster_id directly so thermal-engine-v2
        # registers cpu-cluster1 and cpu-cluster2 as cpufreq devices instead of
        # writing raw kHz values to generic cooling_device cur_state.
        'vendor/bin/thermal-engine-v2': blob_fixup().binary_regex_replace(
            rb'/sys/devices/system/cpu/cpu%d/topology/physical_package_id\x00',
            b'/sys/devices/system/cpu/cpu%d/topology/cluster_id\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00',
        ),
        # EEPROM pair verification needs the real bootloader PSN. Expose it
        # through a camera-owned vendor property instead of default_prop.
        'vendor/lib64/hw/camera.qcom.so': blob_fixup().binary_regex_replace(
            rb'ro\.meizu\.hardware\.psn\x00', b'ro.vendor.camera.psn\x00\x00',
        ),
        # Qualcomm's Android 13 display consumers embed the old XMLDocument layout.
        (
            'vendor/lib64/libdpps.so',
            'vendor/lib64/libsnapdragoncolor-manager.so',
        ): blob_fixup().replace_needed('libtinyxml2.so', 'libtinyxml2-v34.so'),
        (
            'vendor/bin/qguard',
            'vendor/lib64/libqfp-service.so',
            'vendor/lib64/nfc_nci.nqx.default.hw.so',
            'vendor/lib64/hw/vendor.rongcard.hardware.eid_rk@1.0-impl.so',
        ): blob_fixup().replace_needed('libbase.so', 'libbase-v33.so'),
        # Proprietary HIDL interface has no source metadata for init's checker.
        'vendor/etc/init/qfp-daemon.rc': blob_fixup().regex_replace(
            r'(?m)^[ \t]*interface vendor\.qti\.hardware\.fingerprint@1\.0::.*\n', '',
        ),
    },
)

if __name__ == '__main__':
    utils = ExtractUtils.device_with_common(
        module, 'sm8550-common', module.vendor
    )
    utils.run()
