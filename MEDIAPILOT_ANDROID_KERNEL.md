# MediaPilot Android kernel profile — Realme Pad RMP6768

## Purpose

This branch is for the existing Android 13 installation running MediaPilot as a native Android app. It is not the AERIX Linux, Docker, or proot profile.

## Source and baseline

- Kernel repository: `nandesh619/android_kernel_realme_server`
- Base: `arrow-13.1`
- Device config: `arch/arm64/configs/RMP6768_defconfig`
- Kernel line: Linux 4.14.311
- Toolchain family: Android Clang r487747 with the matching Android GCC 4.9 cross tools
- The workflow checks out the exact commit that triggered the run.

The first build intentionally starts from the unmodified device defconfig and runs `olddefconfig`. It does not merge `aerix_docker.fragment`, `aerix_proot.fragment`, `aerix_server.fragment`, or the Linux userspace fragment.

## Keep enabled

- Android's existing cgroups, memory controller and namespace set.
- SELinux support in **permissive-by-default** development mode (`CONFIG_SECURITY_SELINUX_DEVELOP=y`) and Android seccomp filtering.
- MediaTek MT6768 and its existing USB host/OTG path.
- USB mass storage, ext4 and FUSE support for removable storage.
- Existing swap, ZRAM/zsmalloc, AIO and inotify support.
- Existing Android CPU, scheduler, thermal, Wi-Fi, Bluetooth, display, touch and power-management configuration.

## Do not add for this app profile

The Docker fragment's extra user namespaces, IPC namespace, System V/POSIX IPC, cgroup pids/device controllers and block cgroup throttling are not added. These are not requirements for a native Android app using libtorrent4j and Android's Storage Access Framework.

Do not blindly turn off bridge, veth, netfilter/NAT, overlayfs or other options that are already present in the upstream Android defconfig. Android tethering, VPN, system services or vendor features may use them. The profile removes the Docker-specific *additions* by not merging the Docker fragment; it does not strip the Android baseline.

## SELinux mode

- Keep SELinux compiled in (`CONFIG_SECURITY_SELINUX=y`).
- Keep development support enabled (`CONFIG_SECURITY_SELINUX_DEVELOP=y`); in this 4.14 tree that starts SELinux permissive by default.
- Do not disable SELinux with `selinux=0`, and do not enable the runtime-disable option.
- The boot image command line and Android init must not request enforcing mode (for example, `enforcing=1` or an enforcing Android boot property). Verify on-device after boot with `getenforce` and `cat /sys/fs/selinux/enforce`.
- This is a permissive default, not an immutable lock: privileged userspace/policy may still switch enforcement at runtime. Device testing must confirm it stays permissive after Android startup.

## Build safety

The workflow produces a diagnostic kernel build and configuration artifact only. It does not create a boot image, AnyKernel package or flashable ZIP. Do not flash this artifact. It has not been tested on the tablet and is not established as equivalent to the user's working Build33 kernel.

## Next validation required

1. Compare this branch's source commit and generated config with the exact Build33 source/build metadata.
2. Compare the generated config with the currently running device's `/proc/config.gz` (if available) or the saved Build33 config.
3. Build and inspect the artifact before preparing any boot image.
4. Keep the known-good boot image and recovery route. No device changes are part of this branch.
