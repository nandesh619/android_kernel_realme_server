#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${1:-out/.config}"
ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Missing config: $CONFIG_FILE" >&2
  exit 1
fi
if [[ ! -x scripts/config ]]; then
  echo "Kernel scripts/config helper is missing" >&2
  exit 1
fi

# Container support for rootful Docker and Linux user-namespace support.
enable=(
  CONFIG_NAMESPACES
  CONFIG_UTS_NS
  CONFIG_IPC_NS
  CONFIG_PID_NS
  CONFIG_NET_NS
  CONFIG_MOUNT_NS
  CONFIG_USER_NS
  CONFIG_CGROUP_NS
  CONFIG_CGROUPS
  CONFIG_CGROUP_PIDS
  CONFIG_CGROUP_DEVICE
  CONFIG_CGROUP_CPUACCT
  CONFIG_CGROUP_SCHED
  CONFIG_FAIR_GROUP_SCHED
  CONFIG_CGROUP_FREEZER
  CONFIG_CPUSETS
  CONFIG_MEMCG
  CONFIG_BLK_CGROUP
  CONFIG_BLK_DEV_THROTTLING
  CONFIG_OVERLAY_FS
  CONFIG_EXT4_FS
  CONFIG_FUSE_FS
  CONFIG_TMPFS
  CONFIG_SECCOMP
  CONFIG_SECCOMP_FILTER
  CONFIG_VETH
  CONFIG_BRIDGE
  CONFIG_NETFILTER
  CONFIG_NF_NAT
  CONFIG_IP_NF_IPTABLES
  CONFIG_IP_NF_NAT
  CONFIG_IP_NF_TARGET_MASQUERADE
)

for option in "${enable[@]}"; do
  scripts/config --file "$CONFIG_FILE" --enable "$option" || true
done

# Android ROMs rely on SELinux policy. Keep kernel SELinux support enabled;
# disabling it can break boot/security assumptions and is not needed to fix
# Docker's cgroup/pivot_root errors.
scripts/config --file "$CONFIG_FILE" --enable CONFIG_SECURITY || true
scripts/config --file "$CONFIG_FILE" --enable CONFIG_SECURITY_SELINUX || true

# Server workload profile:
# Retain the MediaTek EAS/schedutil and thermal/power management defaults.
# The performance governor remains compiled in for controlled runtime testing,
# but is not forced as the default (sustained max clocks can overheat the tablet).
scripts/config --file "$CONFIG_FILE" --enable CONFIG_CPU_FREQ_GOV_PERFORMANCE || true
scripts/config --file "$CONFIG_FILE" --enable CONFIG_CPU_FREQ_GOV_SCHEDUTIL || true

echo "Applied Docker/Homedroid + user namespace + sustained-server config fragment"
