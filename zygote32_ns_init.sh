#!/system/bin/sh
set -e

STAGE="/dev/pixel7_32bit_payload"
BB="/data/adb/ksu/bin/busybox"
PRIV="/dev/zygote32_ns"

for d in "$STAGE/art_lib" "$STAGE/art_javalib" "$STAGE/csc_lib" "$STAGE/teth_lib" "$STAGE/teth_javalib" "$STAGE/statsd_lib" "$STAGE/boot32"; do
    [ -d "$d" ] || exit 1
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

"$BB" mount --bind /apex/com.android.conscrypt "$PRIV/csc"
"$BB" mount -t tmpfs tmpfs /apex/com.android.conscrypt
ln -s "$PRIV/csc/etc" /apex/com.android.conscrypt/etc
ln -s "$PRIV/csc/lib64" /apex/com.android.conscrypt/lib64
mkdir -p /apex/com.android.conscrypt/lib /apex/com.android.conscrypt/javalib
"$BB" mount --bind "$STAGE/csc_lib" /apex/com.android.conscrypt/lib
for f in "$PRIV/csc/javalib/"*; do [ -e "$f" ] && ln -s "$f" "/apex/com.android.conscrypt/javalib/$("$BB" basename "$f")"; done
[ -s "$STAGE/csc_lib/conscrypt.jar" ] && ln -sf "$STAGE/csc_lib/conscrypt.jar" /apex/com.android.conscrypt/javalib/conscrypt.jar

"$BB" mount --bind /apex/com.android.tethering "$PRIV/teth"
"$BB" mount -t tmpfs tmpfs /apex/com.android.tethering
ln -s "$PRIV/teth/etc" /apex/com.android.tethering/etc
ln -s "$PRIV/teth/lib64" /apex/com.android.tethering/lib64
mkdir -p /apex/com.android.tethering/lib /apex/com.android.tethering/javalib
"$BB" mount --bind "$STAGE/teth_lib" /apex/com.android.tethering/lib
for f in "$PRIV/teth/javalib/"*; do [ -e "$f" ] && ln -s "$f" "/apex/com.android.tethering/javalib/$("$BB" basename "$f")"; done
for f in "$STAGE/teth_javalib/"*.jar; do [ -s "$f" ] && ln -sf "$f" "/apex/com.android.tethering/javalib/$("$BB" basename "$f")"; done

"$BB" mount --bind /apex/com.android.os.statsd "$PRIV/statsd"
"$BB" mount -t tmpfs tmpfs /apex/com.android.os.statsd
ln -s "$PRIV/statsd/etc" /apex/com.android.os.statsd/etc
ln -s "$PRIV/statsd/lib64" /apex/com.android.os.statsd/lib64
ln -s "$PRIV/statsd/javalib" /apex/com.android.os.statsd/javalib
mkdir -p /apex/com.android.os.statsd/lib
"$BB" mount --bind "$STAGE/statsd_lib" /apex/com.android.os.statsd/lib

"$BB" mount --bind /data/misc/apexdata/com.android.art/dalvik-cache "$PRIV/dc"
"$BB" mount -t tmpfs tmpfs /data/misc/apexdata/com.android.art/dalvik-cache
[ -d "$PRIV/dc/arm64" ] && ln -s "$PRIV/dc/arm64" /data/misc/apexdata/com.android.art/dalvik-cache/arm64
mkdir -p /data/misc/apexdata/com.android.art/dalvik-cache/arm
"$BB" mount --bind "$STAGE/boot32" /data/misc/apexdata/com.android.art/dalvik-cache/arm

if [ -d /system/framework/arm ]; then
    "$BB" mount --bind "$STAGE/boot32" /system/framework/arm
fi

"$BB" mount -t tmpfs tmpfs /sys/kernel/tracing 2>/dev/null || true
"$BB" mount -t tmpfs tmpfs /sys/kernel/debug/tracing 2>/dev/null || true

cd / && exec /system/bin/app_process32 -Xzygote /system/bin --zygote --socket-name=zygote_secondary --enable-lazy-preload >/dev/null 2>&1
