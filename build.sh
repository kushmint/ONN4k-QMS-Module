#!/usr/bin/env bash
# Builds onn_qms.ko and the Magisk zip. Needs the kernel tree set up in ../onn-dv-fel-port/kernel.
set -euo pipefail
R=$(cd "$(dirname "$0")" && pwd); K=${KERNEL_DIR:-$R/../onn-dv-fel-port/kernel}
B=$(mktemp -d); trap 'rm -rf "$B"' EXIT
cp "$R"/src/kernel/{Kbuild,onn_qms.c} "$B/"
source "$K/tools/env.sh"
"${M[@]}" M="$B" KBUILD_EXTRA_SYMBOLS="$R/src/kernel/device.symvers" modules > "$B/log" 2>&1 || { tail -30 "$B/log"; exit 1; }
! grep -E 'undefined!|error:' "$B/log"
python3 -I "$K/tools/verify_versions.py" "$B/onn_qms.ko" "$R/src/kernel/device.symvers"
llvm-strip --strip-debug -o "$R/module/onn_qms.ko" "$B/onn_qms.ko"
V=$(sed -n 's/^version=//p' "$R/module/module.prop"); mkdir -p "$R/dist"; Z="$R/dist/onn-qms-$V.zip"
rm -f "$Z"; (cd "$R/module" && python3 -m zipfile -c "$Z" *)
sha256sum "$Z"
