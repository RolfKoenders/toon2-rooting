# Root a Toon, step by step

A plain list for use at the terminal. The full guide with explanations is at https://rolfkoenders.github.io/toon2-rooting/.

Checked on an activated, wall-mounted Toon 2 with firmware 5.22.16.

This was written and checked on Linux. The script needs Linux tools such as iptables, so it does not run on macOS or Windows as it is. On another system, start the laptop from a Linux live USB stick, use a Linux virtual machine with its own WiFi adapter, or use a Raspberry Pi with an ethernet port. A coding agent can also adapt the commands to your system, but that route has not been checked.

Before you start, replace `<wifi-if>` everywhere with your laptop's WiFi interface name. Find it with `iw dev`. Check that `iw phy` lists AP under supported interface modes.

## Part 0. Prepare the laptop

1. Install the tools. On Arch Linux: `sudo pacman -S openbsd-netcat tcpdump dnsmasq usbmuxd`. On Debian, Ubuntu or Kali: `sudo apt install netcat-openbsd tcpdump dnsmasq usbmuxd`. The last package is only needed for an iPhone on USB.
2. Check netcat has the flag the script needs: `nc -h | grep -- -q` must show `-q`.
3. Check your firewall. If `sudo ufw status` says active, the Toon's traffic is discarded at the door: `sudo ufw allow in on <wifi-if>` and `sudo ufw route allow in on <wifi-if>`. Remove both rules after the session.
4. Connect the laptop to the internet through a phone on USB tethering or an ethernet cable. Its WiFi card is about to become the hotspot.
5. Get the scripts: `git clone https://github.com/RolfKoenders/toon2-rooting.git` and go to its `scripts` folder.

## Part 1. Rooting, the current method, firmware 5.x and 6.x

### 1. Start the hotspot

```bash
sudo IFACE=<wifi-if> bash setup-wifi-hotspot.sh
```

The hotspot is named ToonRouter and is open. If the Toon joins it but never gets an address, recreate it with a password: `sudo IFACE=<wifi-if> bash setup-wifi-hotspot.sh somepass1`.

### 2. Connect the Toon

On the Toon, open the WiFi settings and join `ToonRouter`. It receives an address that starts with `10.42.0.`. Find it from the laptop:

```bash
for i in $(seq 2 60); do ping -c 1 -W 1 10.42.0.$i &>/dev/null & done; sleep 4
ip neigh show dev <wifi-if>
```

The line with `REACHABLE` holds the Toon's address.

### 3. Start the rooting script

```bash
sudo IFACE=<wifi-if> bash root-toon-new-laptop.sh root <toon-ip>
```

With `root` the script downloads the payload from the ToonSoftwareCollective repository. Without an argument it only restarts the Toon's screen. The script blocks the Toon's cloud connection, starts a stand-in for Eneco's update server, and waits.

### 4. Restart the Toon from its menu

Do not use the reset button. Tap the home button in the top left corner, then `Instellingen`, `Software`, `Herstart`, and again `Herstart`. When the screen is back, open `Instellingen`, `Software` once more.

### 5. Wait for the payload

The terminal shows `GOT GetUpgrade`. The Toon shows `Rooting your toon - please wait`, installs SSH and the ToonStore, and then restarts its screen. The Toon downloads these files from GitHub, so leave the laptop's internet connection alone. If you added a block for port 443 yourself, remove it now: `sudo iptables -D FORWARD -p tcp --dport 443 -j DROP`.

### 6. Check the result

```bash
ssh root@<toon-ip>
```

The password is `toon`. The basket icon of the ToonStore appears on the Toon's screen. In the TSC menu, choose `Check for updates` and then `Restart GUI` if the Toon asks for it. Never choose `Flush firewall rules`.

## Part 2. The older method, for firmware 4.9 and older

1. Clone the older scripts: `git clone https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick.git`.
2. Start the hotspot as in Part 1 and connect the Toon to it.
3. Flash the factory firmware. Hold the reset button at the bottom edge of the screen. Restart the Toon from its menu with your other hand. Keep holding the button while the recovery screen appears, then tap the screen to start. Release the button only when the screen says the Toon restarts in 3 seconds. This is a local copy inside the Toon and needs no network.
4. The Toon remembers your home WiFi and will download newer firmware on it within minutes. Switch it to `ToonRouter` right away.
5. In the folder of the older scripts, start a test with `sudo bash root-toon.sh test` and the real run with `sudo bash root-toon.sh root`. Restart the Toon from its menu and open the Software screen when the script asks.

On late Toons the recovery image is a 5.22 build instead of 4.9.124. Use Part 1 on those.

## Part 3. Back to your own network

1. Connect the Toon to your home WiFi in its settings, and give it a fixed address in your router.
2. The screen shows `Niet verbonden` from now on. It refers to Eneco's cloud, which the rooted Toon no longer reaches. The WiFi settings show the real connection.
3. Remove the firewall rules from Part 0 and delete the hotspot:

```bash
sudo ufw delete allow in on <wifi-if>
sudo ufw route delete allow in on <wifi-if>
sudo nmcli connection delete ToonRouter
```

## Part 4. Home Assistant

1. Install the Mosquitto broker app.
2. Open Settings, Apps, the app store menu and Repositories. Add `https://github.com/cyberjunky/home-assistant-apps`.
3. Install the Toon app. Set the SSH host to the Toon's address, the username to `root` and the password to `toon`. Leave the MQTT host empty.
4. Start the app. The Toon appears as a device with a thermostat, boiler readings and health readings.
5. Remove the Toon integration from Eneco if it is still installed.
6. If automations or dashboards use the old thermostat, give the new thermostat the same entity ID. Search every automation, script, scene and dashboard for the old ID first.
7. Cancel the Eneco subscription in Mijn Eneco. This is the last step, for the day the thermostat answers in Home Assistant.

## If something goes wrong

- The Toon joins ToonRouter but gets no address: allow the hotspot interface in your firewall, then recreate the hotspot with a password, then try channel 6.
- The script waits and the Toon never contacts it: the Toon has no internet through the hotspot. Check the phone's tethering or the cable.
- The Toon shows the rooting message, then nothing happens: a leftover block for port 443 stops its downloads. Remove it with `sudo iptables -D FORWARD -p tcp --dport 443 -j DROP`. The running process continues by itself.
- The Toon offers a firmware update after rooting: decline it. Rooted Toons gain nothing from newer firmware.
- A run fails: the recovery flash in Part 2 brings the Toon back to its factory firmware. A failed run costs time, not the device.
