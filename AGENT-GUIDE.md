# Agent guide: root a Toon thermostat with this repository

You are guiding a person through rooting their own Eneco Toon thermostat with the script in this repository. The person owns the device. Everything here is public, community-maintained tooling. Work through the steps, verify each one, and adapt to what you find. When you deviate from this guide, say so and say why.

## What is in this repository

- `scripts/root-toon-new-laptop.sh` is the main tool. It roots firmware 5.x and 6.x directly, without flashing, activated or not. It is a laptop adaptation of a script by thehognl, published in the Toon forum thread https://toonforum.nl/d/1012-activeren-en-daarna-rooten-van-een-toon-2-in-2026.
- `scripts/setup-wifi-hotspot.sh` creates a hotspot named ToonRouter. The laptop must be the Toon's router, that is how the interception works. It is an adaptation of the hotspot script in https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick.
- The repository holds no other copies of community scripts. The rooting payload is downloaded by the script from https://github.com/ToonSoftwareCollective/Root-A-Toon.
- `docs/index.html` is the website with the full guide. `STEP-BY-STEP.md` is the same steps as a plain list.

## Verified target

Activated, wall-mounted Toon 2, architecture `nxt`, flavor `uni`, firmware `5.22.16`, rooted with the main script. The unit previously ran 6.4.5. Its built-in recovery image is a 5.22 build, not the 4.9.124 that older guides describe.

## Platforms

The guide was written and checked on Linux. The script uses iptables, NetworkManager's dnsmasq and other Linux tools, so it does not run on macOS or Windows as it is. When the person uses another system, offer these options in this order.

1. A coding agent on their computer adapts the commands to the system. This route has not been checked, so compare every command with the Linux version before it runs.
2. Start the laptop from a Linux live USB stick. The older guide in https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick describes this with Kali Linux.
3. A Linux virtual machine. It needs its own WiFi adapter, for example a USB adapter passed through to it.
4. A Raspberry Pi with an ethernet port, running Raspberry Pi OS or Kali Linux. It takes internet by cable while its WiFi card is the hotspot. The Root-A-Toon instructions at https://github.com/ToonSoftwareCollective/Root-A-Toon describe the Pi as a WiFi hotspot, and the forum script assumes that setup.

## Method choice

Read the firmware version on the Toon: `Instellingen`, `Software`.

| Firmware | Method |
| --- | --- |
| 5.x or 6.x | `root-toon-new-laptop.sh`, Part 1 below |
| pre-5, or Part 1 failed on such a unit | the older script after a recovery flash, Part 2 |

Do not promise that a recovery flash lands on 4.9.124. On late units it lands on a 5.22 build and the unit is back where it started. If that happens, use Part 1.

## Preconditions on the laptop

1. The WiFi interface name, `iw dev`. It must support AP mode, `iw phy`.
2. Packages: a netcat with `-q` and `-N` (openbsd-netcat), tcpdump, dnsmasq, and usbmuxd for an iPhone on USB.
3. Port 80 free, `ss -tln | grep ':80 '`.
4. The firewall. If ufw or firewalld is active with a default drop, the Toon's DHCP requests arrive and are discarded. The symptom is a Toon that joins the hotspot and never gets an address. Fix before starting: `ufw allow in on <wifi-if>` and `ufw route allow in on <wifi-if>`. This cost an hour in the verified run because nobody checked it. Remove both rules at the end.
5. The laptop's own internet while its WiFi card is the hotspot: a phone on USB tethering or an ethernet cable. The Toon needs this internet during the payload phase.

## Part 1, the current script

