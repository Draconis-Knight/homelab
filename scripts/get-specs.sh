#!/usr/bin/env bash
# get-specs.sh — print a machine's hardware specs in the order of the
# tracker's "System Specs" tab, so you can copy them straight across.
#
# Run on any Linux box (Ubuntu, Proxmox, a live USB):
#   sudo bash get-specs.sh
#
# Note: the output includes the serial number. Leave it out if you paste
# the output anywhere public.

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0" >&2
  exit 1
fi

line() { printf '%-22s %s\n' "$1" "$2"; }

echo "== $(hostname) — $(date +%F)"
echo

echo "-- System"
line "Make:"         "$(dmidecode -s system-manufacturer)"
line "Model:"        "$(dmidecode -s system-product-name) $(dmidecode -s system-version 2>/dev/null)"
line "Serial #:"     "$(dmidecode -s system-serial-number)"
line "Form factor:"  "$(dmidecode -s chassis-type)"
line "BIOS version:" "$(dmidecode -s bios-version) ($(dmidecode -s bios-release-date))"
echo

echo "-- CPU"
line "CPU model:" "$(lscpu | sed -n 's/^Model name:[[:space:]]*//p')"
cores=$(lscpu -p=CORE | grep -v '^#' | sort -u | wc -l)
threads=$(nproc --all)
line "Cores / threads:" "$cores / $threads"
if grep -qE 'vmx|svm' /proc/cpuinfo; then
  line "VT-x / AMD-V:" "On"
else
  line "VT-x / AMD-V:" "Off (turn it on in the BIOS)"
fi
if [ -d /sys/kernel/iommu_groups ] && [ -n "$(ls -A /sys/kernel/iommu_groups 2>/dev/null)" ]; then
  line "VT-d / IOMMU:" "On"
else
  line "VT-d / IOMMU:" "Off or not supported"
fi
echo

echo "-- RAM"
# Add up the sticks (free/meminfo under-reports because of reserved memory)
installed=$(dmidecode -t memory | awk '/^[[:space:]]+Size: [0-9]/ {
  if ($3 == "MB") t += $2 / 1024; else if ($3 == "GB") t += $2 } END { print t + 0 }')
line "Installed:" "$installed GB"
total_slots=$(dmidecode -t memory | grep -cE '^[[:space:]]+Size:')
used_slots=$(dmidecode -t memory | grep -E '^[[:space:]]+Size:' | grep -vc 'No Module')
line "Slots (used / total):" "$used_slots / $total_slots"
line "Type:" "$(dmidecode -t memory | sed -n 's/^[[:space:]]*Type: \(DDR[0-9]*\).*/\1/p' | sort -u | tr '\n' ' ')"
dmidecode -t memory | grep -E '^[[:space:]]+Size: [0-9]' | sed 's/^[[:space:]]*/    stick: /'
echo

echo "-- Drives (ROTA 1 = spinning HDD, 0 = SSD)"
lsblk -d -e7,11 -o NAME,SIZE,ROTA,TRAN,MODEL
echo

echo "-- Graphics"
lspci | grep -Ei 'vga|3d controller' | sed 's/^[^ ]* /    /'
echo

echo "-- Network ports"
for dev in /sys/class/net/*; do
  name=$(basename "$dev")
  [ -e "$dev/device" ] || continue          # skip lo, bridges, VPNs
  if [ -d "$dev/wireless" ] || [ -d "$dev/phy80211" ]; then
    bus=$(basename "$(readlink -f "$dev/device/subsystem")")
    line "    $name:" "Wi-Fi (${bus:-?})"
    continue
  fi
  speed=$(cat "$dev/speed" 2>/dev/null)
  [ "$speed" = "-1" ] && speed="no cable"
  if command -v ethtool >/dev/null; then
    wol=$(ethtool "$name" 2>/dev/null | sed -n 's/^[[:space:]]*Wake-on: //p')
    wol=${wol:-not supported}
  else
    wol="? (sudo apt install ethtool)"
  fi
  line "    $name:" "speed ${speed:-?} Mb/s, Wake-on: $wol  (g = WoL on, d = off)"
done
lspci | grep -i ethernet | sed 's/^[^ ]* /    /'
echo

echo "-- Expansion slots (Free = 'Available'; BIOS data can be wrong, so check inside the case)"
dmidecode -t slot | grep -E 'Designation|Current Usage' | paste - - \
  | sed 's/[[:space:]]*Designation: /    /; s/[[:space:]]*Current Usage: / — /'
echo

echo "Still check in the BIOS (F1 on Lenovo): BIOS updated?, Wake-on-LAN, power on after power loss."
