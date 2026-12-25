// SPDX-License-Identifier: GPL-2.0-or-later
/*
 * onn 4K Pro (jarvis2, S905X5M): unlock Quick Media Switching on QMS TVs.
 *
 * The device tree ships amhdmitx/vrr_en = 0. aml_media keeps that in a flag
 * which hides all QMS support from the DRM driver and Android. The DRM driver
 * asks drm_hdmitx_get_vrr_cap() every time it reads the TV's modes, so a probe
 * there sets the flag to what the connected TV's EDID says: 1 on a QMS TV, the
 * stock 0 on every other one. Memory only: rmmod or a reboot undoes it.
 */
#include <linux/module.h>
#include <linux/kprobes.h>
#include <linux/platform_device.h>
#include <linux/of.h>

#define HDMI_DEV	"ff000000.amhdmitx"

/* struct hdmitx_dev offsets, same in aml_media g6171dcee9587 and g570709ea67dc */
#define OFF_RX_CAPS	0x1198		/* u32 bitfield parsed from the EDID */
#define OFF_VRR_MAX	0x119c
#define OFF_VRR_MIN	0x11a0
#define OFF_VRR_EN	0x2244		/* u8, from DT vrr_en */
#define RX_QMS		BIT(11)

static int tv_qms = -1;
module_param(tv_qms, int, 0444);
MODULE_PARM_DESC(tv_qms, "connected TV reports QMS (and QMS is unlocked)");

static struct device *dev;
static u8 *hdev;

static void follow_tv(void)
{
	int qms = !!(READ_ONCE(*(u32 *)(hdev + OFF_RX_CAPS)) & RX_QMS);

	WRITE_ONCE(*(hdev + OFF_VRR_EN), qms);
	WRITE_ONCE(tv_qms, qms);
}

static int get_vrr_cap_pre(struct kprobe *p, struct pt_regs *regs)
{
	follow_tv();
	return 0;
}

static struct kprobe kp = {
	.symbol_name = "drm_hdmitx_get_vrr_cap",
	.pre_handler = get_vrr_cap_pre,
};

static int __init onn_qms_init(void)
{
	u32 dt = ~0;
	int ret = -EINVAL;

	dev = bus_find_device_by_name(&platform_bus_type, NULL, HDMI_DEV);
	if (!dev)
		return -ENODEV;
	hdev = dev_get_drvdata(dev);
	if (!hdev || of_property_read_u32(dev->of_node, "vrr_en", &dt) || dt ||
	    READ_ONCE(*(hdev + OFF_VRR_EN)) != 0 ||
	    READ_ONCE(*(u32 *)(hdev + OFF_VRR_MIN)) > 100 ||
	    READ_ONCE(*(u32 *)(hdev + OFF_VRR_MAX)) > 1023) {
		pr_err("onn_qms: driver state not as expected, nothing changed\n");
		goto put;
	}
	ret = register_kprobe(&kp);
	if (ret) {
		pr_err("onn_qms: probe failed (%d), nothing changed\n", ret);
		goto put;
	}
	follow_tv();
	pr_info("onn_qms: loaded, TV QMS: %d\n", tv_qms);
	return 0;
put:
	put_device(dev);
	return ret;
}

static void __exit onn_qms_exit(void)
{
	unregister_kprobe(&kp);
	WRITE_ONCE(*(hdev + OFF_VRR_EN), 0);
	put_device(dev);
	pr_info("onn_qms: unloaded, stock state restored\n");
}

module_init(onn_qms_init);
module_exit(onn_qms_exit);
MODULE_DESCRIPTION("Unlock QMS on the onn 4K Pro for TVs that support it");
MODULE_LICENSE("GPL");
