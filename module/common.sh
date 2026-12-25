# Shared by the module's scripts.
H=/sys/class/amhdmitx/amhdmitx0
DONE=/data/adb/onn_qms.on		# QMS was turned on once; after that the Android menu decides

# Only the exact driver builds the offsets in onn_qms.ko were checked against.
compatible() {
	case "$(uname -r)" in 5.15.196-android14-11-g3d26c188ef7e-ab14657224) ;; *) return 1;; esac
	case "$(cat /sys/module/aml_media/scmversion 2>/dev/null)" in
		g6171dcee9587|g570709ea67dc) return 0;;
	esac
	return 1
}
qms_env() { strings /dev/block/by-name/env 2>/dev/null | sed -n 's/^qms_en=//p' | head -n 1; }
