#!/bin/bash
# Root part of the Scarlett guard: install the udev rule and apply it to the
# Scarlett now (change event only on that one device: no reset, no hub touch).
set -euo pipefail
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
[[ $EUID -eq 0 ]] || { echo "run as root: sudo $0" >&2; exit 1; }

install -m644 "$DIR/udev/70-scarlett-guard.rules" /etc/udev/rules.d/70-scarlett-guard.rules
udevadm control --reload
udevadm trigger --action=change --subsystem-match=usb \
    --attr-match=idVendor=1235 --attr-match=idProduct=8211 --attr-match=serial=Y7JWE2Q9B8387E
udevadm settle
for d in /sys/bus/usb/devices/*; do
    [[ $(cat "$d/serial" 2>/dev/null) == Y7JWE2Q9B8387E ]] || continue
    node=$(printf /dev/bus/usb/%03d/%03d "$(cat "$d/busnum")" "$(cat "$d/devnum")")
    echo "$node:"; getfacl -p "$node" | grep '^user:'
done
