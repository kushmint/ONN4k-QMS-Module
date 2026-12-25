#!/system/bin/sh
# Put the saved Android setting back to its stock value once the display service is up.
rm -f /data/adb/onn_qms.on
(
	until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
	sleep 10
	strings /dev/block/by-name/env | grep -q '^qms_en=1' && meson_display_client --disable-qms true
) &
