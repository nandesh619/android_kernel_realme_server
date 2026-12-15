# AERIX Docker Server Kernel — Realme Pad RMP6768

This development branch is based on the known-working `aerix-balanced`
kernel and adds a first-stage kernel configuration for rootful Docker on the
Realme Pad RMP2102 / RMP6768 (MediaTek MT6768), Android 13 and Linux 4.14.311.

- Stable baseline: `aerix-balanced` (keep unchanged as the recovery baseline).
- Docker development: `aerix-docker`.
- Upstream reference: `arrow-13.1`.

## Build and validation

The GitHub Actions workflow is
`.github/workflows/aerix-docker-kernel.yml`. It starts from
`RMP6768_defconfig`, merges the Balanced and Docker config fragments, runs
`olddefconfig`, verifies the final config, and compiles the kernel.

See [DOCKER_KERNEL.md](DOCKER_KERNEL.md) for the requirements, Linux 4.14
runtime constraints, SELinux behavior, and device testing plan.

## Safety

- Rootful Docker is the initial target; `CONFIG_USER_NS` remains disabled.
- SELinux kernel support stays enabled and defaults to enabled. Runtime
  permissive mode is a diagnostic option; boot-time disabling requires an
  explicit boot parameter and reboot.
- Balanced CPU scheduling, schedutil default, HZ=300, thermal protections,
  voltage tables and ZRAM are preserved.
- The workflow uploads raw diagnostic outputs only. The artifact is **not**
  an AnyKernel package, boot image, recovery ZIP, or installer.
- Do not flash the artifact. Verify the installed ROM/firmware, boot image and
  ramdisk layout, boot header, DTB/DTBO, vendor modules, AVB/vbmeta and a
  tested recovery path first. Keep the known-good Balanced boot image.
