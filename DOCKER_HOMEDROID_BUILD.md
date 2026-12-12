# RMP6768 Docker + Homedroid kernel experiment

Target: Realme Pad LTE RMP2102 / Wi-Fi RMP2103, ArrowOS 13.1 kernel source.

## What this branch does

- Starts from the repository's existing `RMP6768_defconfig`.
- Applies a small Docker-oriented config fragment while retaining device settings.
- Uses the Clang r437112 and GCC 4.9 toolchains referenced by this repository's existing `build.sh`.
- Builds the kernel on GitHub Actions and uploads raw build outputs for inspection.

## Safety boundaries

- This workflow does **not** create an AnyKernel package, boot image, recovery ZIP, or installer.
- It does **not** flash or modify a device.
- It does **not** change the original `arrow-13.1` branch.
- `CONFIG_USER_NS` is deliberately left disabled: the initial target is rootful Docker.
- SELinux support and enforcing policy are not removed or changed by this kernel config fragment.
- Kernel config options can be silently disabled by `olddefconfig` when dependencies are unmet. Always inspect the final `final.config` artifact.

## Run

Open the repository's Actions tab, select **RMP6768 Docker-Homedroid Kernel**, then choose **Run workflow** on branch `docker-homedroid`.

Artifacts are diagnostic kernel outputs only. Do not flash them. Before packaging or testing on-device, verify the exact boot image layout, DTB/DTBO arrangement, vendor modules, boot header version, and recovery path against the currently installed ROM and a backed-up stock boot image.

## Known source/build-script discrepancy

The repository's `build.config.RMP6768` mentions Clang r487747, while its checked-in `build.sh` clones Clang r437112. This workflow follows the checked-in `build.sh` toolchain for the first reproducible build. A later comparison can test r487747 separately; do not mix toolchains in one build.
