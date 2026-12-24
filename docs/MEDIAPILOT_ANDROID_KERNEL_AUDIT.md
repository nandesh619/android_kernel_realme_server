# MediaPilot Android kernel configuration audit

Target: Realme Pad RMP6768 / MT6768, Android 13, downstream Linux 4.14.311.

## Baseline and scope

Use the existing `RMP6768_defconfig` from the `arrow-13.1` source line as the
starting point. This is the Android kernel baseline, not the Linux-only AERIX
rootfs build. The known-good Android configuration must remain the authority
for vendor drivers, device tree, power management, SELinux and boot compatibility.

The earlier `aerix-server.config` fragment was designed for rootful
container/proot experiments. MediaPilot is now a native Android application
using Android services, Ktor, libtorrent, SAF and direct media streaming. It
does not require Docker or Linux container isolation.

## Verified baseline findings

The current `RMP6768_defconfig` already enables:

- PSI, taskstats and task I/O accounting.
- MEMCG, ZRAM and ZSMALLOC.
- CPU frequency statistics and time accounting.
- FUSE, EXT4, F2FS, exFAT and tmpfs.
- MediaTek USB host/OTG, USB storage, USB networking and RTL8152.
- CUBIC TCP congestion control.
- Seccomp, seccomp filters and SELinux.
- PID, UTS and network namespaces.
- OverlayFS.

The baseline has USER_NS, CGROUP_PIDS, CGROUP_DEVICE and BLK_CGROUP disabled.
SYSVIPC and POSIX_MQUEUE are disabled; IPC_NS is not present in the generated
baseline. These are not required by the MediaPilot Android app.

## Configuration policy

Apply `configs/mediapilot-android.config` on top of the stock defconfig.
It pins the options MediaPilot relies on for observability, memory accounting,
SAF/removable storage, USB HDD/Ethernet, networking and Android security.

Do not merge `aerix-server.config` into this Android build. In particular,
do not enable USER_NS, CGROUP_PIDS, CGROUP_DEVICE, BLK_CGROUP, SYSVIPC,
POSIX_MQUEUE or IPC_NS merely to satisfy container checks.

Do not disable OverlayFS, FUSE, Android namespaces, MEMCG, ZRAM, vendor
networking, USB host, power-management, thermal or SELinux options simply
because MediaPilot itself does not call them. Android/vendor components may
depend on them.

## Explicitly out of scope

No scheduler/governor changes, CPU frequency limits, thermal policy changes,
zRAM sizing changes, memory-reclaim tuning, TCP buffer tuning, driver removal,
or SELinux weakening in this pass. These require measurements on the actual
tablet and regression testing.

## Validation gates

1. Run the kernel's `olddefconfig` after merging the fragment.
2. Verify every pinned option survives Kconfig resolution.
3. Verify the container-only options remain disabled where the baseline
   supports those symbols.
4. Build Image.gz and device trees with the exact known-good compiler/source.
5. Compare the final .config against the baseline and review every changed line.
6. Keep the artifact separate from Build33. Do not flash or fastboot-boot it
   until source identity, boot image packaging, DTB/DTBO selection, backup and
   recovery have been independently verified.

A successful compile is not proof of boot compatibility or improved MediaPilot
performance. Device-level benchmarks decide whether any further tuning is
worthwhile.
