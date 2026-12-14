# AERIX Balanced Server additions — Realme Pad RMP6768

This is the single active AERIX kernel development branch. The untouched upstream reference remains `arrow-13.1`.

## CPU policy

CPU unlocking is not required. AERIX does not unlock hidden cores, overclock, undervolt, alter voltage tables, force a performance governor, or disable thermal throttling. Stock CPU frequency tables, thermal protections, schedutil, PREEMPT, scheduler policy and the 300 Hz tick remain intact.

## Kernel fragment

The fragment makes BBR available while retaining Cubic as default, enables hung-task detection without panic/reboot, adds optional USB Ethernet drivers, and disables selected debug bookkeeping. It does not change ZRAM, HZ, CPU frequencies, voltage, thermal limits or scheduler policy.

## Magisk service helper

Install only after reviewing and testing on the device:

```sh
adb push service.d/aerix-server.sh /data/local/tmp/
adb shell su -c "mkdir -p /data/adb/service.d && cp /data/local/tmp/aerix-server.sh /data/adb/service.d/ && chmod 755 /data/adb/service.d/aerix-server.sh"
```

Optional overrides: `/data/adb/aerix/server.conf`. The script monitors configured service ports and logs memory availability. It does not reconfigure ZRAM, change CPU policy, alter OOM scores, hold a permanent wakelock, change global phantom-process limits, or disable USB autosuspend globally.

Log: `/data/local/tmp/aerix-server.log`.

## Build

`.github/workflows/aerix-server-kernel.yml` runs on `aerix-balanced`. Its artifact contains kernel build outputs only and is **not a flashable boot image**.

## Still required

Confirm firmware revision, boot image/ramdisk, boot header, DTB/DTBO and AVB/vbmeta requirements. Test with a recovery path and retain the known-good boot image.
