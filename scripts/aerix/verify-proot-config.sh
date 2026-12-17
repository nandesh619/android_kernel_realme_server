#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${1:-out/.config}"
if [[ ! -r "$CONFIG_FILE" ]]; then
  echo "ERROR: kernel config not found: $CONFIG_FILE" >&2
  exit 2
fi

require_y() {
  local symbol="$1"
  grep -qx "CONFIG_${symbol}=y" "$CONFIG_FILE" || {
    echo "MISSING: CONFIG_${symbol}=y" >&2
    exit 1
  }
  echo "OK: CONFIG_${symbol}=y"
}

require_not_y() {
  local symbol="$1"
  if grep -qx "CONFIG_${symbol}=y" "$CONFIG_FILE"; then
    echo "ERROR: Docker-oriented CONFIG_${symbol} must remain disabled" >&2
    exit 1
  fi
  echo "OK: CONFIG_${symbol} is not enabled"
}

# Core device/server compatibility and Proot-adjacent filesystem support.
for symbol in EXT4_FS FUSE_FS OVERLAY_FS TMPFS ZRAM ZSMALLOC PSI               SECCOMP SECCOMP_FILTER SECURITY SECURITY_SELINUX               NAMESPACES UTS_NS PID_NS NET_NS; do
  require_y "$symbol"
done

# Preserve the balanced profile's validated runtime policy.
require_y DETECT_HUNG_TASK
require_y DEFAULT_CUBIC
grep -qx 'CONFIG_HZ=300' "$CONFIG_FILE"
grep -qx 'CONFIG_CPU_FREQ_DEFAULT_GOV_SCHEDUTIL=y' "$CONFIG_FILE"
grep -qx 'CONFIG_SECURITY_SELINUX_BOOTPARAM_VALUE=1' "$CONFIG_FILE"

# These options are not needed by Homedroid's Proot workload.
for symbol in USER_NS CGROUP_PIDS CGROUP_DEVICE BLK_CGROUP; do
  require_not_y "$symbol"
done

# SELinux runtime-disable support must not be compiled in.
require_not_y SECURITY_SELINUX_DISABLE

echo "AERIX Proot-first configuration verification PASSED."
