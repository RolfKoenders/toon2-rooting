# Toon rooting guide

A guide to rooting an Eneco Toon thermostat, so it keeps working with Home Assistant after Eneco ends Toon's online support, reported for early 2027. Rooting works over WiFi, the Toon stays on the wall, and the Eneco subscription is no longer needed afterwards.

The guide lives at **https://rolfkoenders.github.io/toon2-rooting/**.

Checked end to end on an activated, wall-mounted Toon 2 with firmware `5.22.16`, architecture `nxt`, flavor `uni`. The Toon previously ran `6.4.5`. Nothing was opened and no cable was attached to the Toon.

## Which method for which Toon

| Firmware on the Toon | Method |
| --- | --- |
| 5.x or 6.x, activated or not | The current script, `root-toon-new-laptop.sh`. It roots the Toon directly, without flashing firmware. |
| 4.9.x or older | The older script from [Root-A-Toon-USB-Stick](https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick), after a recovery flash to the factory firmware. |

On the Toon checked for this guide, the built-in recovery flash produced a 5.22 image instead of the old 4.9.124 that earlier guides describe. On late models a flash is therefore not a reliable way back to the old firmware.

## Which computer

The guide was written and checked on Linux. The script needs Linux tools such as iptables and dnsmasq, so it does not run on macOS or Windows as it is. On another system you have these options:

- Start the laptop from a Linux live USB stick. The guide in the [Root-A-Toon-USB-Stick](https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick) repository describes this with Kali Linux.
- Use a Linux virtual machine. It needs its own WiFi adapter, for example a USB adapter passed through to it.
- Use a Raspberry Pi with an ethernet port, running Raspberry Pi OS or Kali Linux. The [Root-A-Toon](https://github.com/ToonSoftwareCollective/Root-A-Toon) instructions describe the Pi as a WiFi hotspot, and the original rooting script assumes that setup.
- Let a coding agent on your computer adapt the commands to your system. This route has not been checked, so compare each command with the Linux version before you run it.

## Where to start

- The website holds the full guide: what you need, every step with the result to expect, Home Assistant, and troubleshooting. https://rolfkoenders.github.io/toon2-rooting/
- An AI agent can guide you. Point your assistant at [`AGENT-GUIDE.md`](AGENT-GUIDE.md). The website has a prompt that you can copy for this.
- [`STEP-BY-STEP.md`](STEP-BY-STEP.md) has the same steps as a plain list for use at a terminal.
- `docs/one-page-guide.html` is the guide as a single page with diagrams. The website links to it as the printable version.

## Files

| File | What it is |
| --- | --- |
| `docs/index.html`, `docs/styles.css` | The website, published with GitHub Pages. |
| `docs/one-page-guide.html` | The guide as one page with diagrams. |
| `AGENT-GUIDE.md` | A runbook for an AI agent that guides a user through the process. |
| `STEP-BY-STEP.md` | The steps as a plain list. |
| `scripts/root-toon-new-laptop.sh` | The current rooting script, adapted for a laptop with NetworkManager. It downloads its payload from the ToonSoftwareCollective repository. |
| `scripts/setup-wifi-hotspot.sh` | Creates the ToonRouter hotspot. It takes the WiFi interface and an optional password. |

The repository holds no other copies of community scripts. The payload comes from [ToonSoftwareCollective/Root-A-Toon](https://github.com/ToonSoftwareCollective/Root-A-Toon) when the script needs it. The older rooting script is used directly from [ToonSoftwareCollective/Root-A-Toon-USB-Stick](https://github.com/ToonSoftwareCollective/Root-A-Toon-USB-Stick).

## Credits

- The current rooting method was written by thehognl (Igor Ybema) and published in the Toon forum thread [Activeren en daarna rooten van een Toon 2 in 2026](https://toonforum.nl/d/1012-activeren-en-daarna-rooten-van-een-toon-2-in-2026). `scripts/root-toon-new-laptop.sh` is that script with the changes listed in its header.
- The rooting payload and the older rooting script come from [TerrorSource](https://github.com/TerrorSource/Root-A-Toon) and the [ToonSoftwareCollective](https://github.com/ToonSoftwareCollective) on GitHub. `scripts/setup-wifi-hotspot.sh` is an adaptation of the hotspot script in that repository.
- The Toon app for Home Assistant was built by [cyberjunky](https://github.com/cyberjunky/home-assistant-apps). It reads a rooted Toon over SSH and publishes it over MQTT.
- The report about the end of Eneco's support comes from [Pricewise](https://www.pricewise.nl/energie-vergelijken/slimme-thermostaat/toon-eneco-thermostaat/).
- The Toon community on [toonforum.nl](https://toonforum.nl) keeps the rooting knowledge current.

## Warnings

- Rooting is at your own risk. Nothing here is endorsed by Eneco or Quby.
- Never choose `Flush firewall rules` in the TSC menu on a rooted Toon. It removes the rules that keep the Toon away from Eneco's update server.
- Decline firmware updates that the Toon offers after rooting. Rooted Toons gain nothing from newer firmware.
- After rooting, the Eneco app and website can no longer reach the Toon, and the Toon's screen shows `Niet verbonden` for good. Both are the intended result.

## Subscription

Keep the Eneco subscription, about €4.50 a month, until the rooted Toon answers in Home Assistant. Cancel it in Mijn Eneco on the day that happens.
