. "$MODPATH/common.sh"
ui_print "- onn 4K Pro Quick Media Switching (beta)"
compatible || abort "! This firmware is not supported yet: $(getprop ro.build.version.incremental)"
if [ "$(grep -a '^qms:' $H/vrr_cap | sed 's/.*: *//')" = 1 ]; then
	ui_print "- Your TV supports QMS. Reboot, then play something."
else
	ui_print "! The connected TV does not support QMS, so this"
	ui_print "! module will do nothing. If a receiver is in between,"
	ui_print "! try plugging the box straight into the TV."
fi
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in post-fs-data service uninstall; do set_perm "$MODPATH/$f.sh" 0 0 0755; done
