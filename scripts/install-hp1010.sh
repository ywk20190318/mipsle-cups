#!/bin/sh
set -eu

QUEUE="HP_LaserJet_1010"
PPD="/usr/share/cups/model/HP-LaserJet_1010-PXL1010.ppd"

[ "$(id -u)" = "0" ] || { echo "Run as root" >&2; exit 1; }
command -v lpadmin >/dev/null 2>&1 || { echo "CUPS client tools missing" >&2; exit 1; }
[ -r "$PPD" ] || { echo "HP1010 PPD not found: $PPD" >&2; exit 1; }

USB_URI="$(lpinfo -v | awk '$1 == "direct" && $2 ~ /^usb:\/\// { print $2; exit }')"
[ -n "$USB_URI" ] || {
  echo "No USB printer URI found. Connect and power on the HP LaserJet 1010, then retry." >&2
  exit 1
}

/etc/init.d/cupsd enable
/etc/init.d/cupsd restart
lpadmin -p "$QUEUE" -E -v "$USB_URI" -P "$PPD" -o printer-is-shared=true
cupsenable "$QUEUE"
cupsaccept "$QUEUE"

if command -v /etc/init.d/avahi-daemon >/dev/null 2>&1; then
  /etc/init.d/avahi-daemon enable
  /etc/init.d/avahi-daemon restart
fi

echo "Queue created: $QUEUE"
echo "IPP URI: ipp://$(uci -q get network.lan.ipaddr 2>/dev/null || echo ROUTER-IP):631/printers/$QUEUE"
echo "Check with: lpstat -t"
