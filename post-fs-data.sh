#!/system/bin/sh
MODDIR=${0%/*}
BB="/data/adb/ksu/bin/busybox"
STAGE="/dev/pixel7_32bit_payload"

resetprop -n ro.zygote zygote64_32
resetprop -n ro.product.cpu.abilist arm64-v8a,armeabi-v7a,armeabi
resetprop -n ro.product.cpu.abilist32 armeabi-v7a,armeabi
resetprop -n ro.product.cpu.abilist64 arm64-v8a
resetprop -n ro.system.product.cpu.abilist arm64-v8a,armeabi-v7a,armeabi
resetprop -n ro.system.product.cpu.abilist32 armeabi-v7a,armeabi
resetprop -n ro.system.product.cpu.abilist64 arm64-v8a
resetprop -n ro.vendor.product.cpu.abilist arm64-v8a,armeabi-v7a,armeabi
resetprop -n ro.vendor.product.cpu.abilist32 armeabi-v7a,armeabi

rm -rf "$STAGE"
mkdir -p "$STAGE"
"$BB" cp -a "$MODDIR/payload/." "$STAGE/"
chmod -R 755 "$STAGE"
chcon -R u:object_r:system_file:s0 "$STAGE" 2>/dev/null || true
