#  Device Tree for MEIZU 20 Pro (`m2391`)

## Build

After initializing the WuWaROM `lily` manifest, install this device's local manifest from the root of the Android source tree. It selects the device tree, vendor files, kernel and kernel modules.

```sh
mkdir -p .repo/local_manifests
curl -fL https://raw.githubusercontent.com/baizhi958216/android_device_meizu_m2391/refs/heads/lily/local_manifest.xml -o .repo/local_manifests/m2391.xml
repo sync -c
```

Sourcing the build environment applies the four patches in this device tree to the upstream CAF sources. Repeated runs skip patches already applied.

```sh
source build/envsetup.sh
export SOONG_INCREMENTAL_ANALYSIS=false
lunch wuwa_m2391 cp2a userdebug
m -j24 wuwa
```

## Spec Sheet

| Feature          | Specification |
| :---------------- | :-------------------------------- |
| CPU              | 1x3.2 GHz Cortex-X3 & 2x2.8 GHz Cortex-A715 & 2x2.8 GHz Cortex-A710 & 3x2.0 GHz Cortex-A510 |
| Chipset          | Qualcomm SM8550-AB Snapdragon 8 Gen 2 (4 nm) |
| GPU              | Adreno 740 |
| Memory           | 8 GB / 12 GB, LPDDR5X |
| Shipped Software | Android 13, Flyme 10 |
| Storage          | 128 GB / 256 GB / 512 GB (UFS 3.1 for 128 GB; UFS 4.0 for 256 GB / 512 GB) |
| Battery          | 5000 mAh (typical), 80 W wired / 50 W wireless charging |
| Dimensions       | 164.2 x 76.4 x 7.8 mm |
| Display          | 6.81-inch LTPO AMOLED, 3200 x 1440, 120 Hz |
| Rear Camera      | 50 MP, f/1.88 (wide), OIS |
|                  | 50 MP, f/1.85 (portrait telephoto) |
|                  | 50 MP, f/2.2, 129° (ultrawide / macro) |
| Front Camera     | 32 MP, f/2.45 |
| Release Date     | April 3, 2023 (announced March 30, 2023) |

## Device Picture

![MEIZU 20 Pro](https://openfile.meizu.com/group1/M00/0B/50/Cgbj0GTkEiiACPvqAAdsxsQKM48695.png)
