# Samsung Galaxy S5 (`klte`) — LineageOS 24.0 Build Patches & Local Manifest

Everything required to build **LineageOS 24.0 (Android 17)** cleanly for the Samsung Galaxy S5 (`SM-G900F` / `klte`) with:

- **Enforcing SELinux** (`device/qcom/sepolicy-legacy-um` + cleaned vendor/private policy)
- **Signed `user` / `release-keys` hygiene** (`ro.adb.secure=1`, `ro.debuggable=0`)
- **Linux 3.4.113 + BakaSU** (`MADV_WIPEONFORK`, `olddefconfig`, Python 3 `gcc-wrapper.py`, manual hooks)
- **Full MindTheGapps (`arm`) fit** inside `klte`'s 2.24 GiB `/system` partition
- **Accurate SM-G900F hardware PIT sizes** (`BOOT` 13 MiB, `RECOVERY` 15 MiB)

## Repositories

- Kernel: [`mirvora/android_kernel_samsung_msm8974`](https://github.com/mirvora/android_kernel_samsung_msm8974) (`lineage-24.0`)
- Device tree: [`mirvora/android_device_samsung_klte`](https://github.com/mirvora/android_device_samsung_klte) (`lineage-24.0`)
- Common tree: [`mirvora/android_device_samsung_msm8974-common`](https://github.com/mirvora/android_device_samsung_msm8974-common) (`lineage-24.0`)

## Usage

1. Copy `local_manifests/klte.xml` into `<lineage-24.0>/.repo/local_manifests/`.
2. Sync the tree (including the `KernelSU` submodule inside `kernel/samsung/msm8974`):
   ```bash
   repo sync -c --no-tags --no-clone-bundle
   git -C kernel/samsung/msm8974 submodule update --init --recursive
   ```
3. Apply the platform patches:
   ```bash
   ./apply_patches.sh /path/to/lineage-24.0
   ```
4. Extract or place proprietary blobs under `vendor/samsung/kltexx` and `vendor/samsung/msm8974-common`.
5. Build:
   ```bash
   source build/envsetup.sh
   export WITH_GMS=true
   lunch lineage_klte-cp2a-user
   m bacon
   ```
