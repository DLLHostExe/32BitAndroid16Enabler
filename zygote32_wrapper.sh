#!/system/bin/sh
MODDIR="/data/adb/modules/arm32_enabler"
BB="/data/adb/ksu/bin/busybox"
LOG="/data/local/tmp/zygote32.log"

echo "=== START $(date) ===" >> "$LOG"
env | grep ANDROID_SOCKET >> "$LOG" || true

if [ ! -x "$BB" ]; then
    echo "ERROR: busybox not found or not executable at $BB" >> "$LOG"
    exit 1
fi

if [ ! -x "$MODDIR/zygote32_ns_init.sh" ]; then
    echo "ERROR: zygote32_ns_init.sh missing or not executable" >> "$LOG"
    exit 1
fi

exec "$BB" unshare -m /system/bin/sh "$MODDIR/zygote32_ns_init.sh" >> "$LOG" 2>&1
