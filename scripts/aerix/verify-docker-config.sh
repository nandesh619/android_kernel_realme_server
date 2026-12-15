#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${1:-out/.config}"
if [[ ! -r "$CONFIG_FILE" ]]; then
  echo "ERROR: kernel config not found: $CONFIG_FILE" >&2
  exit 2
fi

failed=0
require_y() {
  local symbol="$1"
  if ! grep -qx "CONFIG_${symbol}=y" "$CONFIG_FILE"; then
    echo "MISSING: CONFIG_${symbol}=y"
    failed=1
  else
    echo "OK: CONFIG_${symbol}=y"
  fi
}

require_value() {
  local symbol="$1"
  local value="$2"
  if ! grep -qx "CONFIG_${symbol}=${value}" "$CONFIG_FILE"; then
    echo "MISSING: CONFIG_${symbol}=${value}"
    failed=1
  else
    echo "OK: CONFIG_${symbol}=${value}"
  fi
}

required=(
  NAMESPACES UTS_NS IPC_NS PID_NS NET_NS
  SYSVIPC POSIX_MQUEUE
  CGROUPS CGROUP_PIDS CGROUP_DEVICE CGROUP_CPUACCT CGROUP_SCHED
  FAIR_GROUP_SCHED CFS_BANDWIDTH CGROUP_FREEZER CPUSETS MEMCG
  BLK_CGROUP BLK_DEV_THROTTLING
  OVERLAY_FS EXT4_FS FUSE_FS TMPFS DEVTMPFS
  SECCOMP SECCOMP_FILTER
  VETH BRIDGE BRIDGE_NETFILTER NETFILTER NF_CONNTRACK NF_NAT
  NETFILTER_XTABLES NETFILTER_XT_NAT
  NETFILTER_XT_MATCH_ADDRTYPE NETFILTER_XT_MATCH_CONNTRACK
  NETFILTER_XT_MATCH_COMMENT NETFILTER_XT_TARGET_REDIRECT
  IP_NF_IPTABLES IP_NF_FILTER IP_NF_NAT IP_NF_TARGET_MASQUERADE
  SECURITY SECURITY_SELINUX SECURITY_SELINUX_BOOTPARAM
)
for symbol in "${required[@]}"; do
  require_y "$symbol"
done

# Preserve the known-good AERIX Balanced runtime profile.
require_value HZ 300
require_y CPU_FREQ_DEFAULT_GOV_SCHEDUTIL
require_y DEFAULT_CUBIC
require_y DETECT_HUNG_TASK
require_value SECURITY_SELINUX_BOOTPARAM_VALUE 1

if grep -qx 'CONFIG_USER_NS=y' "$CONFIG_FILE"; then
  echo "ERROR: USER_NS unexpectedly enabled; initial target is rootful Docker."
  failed=1
elif grep -qx '# CONFIG_USER_NS is not set' "$CONFIG_FILE"; then
  echo "OK: USER_NS remains disabled for the rootful first-stage test."
else
  echo "ERROR: USER_NS has an unexpected final state."
  failed=1
fi

if grep -qx 'CONFIG_SECURITY_SELINUX_DISABLE=y' "$CONFIG_FILE"; then
  echo "ERROR: runtime SELinux disable support must remain disabled."
  failed=1
else
  echo "OK: runtime SELinux disable feature remains disabled."
fi

if grep -qx 'CONFIG_BOOTPARAM_HUNG_TASK_PANIC=y' "$CONFIG_FILE"; then
  echo "ERROR: hung-task panic must remain disabled."
  failed=1
else
  echo "OK: hung-task panic is not enabled."
fi

if [[ "$failed" -ne 0 ]]; then
  echo "Docker kernel configuration verification FAILED." >&2
  exit 1
fi

echo "Docker kernel configuration verification PASSED."
