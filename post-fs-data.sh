#!/system/bin/sh
MODDIR=${0%/*}
BB="/data/adb/ksu/bin/busybox"
STAGE="/dev/arm32_payload"
MARKER="$MODDIR/.boot_in_progress"
FLAG="$MODDIR/.enable_logs"
LOG="/data/local/tmp/arm32_enabler.log"

log() {
    [ -f "$FLAG" ] && echo "[post-fs-data $(date "+%H:%M:%S")] $*" >> "$LOG" || true
}

if [ -f "$FLAG" ]; then
    echo "=== BOOT $(date) ===" > "$LOG"
fi

chmod 755 "$MODDIR/zygote32_wrapper.sh" "$MODDIR/zygote32_ns_init.sh" "$MODDIR/action.sh" 2>/dev/null || true
touch "$MARKER"
log "Boot marker created, permissions set"

# Watchdog: если за 90 сек система не загрузилась и zygote32 не жив — отключаем модуль
(
    i=0
    while [ "$i" -lt 30 ]; do
        sleep 3
        BOOT=$(getprop sys.boot_completed)
        Z32=$(ps -ef 2>/dev/null | grep -E "zygote$" | grep -v grep)
        if [ "$BOOT" = "1" ] && [ -n "$Z32" ]; then
            rm -f "$MARKER"
            log "Watchdog: boot OK, zygote32 alive (removed marker)"
            exit 0
        fi
        i=$((i + 1))
    done

    if [ -f "$MARKER" ]; then
        log "Watchdog: TIMEOUT (90s)! Disabling module and rebooting..."
        touch "$MODDIR/disable"
        rm -f "$MARKER"
        rm -rf /data/system/install_sessions* /data/rollback/* /data/rollback-history/* /data/rollback-observer/* 2>/dev/null || true
        resetprop -n persist.sys.rescue_level 0 2>/dev/null || true
        reboot
    fi
) &

resetprop -n ro.zygote zygote64_32
resetprop -n ro.product.cpu.abilist arm64-v8a,armeabi-v7a,armeabi
resetprop -n ro.product.cpu.abilist32 armeabi-v7a,armeabi
resetprop -n ro.product.cpu.abilist64 arm64-v8a
resetprop -n ro.system.product.cpu.abilist arm64-v8a,armeabi-v7a,armeabi
resetprop -n ro.system.product.cpu.abilist32 armeabi-v7a,armeabi
resetprop -n ro.system.product.cpu.abilist64 arm64-v8a
resetprop -n ro.vendor.product.cpu.abilist arm64-v8a,armeabi-v7a,armeabi
resetprop -n ro.vendor.product.cpu.abilist32 armeabi-v7a,armeabi
log "ABI properties applied (ro.zygote=$(getprop ro.zygote))"

rm -rf "$STAGE"
mkdir -p "$STAGE"
"$BB" cp -a "$MODDIR/payload/." "$STAGE/"
chmod -R 755 "$STAGE"
chcon -R u:object_r:system_file:s0 "$STAGE" 2>/dev/null || true
log "Payload staged to $STAGE"
