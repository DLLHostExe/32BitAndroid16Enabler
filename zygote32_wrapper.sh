#!/system/bin/sh
MODDIR="/data/adb/modules/arm32_enabler"
BB="/data/adb/ksu/bin/busybox"
FLAG="$MODDIR/.enable_logs"
LOG="/data/local/tmp/arm32_enabler.log"

log() {
    [ -f "$FLAG" ] && echo "[wrapper $(date "+%H:%M:%S")] $*" >> "$LOG" || true
}

log "Starting zygote32_wrapper.sh"
if [ ! -x "$BB" ]; then
    log "ERROR: busybox not executable at $BB"
    exit 1
fi

if [ ! -x "$MODDIR/zygote32_ns_init.sh" ]; then
    log "ERROR: zygote32_ns_init.sh not executable"
    exit 1
fi

exec "$BB" unshare -m /system/bin/sh "$MODDIR/zygote32_ns_init.sh"
