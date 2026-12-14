#!/system/bin/sh
# Conservative AERIX boot helper. No CPU unlock/overclock, governor/frequency/voltage
# changes, thermal changes, ZRAM reset, OOM adjustment, permanent wakelock or global
# USB autosuspend changes. Optional config: /data/adb/aerix/server.conf
CONF=/data/adb/aerix/server.conf
LOG=/data/local/tmp/aerix-server.log
PIDF=/data/local/tmp/aerix-server.pid
FAILDIR=/data/local/tmp/aerix-fail
CHECK_INTERVAL=60
WATCH_PORTS="8989:sonarr 7878:radarr 9696:prowlarr 8080:qbittorrent 8096:jellyfin 5055:seerr"
[ -f "$CONF" ] && . "$CONF"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }
trim_log() { sz=$(stat -c %s "$LOG" 2>/dev/null || echo 0); if [ "$sz" -gt 200000 ]; then tail -n 300 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"; fi; }
if [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF" 2>/dev/null)" 2>/dev/null; then exit 0; fi
echo $$ > "$PIDF"
trap 'rm -f "$PIDF"' EXIT
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 5; done
sleep 20
log "AERIX monitor started; no CPU, thermal, voltage, ZRAM or global USB power settings changed."
port_listening() { hex=$(printf '%04X' "$1"); grep -qiE ":$hex [0-9A-F]+:[0-9A-F]+ 0A " /proc/net/tcp /proc/net/tcp6 2>/dev/null; }
watchdog() {
  mkdir -p "$FAILDIR"
  for entry in $WATCH_PORTS; do
    port=${entry%%:*}; name=${entry##*:}; f="$FAILDIR/$name"
    n=$(cat "$f" 2>/dev/null || echo 0); case "$n" in ''|*[!0-9]*) n=0;; esac
    if port_listening "$port"; then [ "$n" -gt 0 ] && log "$name ($port) listening again"; echo 0 > "$f"
    else
      n=$((n + 1)); echo "$n" > "$f"
      if [ "$n" -eq 3 ]; then
        log "$name ($port) failed 3 checks"
        upper=$(echo "$name" | tr 'a-z' 'A-Z')
        eval "cmd=\${RESTART_$upper}"
        if [ -n "$cmd" ]; then log "Running configured restart for $name"; sh -c "$cmd" >> "$LOG" 2>&1 & fi
      fi
    fi
  done
}
log "Memory: $(grep -E 'MemAvailable|SwapTotal|SwapFree' /proc/meminfo | tr '\n' ' ')"
i=0
while true; do watchdog; i=$((i + 1)); [ $((i % 10)) -eq 0 ] && trim_log; sleep "$CHECK_INTERVAL"; done
