# 🔥 Felei EmergencyNet — Firefighter Field Guide

### Build & Deploy Your Own Emergency Communications Node

**Version 1.0 — Open Source — Print & Follow**

---

![Felei EmergencyNet Logo](../images/logo_icon.jpg)

> **What is this?**
> This guide walks you through building a portable, battery-powered communications server that creates its own Wi-Fi network — **no internet required**. Once powered on, anyone within range can connect with a phone or laptop to send text messages, make voice calls, view offline maps, and even ask an AI assistant for help — all without cell towers or the internet.

> [!IMPORTANT]
> **No coding experience is required.** If you can plug in a USB cable and follow step-by-step instructions, you can build this device.

---

## Table of Contents

1. [What You're Building](#1-what-youre-building)
2. [Shopping List — What to Buy](#2-shopping-list--what-to-buy)
3. [Unbox & Identify Your Parts](#3-unbox--identify-your-parts)
4. [Prepare the Memory Card (Flash the OS)](#4-prepare-the-memory-card-flash-the-os)
5. [First Boot & Network Connection](#5-first-boot--network-connection)
6. [Run the Automated Setup Script](#6-run-the-automated-setup-script)
7. [Physical Assembly — Putting It All Together](#7-physical-assembly--putting-it-all-together)
8. [Power On & Verify Everything Works](#8-power-on--verify-everything-works)
9. [Field Deployment — Where & How to Place It](#9-field-deployment--where--how-to-place-it)
10. [Teaching Survivors to Connect](#10-teaching-survivors-to-connect)
11. [Troubleshooting — Quick Fixes](#11-troubleshooting--quick-fixes)
12. [Glossary of Terms](#12-glossary-of-terms)

---

## 1. What You're Building

You are building a **portable emergency communications hub** that fits inside a rugged waterproof case. When you turn it on, it broadcasts a local Wi-Fi network that provides:

| Service | What It Does | App Needed? |
|---|---|---|
| 💬 **Secure Chat** | WhatsApp-style group messaging | No — works in any web browser |
| 🎙️ **Voice Calls** | Walkie-talkie style group voice | Free Mumble app (provided) |
| 🗺️ **Offline Maps** | Zoomable area map with GPS pins | No — works in any web browser |
| 🤖 **AI Assistant** | Answer medical, safety, and logistics questions | No — works in any web browser |

**Coverage:** ~50 meters indoors, ~100+ meters outdoors (line of sight)
**Battery Life:** ~8 hours on battery alone, unlimited with solar panel
**Setup Time:** ~2 hours for first-time build

---

## 2. Shopping List — What to Buy

> [!TIP]
> All items are available on Amazon, Adafruit, or any major electronics retailer. Total cost is approximately **$200–$250 USD**.

### Required Items

| # | Item | What to Look For | Est. Cost | Where to Buy |
|---|---|---|---|---|
| 1 | **Raspberry Pi 4 Model B (4GB or 8GB)** | Must be the Pi **4** Model **B**. Get the 8GB version if available. | $55–$75 | Amazon, Adafruit, CanaKit |
| 2 | **MicroSD Card (32GB minimum)** | Brand: SanDisk, Samsung, or Kingston. Class 10 or faster. **64GB or 128GB recommended.** | $8–$18 | Amazon, any electronics store |
| 3 | **USB-C Power Supply (5V 3A)** | Must be USB-C and at least 3 Amps. The official Raspberry Pi power supply is ideal. | $8–$12 | Amazon, Adafruit |
| 4 | **Portable USB Power Bank (20,000 mAh)** | Must have USB-A output (most do). Bigger = longer battery life. | $20–$35 | Amazon, any electronics store |
| 5 | **USB-A to USB-C Cable (short, 30cm/12in)** | Connects the power bank to the Raspberry Pi. Short cable keeps things tidy inside the case. | $5–$8 | Amazon |
| 6 | **High-Gain USB Wi-Fi Adapter** | Recommended: **Alfa AWUS036ACH** or **TP-Link Archer T3U Plus**. Must have an external antenna. | $25–$40 | Amazon, Alfa Network |
| 7 | **Waterproof Hard Case** | Pelican 1150 or similar. Must be large enough to hold the Pi + power bank. Safety Yellow color recommended. | $25–$40 | Amazon, Pelican, Harbor Freight |
| 8 | **Ethernet Cable (short, 30cm)** | For initial setup only. Any Cat5e or Cat6 cable works. | $3–$5 | Amazon, any electronics store |
| | | | **TOTAL** | **~$200–$250** |

### Nice to Have (Optional)

| # | Item | Why | Est. Cost |
|---|---|---|---|
| 9 | **USB GPS Dongle** | Adds GPS coordinates to the map and provides accurate time sync | $12–$15 |
| 10 | **Heatsink Kit for Pi 4** | Keeps the Pi cool in hot environments. Highly recommended for tropical climates. | $5–$8 |
| 11 | **Small 5V Fan** | Active cooling for extended high-temperature use | $5–$8 |
| 12 | **20W–40W Solar Panel + USB Controller** | For unlimited runtime without grid power | $30–$60 |
| 13 | **Velcro Strips / Zip Ties** | For mounting components inside the case | $3–$5 |

---

## 3. Unbox & Identify Your Parts

Lay out all your purchased items on a clean, flat surface. Verify you have everything.

![Hardware Kit — All components laid out and identified](../images/hardware_kit.jpg)

### Visual Checklist

Use this checklist to confirm every item:

- [ ] **Raspberry Pi 4** — A small green circuit board about the size of a credit card
- [ ] **MicroSD Card** — A tiny memory card (smaller than your thumbnail)
- [ ] **USB-C Power Supply** — Wall charger with USB-C plug
- [ ] **USB Power Bank** — Portable battery (phone charger style)
- [ ] **Short USB-A to USB-C Cable** — For connecting power bank to Pi
- [ ] **USB Wi-Fi Adapter** — A USB dongle with an external antenna
- [ ] **Waterproof Case** — Hard plastic case with latches
- [ ] **Ethernet Cable** — Network cable with plastic clip connectors on each end

> [!NOTE]
> **What does the Raspberry Pi look like?** It's a small green circuit board with USB ports on one side, an Ethernet port, an HDMI port, and a tiny slot for the MicroSD card on the underside.

---

## 4. Prepare the Memory Card (Flash the OS)

This step installs the operating system onto the MicroSD card. Think of it like installing Windows onto a new computer — but much simpler.

### What You Need for This Step
- A Windows, Mac, or Linux computer with internet access
- The MicroSD card from your kit
- A MicroSD card reader (most laptops have one built in; if not, use a USB adapter)

### Step-by-Step Instructions

**STEP 4.1 — Download Raspberry Pi Imager**

1. On your computer, open a web browser
2. Go to: **https://www.raspberrypi.com/software/**
3. Click the download button for your operating system (Windows / macOS / Linux)
4. Install the program by double-clicking the downloaded file and following the prompts

**STEP 4.2 — Insert the MicroSD Card**

1. Insert the MicroSD card into your computer's card reader
2. If using a USB adapter, plug the adapter into any USB port

**STEP 4.3 — Flash the Operating System**

1. Open **Raspberry Pi Imager**
2. Click **"Choose Device"** → Select **"Raspberry Pi 4"**
3. Click **"Choose OS"** → Select **"Raspberry Pi OS (other)"** → Select **"Raspberry Pi OS Lite (64-bit)"**

> [!IMPORTANT]
> You **must** select the **"Lite"** version (no desktop). This saves memory for the emergency services. Do NOT select the version with Desktop.

4. Click **"Choose Storage"** → Select your MicroSD card

> [!CAUTION]
> **Double-check you selected the MicroSD card and NOT your computer's hard drive!** The flashing process erases everything on the selected drive.

5. Click **"Next"**
6. A popup will ask **"Would you like to apply OS customisation settings?"** — Click **"Edit Settings"**

**STEP 4.4 — Configure Settings (CRITICAL)**

In the settings window, fill in the following:

**General Tab:**
| Setting | What to Enter |
|---|---|
| Set hostname | `felei` |
| Set username and password | Username: `felei` / Password: `emergencynet` |
| Configure wireless LAN | **Skip this** (leave unchecked) |
| Set locale settings | Select your timezone and keyboard layout |

**Services Tab:**
| Setting | What to Enter |
|---|---|
| Enable SSH | ✅ Check this box |
| Use password authentication | ✅ Select this option |

7. Click **"Save"**
8. Click **"Yes"** to apply the settings
9. Click **"Yes"** to confirm writing
10. **Wait for the flashing and verification to complete** (this takes 5–15 minutes)
11. When you see **"Write Successful"**, remove the MicroSD card

> [!TIP]
> Write down the username and password! You'll need them in the next step.
> - **Username:** `felei`
> - **Password:** `emergencynet`

---

## 5. First Boot & Network Connection

Now you'll power on the Raspberry Pi for the first time and connect to it from your computer.

### What You Need for This Step
- The Raspberry Pi with the flashed MicroSD card inserted
- The USB-C power supply OR the power bank + USB cable
- The Ethernet cable
- Your computer (same one you used for flashing)

### Step-by-Step Instructions

**STEP 5.1 — Insert the MicroSD Card into the Pi**

1. Flip the Raspberry Pi upside down
2. Find the thin card slot on the bottom edge
3. Gently slide the MicroSD card into the slot (label facing outward/away from the board) until it clicks

**STEP 5.2 — Connect Ethernet**

1. Plug one end of the Ethernet cable into the Ethernet port on the Raspberry Pi (the wider port that looks like a phone jack)
2. Plug the other end into your computer's Ethernet port
   - **No Ethernet port on your computer?** Use a USB-to-Ethernet adapter ($10–$15 on Amazon)

**STEP 5.3 — Plug in the USB Wi-Fi Adapter**

1. Plug the USB Wi-Fi adapter into one of the USB ports on the Raspberry Pi
2. If the adapter has a detachable antenna, screw it on now

**STEP 5.4 — Power On**

1. Connect the USB-C power cable to the Raspberry Pi's USB-C port
2. Plug the other end into the power supply or power bank
3. You will see a **red LED** turn on (power) and a **green LED** blink (activity)
4. **Wait 60–90 seconds** for the Pi to fully start up

**STEP 5.5 — Connect to the Pi from Your Computer**

You will now use a program called **SSH** to type commands on the Pi from your computer.

**On Windows:**
1. Press `Windows Key + R`, type `cmd`, press Enter
2. Type the following command and press Enter:
   ```
   ssh felei@felei.local
   ```
3. If asked "Are you sure you want to continue connecting?", type `yes` and press Enter
4. Enter the password: `emergencynet`

**On Mac:**
1. Open **Terminal** (search for "Terminal" in Spotlight)
2. Type the following command and press Enter:
   ```
   ssh felei@felei.local
   ```
3. If asked about the fingerprint, type `yes` and press Enter
4. Enter the password: `emergencynet`

> [!TIP]
> **If `felei.local` doesn't work**, try `ssh felei@169.254.x.x` — you may need to check your computer's network settings to find the Pi's IP address. Alternatively, use a network scanner app like "Fing" on your phone.

**Success!** You should now see a command prompt that looks like:
```
felei@felei:~ $
```

---

## 6. Run the Automated Setup Script

The Felei EmergencyNet software is installed using a single automated script. This script handles everything: installing services, configuring the Wi-Fi hotspot, setting up the chat server, voice server, maps, and AI.

### Step-by-Step Instructions

**STEP 6.1 — Download the Setup Script**

While connected via SSH, type the following commands one at a time, pressing Enter after each:

```bash
sudo apt update && sudo apt install -y git
```
*(Wait for this to finish — it may take 2–5 minutes)*

```bash
git clone https://github.com/felei-project/emergencynet.git /var/felei
```
*(This downloads all the Felei EmergencyNet software)*

**STEP 6.2 — Run the Master Setup**

```bash
cd /var/felei && sudo bash scripts/setup_pi.sh
```

> [!IMPORTANT]
> **This step takes 30–60 minutes.** The script will:
> 1. Harden the operating system security
> 2. Configure the Wi-Fi hotspot (network name: `Felei-EmergencyNet`)
> 3. Install the Matrix chat server
> 4. Install the Mumble voice server
> 5. Set up the offline map viewer
> 6. Install the local AI assistant
> 7. Configure the landing page dashboard
>
> **Do not close your computer or disconnect the cable.** You can watch the progress on screen.

**STEP 6.3 — Verify Success**

When the script finishes, you will see:

```
╔══════════════════════════════════════════════════╗
║   ✅  FELEI EMERGENCYNET SETUP COMPLETE          ║
║   🌐  SSID: Felei-EmergencyNet                   ║
║   📡  Portal: http://192.168.10.1                 ║
╚══════════════════════════════════════════════════╝
```

**STEP 6.4 — Reboot**

Type the following command and press Enter:
```bash
sudo reboot
```

The Pi will restart. Wait 60 seconds, then disconnect the Ethernet cable — **you won't need it again**.

---

## 7. Physical Assembly — Putting It All Together

Now you'll mount everything inside the waterproof case to create a rugged, field-ready unit.

![Completed Felei EmergencyNet node assembled inside a safety-yellow waterproof case](../images/assembled_unit.jpg)

### What You Need for This Step
- The waterproof case
- The Raspberry Pi (with MicroSD card and Wi-Fi adapter attached)
- The USB power bank
- Short USB-A to USB-C cable
- Velcro strips or zip ties
- (Optional) Heatsink kit, small fan

### Step-by-Step Instructions

**STEP 7.1 — Prepare the Case**

1. Open the waterproof case and remove any foam inserts
2. If the case came with pluck foam (pre-cut grid foam), keep it — you'll use it to create custom cutouts

**STEP 7.2 — Mount the Power Bank**

1. Place the USB power bank on the bottom of the case
2. Secure it with velcro strips on the bottom surface, or carve a cutout in the foam
3. Make sure the USB ports face upward and are accessible

**STEP 7.3 — Mount the Raspberry Pi**

1. Place the Raspberry Pi on top of or next to the power bank
2. Secure it with velcro strips on the bottom of the Pi's circuit board
3. Make sure all ports (USB, Ethernet) remain accessible

> [!WARNING]
> **Do not place the Pi directly against metal surfaces without insulation.** The bottom of the circuit board has exposed solder points that can short-circuit against metal. Always use velcro, foam, or rubber standoffs.

**STEP 7.4 — Connect Cables**

1. Connect the short USB-A to USB-C cable:
   - **USB-A end** → Power bank's USB-A output port
   - **USB-C end** → Raspberry Pi's USB-C power input
2. Tuck excess cable neatly alongside the components

**STEP 7.5 — Position the Wi-Fi Antenna**

1. If the case has a hole or grommet, route the Wi-Fi antenna cable through it
2. If no hole exists, you can:
   - Drill a small hole and use a waterproof cable gland ($3 on Amazon)
   - Or leave the case slightly open (latched but not sealed) during operation in dry conditions
3. Position the antenna **upright** for best signal coverage

**STEP 7.6 — Optional: Install Heatsinks**

1. Peel the adhesive backing off the heatsinks
2. Stick the large heatsink on the silver square chip on top of the Pi (the CPU)
3. Stick smaller heatsinks on any other chips that have thermal pads included

**STEP 7.7 — Final Check**

Before closing the case:
- [ ] MicroSD card is fully inserted
- [ ] Wi-Fi adapter is plugged in
- [ ] USB cable connects power bank to Pi
- [ ] Antenna is positioned upright
- [ ] No loose cables that could snag
- [ ] Components are secured and won't shift during transport

---

## 8. Power On & Verify Everything Works

### Step-by-Step Instructions

**STEP 8.1 — Power On**

1. Press the power button on the USB power bank
2. Verify the Pi's **red LED** turns on solid
3. Wait 60–90 seconds for the system to boot

**STEP 8.2 — Connect to the Wi-Fi Network**

1. On your phone or laptop, open Wi-Fi settings
2. Look for a network named: **`Felei-EmergencyNet`**
3. Connect to it (no password needed for initial testing)

**STEP 8.3 — Open the Dashboard**

1. Open any web browser (Chrome, Safari, Firefox)
2. Navigate to: **http://felei.local** or **http://192.168.10.1**
3. You should see the Felei EmergencyNet landing page

**STEP 8.4 — Test Each Service**

| Service | How to Test | Expected Result |
|---|---|---|
| 💬 Chat | Click "Secure Chat" → Register a new account | Chat interface loads, you can create rooms and send messages |
| 🎙️ Voice | Click "Voice Portal" → Follow setup instructions | Mumble client connects, you hear a confirmation tone |
| 🗺️ Maps | Click "Offline Maps" | Map loads showing the local area |
| 🤖 AI | Click "AI Assistant" → Type a question | AI responds within 10–30 seconds |

> [!TIP]
> **If a service doesn't load**, wait 2 minutes and try again. Some services take time to start on first boot.

**✅ If all four services work, your Felei EmergencyNet node is ready for deployment!**

---

## 9. Field Deployment — Where & How to Place It

### Placement Rules (The Higher, the Better)

Wi-Fi signals travel in straight lines. The higher you place the node, the larger the coverage area.

| Placement | Coverage Radius | Good For |
|---|---|---|
| On a table (1m height) | ~30–40 meters | Small room / single building |
| On a rooftop (3–5m height) | ~80–120 meters | Neighborhood / camp |
| On a pole/mast (6m+ height) | ~150–200 meters | Large open area / stadium |

### Deployment Checklist

- [ ] Place the node at the **highest available point** (rooftop, pole, vehicle roof)
- [ ] Point the Wi-Fi antenna **straight up** (vertical)
- [ ] Ensure the case is **closed and latched** if rain or dust is expected
- [ ] If using solar power, angle the panel toward the sun
- [ ] Press the power bank's power button to turn on
- [ ] Wait 90 seconds, then verify the `Felei-EmergencyNet` Wi-Fi appears on your phone

### Multi-Node Mesh (Advanced)

If you build **two or more nodes**, they can automatically link together to extend coverage. Simply:

1. Power on all nodes within radio range of each other (~100 meters between nodes)
2. They will automatically discover each other and form a mesh network
3. Users connected to any node can communicate with users on all other nodes

```
    📡 Node A                    📡 Node B                    📡 Node C
  (Fire Station)   ← mesh →   (Town Square)   ← mesh →   (Relief Camp)
   100m radius                  100m radius                  100m radius
                    ════════════════════════════════════════
                         Total Coverage: ~500m stretch
```

---

## 10. Teaching Survivors to Connect

Print or write these instructions on paper and post them near the node:

---

### 📋 HOW TO CONNECT (Post This Sign)

```
┌─────────────────────────────────────────────┐
│                                             │
│   📡  FREE EMERGENCY COMMUNICATIONS  📡     │
│                                             │
│   1. Open Wi-Fi on your phone               │
│   2. Connect to: Felei-EmergencyNet         │
│   3. Open your web browser                  │
│   4. Go to: http://felei.local              │
│                                             │
│   ✅ Send Messages    ✅ Voice Calls         │
│   ✅ View Maps        ✅ Ask AI for Help     │
│                                             │
│   ⚡ No internet needed                     │
│   ⚡ No account needed for maps & AI        │
│   ⚡ Works on any phone, tablet, or laptop  │
│                                             │
└─────────────────────────────────────────────┘
```

---

## 11. Troubleshooting — Quick Fixes

### Problem: Wi-Fi network doesn't appear

| Check | Solution |
|---|---|
| Is the power bank turned on? | Press the power bank button. Check for the red LED on the Pi. |
| Is the USB Wi-Fi adapter plugged in? | Unplug and re-plug the adapter. Reboot the Pi by disconnecting and reconnecting power. |
| Has 90 seconds passed since power-on? | Wait a full 2 minutes. The Wi-Fi takes time to start. |

### Problem: Dashboard page won't load

| Check | Solution |
|---|---|
| Are you connected to `Felei-EmergencyNet`? | Check your Wi-Fi settings — you may have auto-connected to another network. |
| Did you type the right address? | Try both `http://felei.local` and `http://192.168.10.1` |
| Did the Pi finish booting? | Wait 2 minutes after power-on, then refresh the page. |

### Problem: Chat or Voice doesn't work

| Check | Solution |
|---|---|
| Did the setup script complete? | Re-connect via Ethernet + SSH and run: `sudo docker ps` — you should see 4+ containers running. |
| Are containers starting up? | After a reboot, containers take 1–2 minutes to start. Wait and retry. |

### Problem: Node loses power quickly

| Check | Solution |
|---|---|
| Is the power bank fully charged? | Charge it fully before deployment using a wall outlet or solar panel. |
| What's the ambient temperature? | Extreme heat reduces battery capacity. Shade the case if possible. |
| Is the AI being used heavily? | AI inference uses 3x more power. The node lasts ~3 hours under constant AI use vs. ~8 hours normal. |

### Emergency Reboot

If the node is completely unresponsive:
1. Disconnect the USB-C cable from the Pi
2. Wait 10 seconds
3. Reconnect the cable
4. Wait 90 seconds for full startup

---

## 12. Glossary of Terms

| Term | Plain English Definition |
|---|---|
| **Raspberry Pi** | A tiny, inexpensive computer about the size of a credit card |
| **MicroSD Card** | A tiny memory card that stores the operating system and software |
| **SSH** | A way to control another computer by typing text commands from your computer |
| **Flashing** | Copying an operating system onto a memory card |
| **Wi-Fi Hotspot / Access Point** | A Wi-Fi network created by the device — like a personal router |
| **SSID** | The name of a Wi-Fi network (ours is "Felei-EmergencyNet") |
| **USB-C** | A type of USB connector — small, oval-shaped, reversible |
| **USB-A** | The traditional rectangular USB connector |
| **Mesh Network** | Multiple nodes that automatically link together to extend coverage |
| **Docker Container** | A packaged application that runs isolated from the rest of the system |
| **Matrix / Element** | The secure chat software used for text messaging |
| **Mumble** | The free voice communication software used for voice calls |
| **Ollama** | The software that runs the local AI assistant |
| **IP Address** | A number that identifies a device on a network (like a phone number for computers) |
| **Power Bank** | A portable battery that charges devices via USB |
| **Pelican Case** | A brand of rugged, waterproof hard cases |

---

## Quick Reference Card (Cut Out & Laminate)

```
╔═══════════════════════════════════════════════════╗
║         FELEI EMERGENCYNET — QUICK REF            ║
╠═══════════════════════════════════════════════════╣
║  Wi-Fi Name:     Felei-EmergencyNet               ║
║  Dashboard:      http://192.168.10.1              ║
║  SSH Login:      felei / emergencynet              ║
║  SSH Command:    ssh felei@192.168.10.1            ║
║  Battery Life:   ~8 hrs (normal) / ~3 hrs (AI)    ║
║  Boot Time:      ~90 seconds                      ║
║  Coverage:       ~100m outdoor / ~50m indoor       ║
╠═══════════════════════════════════════════════════╣
║  REBOOT:  Unplug USB-C → wait 10s → replug        ║
║  CHECK:   sudo docker ps  (should show 4+ items)  ║
╚═══════════════════════════════════════════════════╝
```

---

> **License:** This guide and all Felei EmergencyNet software are released under the **MIT Open Source License**. You are free to copy, modify, distribute, and deploy this guide and the associated software for any purpose, including commercial use, at no cost.

> **Project Repository:** `https://github.com/felei-project/emergencynet`

---

*Built with ❤️ for communities in crisis.*
