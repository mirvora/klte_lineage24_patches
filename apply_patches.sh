#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <path-to-lineage-24.0-root>"
  exit 1
fi

TOP="$(cd "$1" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"

echo "==> Applying bionic patches..."
git -C "$TOP/bionic" apply "$HERE/patches/bionic/0001-linker-Add-LD_SHIM_LIBS-and-SDK_VERSION_OVERRIDES.patch"
git -C "$TOP/bionic" apply "$HERE/patches/bionic/0002-arc4random-Fallback-to-pthread_atfork-on-EINVAL.patch"
git -C "$TOP/bionic" apply "$HERE/patches/bionic/0003-spawn-Fall-back-when-close_range-returns-ENOSYS.patch"

echo "==> Applying system/tools/mkbootimg patch..."
git -C "$TOP/system/tools/mkbootimg" apply "$HERE/patches/system_tools_mkbootimg/0001-mkbootimg-Restore-Qualcomm-v0-dt-support.patch"

echo "==> Installing hardware/libhardware/include_all/hardware/display_defs.h..."
cp "$HERE/patches/hardware_libhardware/include_all/hardware/display_defs.h" \
   "$TOP/hardware/libhardware/include_all/hardware/display_defs.h"
ln -sf ../../include_all/hardware/display_defs.h \
   "$TOP/hardware/libhardware/include/hardware/display_defs.h"

echo "==> Applying hardware/qcom-caf/common patch & msm8974 Android.bp symlink..."
git -C "$TOP/hardware/qcom-caf/common" apply "$HERE/patches/hardware_qcom-caf_common/0001-qcom-caf-Wire-msm8974-and-guard-qcwcn-on-bcmdhd.patch"
ln -sf ../common/os_pickup_qssi.bp "$TOP/hardware/qcom-caf/msm8974/Android.bp"

echo "==> Applying hardware/samsung patch & mkbootimg.mk..."
git -C "$TOP/hardware/samsung" apply "$HERE/patches/hardware_samsung/0001-samsung-Add-hardware-google-pixel-usb-import.patch"
cp "$HERE/patches/hardware_samsung/mkbootimg.mk" "$TOP/hardware/samsung/mkbootimg.mk"

echo "==> Applying device/qcom/sepolicy-legacy-um patch..."
git -C "$TOP/device/qcom/sepolicy-legacy-um" apply "$HERE/patches/device_qcom_sepolicy-legacy-um/0001-sepolicy-legacy-um-Enable-msm8974-platform.patch"

echo "==> Applying system/core patches..."
git -C "$TOP/system/core" apply "$HERE/patches/system_core/0001-libprocessgroup-Fall-back-to-cgroup-v1-when-cgroup2-missing.patch"
git -C "$TOP/system/core" apply "$HERE/patches/system_core/0002-tombstoned-Fall-back-when-O_TMPFILE-is-unsupported.patch"

if [ -d "$TOP/vendor/gapps/arm" ]; then
  echo "==> Applying vendor/gapps arm EROFS APEX unpack patch..."
  git -C "$TOP/vendor/gapps" apply "$HERE/patches/vendor_gapps/0001-arm-Unpack-gmssystem-EROFS-APEX-to-priv-app-for-legacy-kernels.patch"
fi

echo "==> Applying packages/modules/Connectivity no-eBPF fallback patch..."
git -C "$TOP/packages/modules/Connectivity" apply "$HERE/patches/packages_modules_Connectivity/0001-Connectivity-Support-ro.kernel.ebpf.supported-false.patch"

echo "==> Applying system/netd no-eBPF BandwidthController and netutils patches..."
git -C "$TOP/system/netd" apply "$HERE/patches/system_netd/0001-netd-Skip-xt_bpf-iptables-rules-when-eBPF-unsupported.patch"
git -C "$TOP/system/netd" apply "$HERE/patches/system_netd/0002-netutils_wrappers-Match-legacy-rmnet-interface-names.patch"

echo "==> Applying hardware/ril RIL v6/v8/v9 compatibility patch..."
git -C "$TOP/hardware/ril" apply "$HERE/patches/hardware_ril/0001-libril-Restore-support-for-RIL-v6-v8-and-v9-stacks.patch"

echo "==> Applying hardware/lineage/interfaces radio@1.4-legacy empty-token patch..."
git -C "$TOP/hardware/lineage/interfaces" apply "$HERE/patches/hardware_lineage_interfaces/0001-radio-1.4-legacy-Skip-empty-tokens-in-DelimitedStrTo.patch"

echo "==> Applying art libartbase memfd_create patch..."
git -C "$TOP/art" apply "$HERE/patches/art/0001-libartbase-Allow-memfd_create-on-kernels-with-backpo.patch"

echo "==> Applying packages/modules/adb blocking FunctionFS patch..."
git -C "$TOP/packages/modules/adb" apply "$HERE/patches/packages_modules_adb/0001-adbd-Support-blocking-FunctionFS-when-sys.usb.ffs.ai.patch"

echo "==> Applying frameworks/av Camera HALv1 restoration patches..."
git -C "$TOP/frameworks/av" apply "$HERE/patches/frameworks_av/0001-Camera-Restore-camera-HALv1-support-in-AOSP-16-QPR2-.patch"
git -C "$TOP/frameworks/av" apply "$HERE/patches/frameworks_av/0002-CameraService-Add-supportsCameraApi-method-to-check-.patch"
git -C "$TOP/frameworks/av" apply "$HERE/patches/frameworks_av/0003-camera-Don-t-segfault-if-we-get-a-NULL-parameter.patch"
git -C "$TOP/frameworks/av" apply "$HERE/patches/frameworks_av/0004-camera-Build-the-legacy-HAL1-path-on-lineage-24.0.patch"

echo "==> Applying frameworks/base Camera HALv1 and splice fallback patches..."
git -C "$TOP/frameworks/base" apply "$HERE/patches/frameworks_base/0001-Camera-Restore-camera-HALv1-support-in-AOSP-16-2-2.patch"
git -C "$TOP/frameworks/base" apply "$HERE/patches/frameworks_base/0002-Camera-Update-legacy-camera-handling-and-support-for.patch"
git -C "$TOP/frameworks/base" apply "$HERE/patches/frameworks_base/0003-CameraManager-Update-supportsCamera2ApiLocked-to-thr.patch"
git -C "$TOP/frameworks/base" apply "$HERE/patches/frameworks_base/0004-camera2-legacy-Implement-the-new-ICameraDeviceUser-m.patch"
git -C "$TOP/frameworks/base" apply "$HERE/patches/frameworks_base/0005-FileUtils-Fall-back-to-a-userspace-copy-when-splice-.patch"
git -C "$TOP/frameworks/base" apply "$HERE/patches/frameworks_base/0006-camera2-Initialise-and-null-guard-multiResConcurrent.patch"

echo "All klte LineageOS 24.0 patches applied cleanly."
