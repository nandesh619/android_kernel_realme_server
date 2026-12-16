# AERIX Docker Kernel — Realme Pad RMP6768

This branch is based on the known-working `aerix-balanced` branch and adds a
first-stage kernel configuration for rootful Docker on the Realme Pad
(RMP2102 / RMP6768, MediaTek MT6768), Android 13 and Linux 4.14.311.

## Design rules

- Keep the `aerix-balanced` branch unchanged as the known-good fallback.
- Preserve the existing Android device configuration and Balanced server fragment.
- Target rootful Docker first; user namespaces are enabled for capability and future testing, but rootless Docker is not a current target.
- This source tree exposes mount namespaces through `CONFIG_NAMESPACES`; it
  does not have separate `MOUNT_NS` or `CGROUP_NS` config symbols.
- Keep kernel SELinux support enabled and default-on.
- Do not weaken SELinux, disable thermal protection, alter voltage/frequency
  tables, force a performance governor, change ZRAM, or change HZ/scheduler
  policy.
- Keep the output diagnostic and non-flashable until boot image packaging and
  device-specific boot metadata have been verified.

## Build configuration

The workflow starts from `RMP6768_defconfig`, merges
`aerix_server.fragment` and `aerix_docker.fragment`, runs
`olddefconfig`, and executes `scripts/aerix/verify-docker-config.sh`.

The verifier fails the build if required namespace, cgroup, filesystem,
seccomp, networking/NAT, nftables IPv4, or SELinux options are missing from
the final config. This matters because Kconfig may silently resolve requested
fragment options to disabled when dependencies are unmet.

The nftables additions enable the IPv4 family and the metadata, conntrack,
NAT and masquerade expressions. They improve compatibility with nftables-based
firewall tooling. Docker can also use the existing iptables backend, so these
nftables options are not, by themselves, proof that Docker networking works.

## SELinux mode support

The kernel keeps `CONFIG_SECURITY_SELINUX=y`. Runtime permissive mode remains
a userspace operation (for example, `setenforce 0`) and should only be used
for controlled diagnosis. The fragment enables the kernel's SELinux boot
parameter with a default value of 1, so SELinux remains enabled unless an
explicit boot-time `selinux=0` override is supplied. The dangerous
`CONFIG_SECURITY_SELINUX_DISABLE` runtime-disable feature remains disabled.
A dashboard must distinguish runtime Permissive from boot-time Disabled and
must not silently change either state.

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

## Build artifact safety

GitHub Actions uploads raw kernel build outputs, final config, baseline config,
config diff, device trees where available, and checksums. It does **not** create
an AnyKernel package, boot image, recovery ZIP, or installer.

Do not flash the artifact. Before any device installation, confirm the exact
ROM/firmware revision, boot image and ramdisk layout, boot header version,
DTB/DTBO arrangement, vendor modules, AVB/vbmeta requirements, and a tested
recovery path. Keep a backed-up known-good boot image and the working
AERIX Balanced kernel available.
