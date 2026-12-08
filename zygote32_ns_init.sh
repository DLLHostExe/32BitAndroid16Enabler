#!/system/bin/sh
set -e

MODDIR="/data/adb/modules/arm32_enabler"
STAGE="/dev/arm32_payload"
BB="/data/adb/ksu/bin/busybox"
PRIV="/dev/zygote32_ns"
FLAG="$MODDIR/.enable_logs"
LOG="/data/local/tmp/arm32_enabler.log"

log() {
    [ -f "$FLAG" ] && echo "[ns_init $(date "+%H:%M:%S")] $*" >> "$LOG" || true
}

log "Entered isolated mount namespace"

for d in "$STAGE/art_lib" "$STAGE/art_javalib" "$STAGE/csc_lib" "$STAGE/teth_lib" "$STAGE/teth_javalib" "$STAGE/statsd_lib" "$STAGE/boot32"; do
    if [ ! -d "$d" ]; then
        log "ERROR: missing payload dir $d"
        exit 1
    fi
done

"$BB" mount --make-rprivate /
/data/adb/ksu/bin/busybox mount --make-rslave /data
mkdir -p "$PRIV/art" "$PRIV/csc" "$PRIV/teth" "$PRIV/statsd" "$PRIV/dc"

"$BB" mount --bind /apex/com.android.art "$PRIV/art"
"$BB" mount -t tmpfs tmpfs /apex/com.android.art
ln -s "$PRIV/art/bin" /apex/com.android.art/bin
ln -s "$PRIV/art/etc" /apex/com.android.art/etc
ln -s "$PRIV/art/lib64" /apex/com.android.art/lib64
mkdir -p /apex/com.android.art/lib /apex/com.android.art/javalib
"$BB" mount --bind "$STAGE/art_lib" /apex/com.android.art/lib
"$BB" mount --bind "$STAGE/art_javalib" /apex/com.android.art/javalib
log "Mounted isolated ART APEX"

"$BB" mount --bind /apex/com.android.conscrypt "$PRIV/csc"
"$BB" mount -t tmpfs tmpfs /apex/com.android.conscrypt
ln -s "$PRIV/csc/etc" /apex/com.android.conscrypt/etc
ln -s "$PRIV/csc/lib64" /apex/com.android.conscrypt/lib64
mkdir -p /apex/com.android.conscrypt/lib /apex/com.android.conscrypt/javalib
"$BB" mount --bind "$STAGE/csc_lib" /apex/com.android.conscrypt/lib
for f in "$PRIV/csc/javalib/"*; do [ -e "$f" ] && ln -s "$f" "/apex/com.android.conscrypt/javalib/$("$BB" basename "$f")"; done
[ -s "$STAGE/csc_lib/conscrypt.jar" ] && ln -sf "$STAGE/csc_lib/conscrypt.jar" /apex/com.android.conscrypt/javalib/conscrypt.jar
log "Mounted isolated Conscrypt APEX"

"$BB" mount --bind /apex/com.android.tethering "$PRIV/teth"
"$BB" mount -t tmpfs tmpfs /apex/com.android.tethering
ln -s "$PRIV/teth/etc" /apex/com.android.tethering/etc
ln -s "$PRIV/teth/lib64" /apex/com.android.tethering/lib64
mkdir -p /apex/com.android.tethering/lib /apex/com.android.tethering/javalib
"$BB" mount --bind "$STAGE/teth_lib" /apex/com.android.tethering/lib
for f in "$PRIV/teth/javalib/"*; do [ -e "$f" ] && ln -s "$f" "/apex/com.android.tethering/javalib/$("$BB" basename "$f")"; done
for f in "$STAGE/teth_javalib/"*.jar; do [ -s "$f" ] && ln -sf "$f" "/apex/com.android.tethering/javalib/$("$BB" basename "$f")"; done
log "Mounted isolated Tethering APEX"

"$BB" mount --bind /apex/com.android.os.statsd "$PRIV/statsd"
"$BB" mount -t tmpfs tmpfs /apex/com.android.os.statsd
ln -s "$PRIV/statsd/etc" /apex/com.android.os.statsd/etc
ln -s "$PRIV/statsd/lib64" /apex/com.android.os.statsd/lib64
ln -s "$PRIV/statsd/javalib" /apex/com.android.os.statsd/javalib
mkdir -p /apex/com.android.os.statsd/lib
"$BB" mount --bind "$STAGE/statsd_lib" /apex/com.android.os.statsd/lib
log "Mounted isolated Statsd APEX"

"$BB" mount --bind /data/misc/apexdata/com.android.art/dalvik-cache "$PRIV/dc"
"$BB" mount -t tmpfs tmpfs /data/misc/apexdata/com.android.art/dalvik-cache
[ -d "$PRIV/dc/arm64" ] && ln -s "$PRIV/dc/arm64" /data/misc/apexdata/com.android.art/dalvik-cache/arm64
mkdir -p /data/misc/apexdata/com.android.art/dalvik-cache/arm
"$BB" mount --bind "$STAGE/boot32" /data/misc/apexdata/com.android.art/dalvik-cache/arm

if [ -d /system/framework/arm ]; then
    "$BB" mount --bind "$STAGE/boot32" /system/framework/arm
fi
log "Mounted 32-bit boot image"

"$BB" mount -t tmpfs tmpfs /sys/kernel/tracing 2>/dev/null || true
"$BB" mount -t tmpfs tmpfs /sys/kernel/debug/tracing 2>/dev/null || true

log "Executing /system/bin/app_process32 (fds redirected to /dev/null)"
cd / && exec /system/bin/app_process32 -Xzygote /system/bin --zygote --socket-name=zygote_secondary --enable-lazy-preload >/dev/null 2>&1
