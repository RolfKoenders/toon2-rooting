#!/bin/bash
#
# Create a WiFi hotspot for rooting a Toon.
# Based on setup-wifi.sh from ToonSoftwareCollective/Root-A-Toon-USB-Stick.
# https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick
#
# The rooting script must sit between the Toon and the internet, so the
# laptop becomes the Toon's WiFi router for the session.
#
# Usage:
#   sudo IFACE=wlan0 bash setup-wifi-hotspot.sh            open hotspot
#   sudo IFACE=wlan0 bash setup-wifi-hotspot.sh mypass123   WPA hotspot
#
# Find your WiFi interface name with:  iw dev
# Check it can act as an access point: iw phy | grep -A8 'Supported interface modes'
# The list must include AP.
#
# Notes from a real run:
# - A WPA hotspot is more reliable than an open one. If the Toon joins an open
#   hotspot but never gets an IP address, recreate the hotspot with a password.
# - The laptop needs internet through another connection while its WiFi card
#   is the hotspot: a phone on USB tethering or an ethernet cable.
# - If your laptop runs a firewall (ufw, firewalld) with a default drop, the
#   Toon's DHCP requests will arrive and die. Allow the hotspot interface:
#     ufw allow in on $IFACE
#     ufw route allow in on $IFACE

IFACE="${IFACE:-wlan0}"

if [[ $EUID -ne 0 ]]
then
  echo ""
  echo " This script shares your internet over WiFi."
  echo "    Usage:"
  echo "      sudo IFACE=<your-wifi-interface> bash $0        open hotspot"
  echo "      sudo IFACE=<your-wifi-interface> bash $0 pwd    hotspot with a password"
  echo ""
  echo " The WiFi network to connect the Toon to will be ToonRouter."
  echo " Current IFACE: $IFACE"
  echo ""
  exit 0
fi

Password=$1
if (( ${#Password} > 0 && ${#Password} < 8 ))
then
  echo ""
  echo " Password too short, use at least 8 characters."
  echo ""
  exit 0
fi

nmcli connection delete ToonRouter > /dev/null 2>&1
if [ "$Password" == "" ]
then
  echo ""
  nmcli connection add type wifi ifname "$IFACE" con-name ToonRouter autoconnect yes ssid ToonRouter mode ap 802-11-wireless.mode ap ipv4.method shared
  echo ""
  echo "Open network, no password."
else
  echo ""
  nmcli connection add type wifi ifname "$IFACE" con-name ToonRouter autoconnect yes ssid ToonRouter mode ap 802-11-wireless.mode ap 802-11-wireless-security.key-mgmt wpa-psk ipv4.method shared 802-11-wireless-security.psk "$Password"
  echo ""
  echo "Password: $Password"
fi
nmcli connection up ToonRouter
echo ""
echo "Now sharing the internet of this computer over the WiFi network ToonRouter."
echo "Connect the Toon to ToonRouter in its WiFi settings."
echo ""
