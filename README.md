# onn 4K Pro: Quick Media Switching (beta)

### ⬇️ [Download onn-qms-v0.2-beta.zip](https://github.com/kushmint/ONN4k-QMS-Module/releases/download/v0.2-beta/onn-qms-v0.2-beta.zip)

Magisk module for the onn 4K Pro (2026, `jarvis2`, Android TV 14). It turns on **Quick Media Switching
(QMS)**, so the screen doesn't go black when a movie starts and the box changes from 60 Hz to 24 Hz.

**Your TV has to support QMS.** The module checks what the TV reports over HDMI. If it supports QMS, the
module turns it on. If not, the module does nothing.

> **Beta:** the box side works, but it hasn't been confirmed on a TV with QMS yet. If you have one, please
> [tell us how it went](../../issues).

## Install

1. In Magisk, open Modules > *Install from storage* and pick the zip. The installer says whether your TV
   supports QMS.
2. Restart the box and wait about a minute.
3. Play a 24 fps movie, with **Match content frame rate** turned on in Display & Sound.

If the screen no longer goes black when the movie starts, QMS is working. There is nothing to set up.

## It says my TV doesn't support QMS

- QMS is a separate HDMI 2.1 feature. Many TVs with VRR and 4K 120 Hz don't have it.
- A receiver or soundbar in between can hide it. Try the box straight into the TV.
- Look for an HDMI 2.1 or "enhanced" setting for that input on the TV.

The module never forces QMS. On a TV without it, forcing it gave a black screen.

## Turn it off or remove it

- To turn QMS off, use **Quick media switching** in Display & Sound > Dynamic range & Color format. The switch
  only shows on a TV that supports QMS, and the module won't turn it back on.
- To remove the module, remove it in Magisk and restart.

If two restarts in a row don't finish, the module stops loading by itself.

## Tell us how it went

Open an [issue](../../issues) with your TV model, whether a receiver is in between, the app you played, and
whether the screen still went black.

## Supported firmware

| Box | Build | Tested |
|---|---|---|
| Canada (`jarvis2_row`) | 15016191 | Yes, on TVs without QMS |
| US (`jarvis2`) | 15640252 | Not yet; same driver layout |

It won't install on other builds, because it depends on the exact HDMI driver.

## How it works

The firmware has complete QMS support, but it is switched off: the device tree sets `amhdmitx/vrr_en = 0`, so
the HDMI driver tells Android that no TV supports QMS, and Android hides its own menu switch.

`onn_qms.ko` loads before the display service starts. Each time the driver is asked what the TV can do, it sets
that flag to match the QMS bit in the TV's EDID. `service.sh` then turns on Android's own QMS setting the first
time a QMS TV is connected. The box keeps sending a 60 Hz signal format and changes only the blanking between
frames, so the HDMI link never drops.

The driver change is in memory only. Nothing is written to the system partitions. Android saves the on/off
setting in the box's boot settings (`qms_en`).

## Build

`./build.sh` builds the kernel module and the zip. It needs an Android common kernel tree
(`android14-5.15`) set up for this box; point `KERNEL_DIR` at it.

## License

GPL-2.0-or-later, see [LICENSE](LICENSE).
