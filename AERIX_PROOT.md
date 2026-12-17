# AERIX Proot-first Kernel — Realme Pad RMP6768

This branch is based on the known-good `aerix-balanced` baseline. It targets
original Homedroid's Alpine/PRoot workload on the Realme Pad (RMP2102/RMP6768,
MediaTek MT6768, Android 13, Linux 4.14.311).

## Scope

- Proot-first; no Docker or container-runtime target.
- Preserve SELinux kernel support and its enabled default.
- Preserve the balanced CPU, thermal, scheduler, PREEMPT, ZRAM and HZ policy.
- Retain Android filesystem and networking support from the device defconfig.
- Do not add user namespaces, cgroup device/pids controllers, or block cgroups
  for a workload that does not need Docker.
- Do not change CPU frequencies, voltage tables, thermal limits, or governor.

Proot uses userspace syscall translation/ptrace; it does not need Docker's
cgroup resource controllers, user namespaces, veth/bridge container network,
or container device filtering. Existing Android networking stays intact.

## Build and validation

GitHub Actions workflow:
`.github/workflows/aerix-proot-kernel.yml`

The workflow starts from `RMP6768_defconfig`, merges the existing balanced
server fragment and `aerix_proot.fragment`, resolves dependencies with
`olddefconfig`, verifies the final configuration, and compiles the kernel.

A successful build is not proof of device compatibility. Validate Android
boot, Wi-Fi/Bluetooth/touch, storage, SELinux Enforcing, Homedroid startup,
Alpine/PRoot, and qBittorrent WebUI before considering installation.

## Artifact safety

The workflow uploads raw diagnostic outputs and configuration files only.
It does not create an AnyKernel package, boot image, recovery ZIP, or installer.
Do not flash these artifacts. Verify the exact ROM/firmware, boot image and
ramdisk layout, boot header, DTB/DTBO, vendor modules, AVB/vbmeta requirements,
and recovery path first. Keep the known-good boot image and Balanced kernel.
