#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/common.sh"
until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
sleep 10
TV=/sys/module/onn_qms/parameters/tv_qms
[ -f $TV ] || exit 0
rm -f "$MODDIR/tries"

# Turn QMS on the first time a TV that supports it is connected. Android saves the setting, so this
# is only done once and switching it off in the menu sticks.
while [ ! -f $DONE ]; do
	if [ "$(cat $TV)" = 1 ]; then
		[ "$(qms_env)" = 1 ] || { meson_display_client --disable-qms false; sleep 3; }
		[ "$(qms_env)" = 1 ] && touch $DONE && echo "QMS turned on" >> "$MODDIR/qms.log" && break
	fi
	sleep 20
done
