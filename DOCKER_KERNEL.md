# AERIX Docker Kernel — Realme Pad RMP6768

This branch is based on the known-working `aerix-balanced` branch and adds a
first-stage kernel configuration for rootful Docker on the Realme Pad
(RMP2102 / RMP6768, MediaTek MT6768), Android 13 and Linux 4.14.311.

## Design rules

- Keep the `aerix-balanced` branch unchanged as the known-good fallback.
- Preserve the existing Android device configuration and Balanced server fragment.
- Target rootful Docker first; `CONFIG_USER_NS` intentionally remains disabled.
- Keep kernel SELinux support enabled. Enforcing remains the expected default.
- Do not weaken SELinux, disable thermal protection, alter voltage/frequency
  tables, force a performance governor, change ZRAM, or change HZ/scheduler policy.
- Keep the output diagnostic and non-flashable until boot image packaging and
  device-specific boot metadata have been verified.

## Build configuration

The workflow starts from `RMP6768_defconfig`, merges
`aerix_server.fragment` and `aerix_docker.fragment`, runs
`olddefconfig`, and executes `scripts/aerix/verify-docker-config.sh`.

The verifier fails the build if required namespace, cgroup, filesystem,
seccomp, networking/NAT, or SELinux options are missing from the final config.
This matters because Kconfig may silently resolve requested fragment options
to disabled when dependencies are unmet.

## Important Linux 4.14 runtime constraints

A successful kernel build is not proof that Docker will run on Android.
The on-device test must separately validate:

1. Android boot and device functions.
2. Existing cgroup mounts and the controllers exposed by Android init.
3. Mount namespace and OverlayFS behavior in the chroot.
4. iptables, bridge, veth and NAT behavior.
5. The selected Docker Engine/containerd/runc versions against this older kernel.
6. SELinux denials while remaining enforcing.

The first runtime target is rootful Docker with cgroup v1. Do not assume cgroup
v2, rootless Docker, or modern eBPF device filtering is available.

## SELinux

The kernel retains `CONFIG_SECURITY_SELINUX=y`. Permissive mode may be used
temporarily for controlled diagnosis only if the device policy permits it;
the default test should remain enforcing. Fully disabling SELinux is not a
normal Docker workaround and is not part of this kernel fragment.

## Build artifact safety

GitHub Actions uploads raw kernel build outputs, final config, baseline config,
config diff, device trees where available, and checksums. It does **not** create
an AnyKernel package, boot image, recovery ZIP, or installer.

Do not flash the artifact. Before any device installation, confirm the exact
ROM/firmware revision, boot image and ramdisk layout, boot header version,
DTB/DTBO arrangement, vendor modules, AVB/vbmeta requirements, and a tested
recovery path. Keep a backed-up known-good boot image and the working
AERIX Balanced kernel available.
