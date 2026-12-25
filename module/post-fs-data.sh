#!/system/bin/sh
# Load before the display service starts, so it sees QMS support from the start.
MODDIR=${0%/*}
. "$MODDIR/common.sh"
LOG=$MODDIR/qms.log
echo "boot $(date '+%F %T')" > "$LOG"

if ! compatible; then
	echo "not loaded: unknown firmware ($(uname -r), $(cat /sys/module/aml_media/scmversion 2>/dev/null))" >> "$LOG"
	exit 0
fi
# service.sh clears the counter once Android is up. Two failed boots in a row: stay out of the way.
n=$(cat "$MODDIR/tries" 2>/dev/null); n=${n:-0}
if [ "$n" -ge 2 ]; then
	echo "not loaded: the last $n boots did not finish. Reinstall to try again." >> "$LOG"
	exit 0
fi
echo $((n + 1)) > "$MODDIR/tries"; sync
insmod "$MODDIR/onn_qms.ko" >> "$LOG" 2>&1 && echo "loaded at $(cut -d' ' -f1 /proc/uptime)s" >> "$LOG"
