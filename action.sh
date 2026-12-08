#!/system/bin/sh
MODDIR=${0%/*}
FLAG="$MODDIR/.enable_logs"
LOG="/data/local/tmp/arm32_enabler.log"

if [ -f "$FLAG" ]; then
    rm -f "$FLAG" "$LOG"
    echo "[*] Debug logging: DISABLED"
    echo "[*] Log file removed."
else
    touch "$FLAG"
    echo "[*] Debug logging: ENABLED"
    echo "[*] Logs will be written to: $LOG"
    echo "[*] Reboot or restart zygote_secondary to capture logs."
fi