1. Create the hotspot: `sudo IFACE=<wifi-if> bash setup-wifi-hotspot.sh`. An open network is the default. If the Toon associates but gets no address, and the firewall is not the cause, recreate the hotspot with a WPA password. A channel change also helped one radio: `nmcli connection modify ToonRouter 802-11-wireless.band bg 802-11-wireless.channel 6`, then `nmcli connection up ToonRouter`.
2. Have the person join ToonRouter on the Toon screen. Find the Toon's address with a ping sweep of the hotspot range, usually 10.42.0.0/24. The DHCP hostname starts with `qb-`.
3. Start the script: `sudo IFACE=<wifi-if> bash root-toon-new-laptop.sh root <toon-ip>`. With the argument `root` it downloads the payload from the ToonSoftwareCollective repository. Without an argument it only restarts the Toon's screen. The script blocks the cloud paths, redirects port 31080 to its fake service center and waits.
4. Have the person restart the Toon from its menu: `Instellingen`, `Software`, `Herstart`. No reset button. When the screen is back, open `Instellingen`, `Software` once more. The update check reaches the fake server.
5. Markers in the script output: token answers, the firmware-check push, `GOT GetUpgrade`, then the payload. On the Toon: the notification `Rooting your toon - please wait`, then a screen restart. The script ends with a check of port 22.
6. Do not leave a port 443 block on the laptop during the payload phase. The payload downloads SSH and the ToonStore from GitHub through the hotspot. The script removes its own blocks at the right time. A block that you added yourself must go, and the running payload then continues by itself.
7. Verify: `ssh root@<toon-ip>` with password `toon`, or an open port 22. The basket icon of the ToonStore appears on the Toon's screen.
8. TSC menu: `Check for updates`, then `Restart GUI` for the certificate notice. Never choose `Flush firewall rules`. It removes the block that keeps Eneco out.

## Part 2, the older script

Only for pre-5 firmware, or when Part 1 fails on such a unit. Clone https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick. Its `root-toon.sh` downloads its payload by itself.

The recovery flash: hold the reset button at the bottom of the screen, restart the Toon from its menu with the other hand, keep holding through the write, release only at the message that it reboots in 3 seconds. The write is a local copy inside the Toon and needs no network. Then move the Toon to ToonRouter at once, because the saved home WiFi survives the flash and the Toon updates itself within minutes on home internet. Start `root-toon.sh test` first and `root-toon.sh root` for the real run, restart the Toon from the menu, and open the Software screen when the script asks.

## Part 3, after rooting

1. Toon back to home WiFi, with a fixed address in the router.
2. Tell the person once: the screen shows `Niet verbonden` for the Eneco cloud from now on. That is the rooting working. The WiFi settings show the real WiFi state.
3. Home Assistant: install the Mosquitto broker app, add https://github.com/cyberjunky/home-assistant-apps as an app repository, install the Toon app, set the SSH host to the Toon's address with username `root` and password `toon`, and start it. The Toon appears as a device through MQTT discovery, with a thermostat entity, boiler readings and health readings.
4. Remove a cloud Toon integration if one is loaded. When automations or dashboards use the old thermostat's entity ID, give the new thermostat that ID. Search automations, scripts, scenes and dashboards for the old ID before and after the change.
5. The person cancels the Eneco subscription in Mijn Eneco on the day the thermostat answers in Home Assistant. Not before.

## Known problems

| Symptom | Cause | Fix |
| --- | --- | --- |
| Toon joins the hotspot, no address | laptop firewall with a default drop | allow the hotspot interface |
| Same, firewall already allowed | open network, old radio | recreate the hotspot with a WPA password, try channel 6 |
| Script waits, Toon never contacts it | Toon has no internet through the hotspot | check the phone's tethering or the cable |
| `GOT GetUpgrade` seen, payload never arrives | a port 443 block on the laptop | remove it, the payload continues by itself |
| Older script stays silent on 5.x | the older flow does not drive 5.x clients | use Part 1 |
| Toon updated itself after a flash | saved home WiFi survived the flash | move it to the hotspot immediately |
| Screen says `Niet verbonden` after rooting | the Eneco cloud is unreachable, by design | nothing to fix |
| Toon offers a firmware update after rooting | normal offer from the TSC software | decline it |

## Safety rules

- Never choose `Flush firewall rules` in the TSC menu.
- Never tell the person to open or take the Toon off the wall. Both methods are software only.
- Leave the subscription decision with the person. Recommend cancelling only after Home Assistant answers.
- The recovery flash is the way back: a failed run costs time, not the device.
