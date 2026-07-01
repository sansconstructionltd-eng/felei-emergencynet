# Felei EmergencyNet - Server Engineering Manual
## Volume 2: Operating System & Host Configuration

---

## Chapter 1: Operating System & Initial Provisioning

### 1.1 Base Distribution Selection
For efficiency, security, and low memory usage, **Raspberry Pi OS Lite (64-bit)** is selected as the primary operating system. By omitting the graphical user interface (GUI) desktop environment, we conserve approximately 500MB to 800MB of RAM, which is critical for local LLM execution.

### 1.2 Boot Medium Formatting & Flashing
Before inserting the MicroSD card into the Raspberry Pi, it must be flashed with the correct configuration.
1. Download the latest Raspberry Pi OS Lite (64-bit) image.
2. Flash using `dd` (Linux/macOS) or Raspberry Pi Imager (Windows).
3. **Pre-configuration (Boot Partition):**
   To enable immediate headless configuration, create the following files in the `/boot/` partition of the flashed card:
   - `ssh`: An empty file that instructs the kernel to start the OpenSSH server on first boot.
   - `userconf.txt`: A single line containing the initial admin user credentials. The line must follow the format `<username>:<encrypted-password>`. For example, to set user `felei` with password `emergencynet`:
     ```text
     felei:$6$rounds=40960$saltstring$V3rYSeCrEtPaSsWoRdHaSh...
     ```

### 1.3 Disk Partitioning and Storage Life Optimization
Since MicroSD cards are prone to premature wear under high-write databases (such as Matrix and logging services), the following configuration is applied in `/etc/fstab` to offload log files and temporary directories to virtual memory (RAM):

```text
# Move high-write temporary folders to RAM (tmpfs)
tmpfs    /tmp            tmpfs    defaults,noatime,nosuid,size=100M    0    0
tmpfs    /var/tmp        tmpfs    defaults,noatime,nosuid,size=30M     0    0
tmpfs    /var/log        tmpfs    defaults,noatime,nosuid,size=50M     0    0
```

> [!WARNING]
> Storing `/var/log` in `tmpfs` means system logs are wiped upon reboot. For debugging critical system crashes, temporary disk logging must be re-enabled.

---

## Chapter 2: Host Networking & Security Hardening

In an emergency deployment, the server operates as both a DHCP server and local DNS gateway. The routing table must prevent packets from leaking or getting dropped.

```text
                        Local Clients
                 (Phones, Laptops, Tablets)
                             │
                  [wlan0: Static IP 192.168.10.1]
                             │
                             ▼
              +-------------------------------+
              |    Felei EmergencyNet Server  |
              |                               |
              |   [UFW Firewall Gatekeeper]   |
              |       ├── Allow TCP 80/443    |
              |       ├── Allow TCP 8448      |
              |       ├── Allow UDP 64738     |
              |       └── Deny All Else       |
              +-------------------------------+
                             │
                  [eth0: Static IP 192.168.1.200]
                             │
                             ▼
                    Upstream Network / LAN
                    (For initial setup only)
```

### 2.1 Static IP Allocation Plan
To ensure clients can reliably locate services (such as the web dashboard or voice server) at fixed addresses, we define static IP configurations on the interfaces:

* **Ethernet Interface (`eth0`):** Configured as a client on the local configuration network for updates and initial setups.
* **Wi-Fi Interface (`wlan0`):** Configured with a static IP address of `192.168.10.1`, acting as the default gateway, DHCP server, and DNS server for all connected client devices.

```ini
# /etc/dhcpcd.conf Configuration Snippet
interface eth0
static ip_address=192.168.1.200/24
static routers=192.168.1.1
static domain_name_servers=192.168.1.1 8.8.8.8

interface wlan0
static ip_address=192.168.10.1/24
nogateway
```

### 2.2 Security Hardening using UFW (Uncomplicated Firewall)
The firewall must be locked down to only expose the ports necessary for local communications. The default incoming policy is set to block all traffic, while outgoing is permitted.

```bash
# Set default firewall policies
ufw default deny incoming
ufw default allow outgoing

# Allow Essential Local Services
ufw allow 22/tcp        # Hardened SSH Management
ufw allow 80/tcp        # HTTP Web Dashboard
ufw allow 443/tcp       # HTTPS Web Portal
ufw allow 8448/tcp      # Matrix Synapse Federation & Client API
ufw allow 64738/tcp     # Mumble Voice Server Control
ufw allow 64738/udp     # Mumble Voice Server Audio streams
ufw allow 53/udp        # DNS Local Resolver (for maps/portal redirect)
ufw allow 67/udp        # DHCP Server

# Enable Firewall
ufw --force enable
```

### 2.3 SSH Server Hardening
To prevent unauthorized configuration modification, OpenSSH must be locked down in `/etc/ssh/sshd_config`:
1. Disable Root Login: `PermitRootLogin no`
2. Restrict to Key-Based Auth: `PasswordAuthentication no`
3. Restrict Maximum Authentication Attempts: `MaxAuthTries 3`
4. Set Idle Timeout: `ClientAliveInterval 300` and `ClientAliveCountMax 2`

---

## Chapter 3: Standalone Wireless Hotspot & Local DNS/DHCP

To allow offline devices (smartphones, laptops, and tablets) to communicate without the internet, the Raspberry Pi is configured as a standalone wireless Access Point (AP).

### 3.1 Wireless Access Point Daemon (hostapd)
`hostapd` manages the Wi-Fi interface (`wlan0`) and coordinates client authentication.
* **SSID Broadcast:** Broadcasting name set to `Felei-EmergencyNet`.
* **Frequency Band:** Using the 2.4 GHz spectrum (hw_mode=g, channel=6) to ensure wide compatibility with legacy user devices and maximize transmission distance.
* **Security Modes:** Configurable via WPA2-PSK (AES/CCMP) to secure command links, or configured open (unsecured) to allow local communities easy access to help forms.

### 3.2 DHCP Address Pools & Local Redirection (dnsmasq)
`dnsmasq` acts as a lightweight, combined DNS forwarder and DHCP server.
1. **DHCP Leases:** Offers IP leases in the range of `192.168.10.10` to `192.168.10.150` with a 24-hour lease limit.
2. **Wildcard DNS Redirection:** Intercepts DNS queries on local requests. Instead of trying to connect upstream, it maps domain requests (e.g. `felei.local` or any subdomains) to the gateway address `192.168.10.1`.

### 3.3 Packet Forwarding and NAT (Network Address Translation)
While the network is designed for offline use, emergency responders may bridge the Pi to a satellite link or cellular modem on `eth0`. We enable IPv4 packet forwarding and set up `iptables` NAT masquerading rules:

```bash
# Enable routing forwarding in Linux kernel
sysctl -w net.ipv4.ip_forward=1

# Establish NAT masquerade rule
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
```

---

## Chapter 4: Matrix Cryptographic Messaging Engine

For secure chat, team coordination, and incident report collection, we deploy a local **Matrix Synapse** server.

### 4.1 Homeserver Architecture
All Matrix components run inside sandboxed Docker containers to allow modular upgrades and isolated processes.
* **Core Container:** `matrixdotorg/synapse` exposing port 8008.
* **Database Backend:** PostgreSQL (`postgres:15-alpine`) rather than SQLite to prevent database lock bottlenecks when multiple users upload media or sync large histories simultaneously.
* **Web Client Interface:** Element Web (`vectorim/element-web`) hosted on standard web port 80. Users can connect to chat directly through any browser without installing native apps.

### 4.2 Offline Security & Key Exchange (E2EE)
* **Encryption:** End-to-End Encryption (E2EE) is enabled by default using the Megolm cryptographic ratchet.
* **TLS Bypass Policy:** In typical web deployments, HTTPS/TLS is mandatory for browser cryptography features. In offline local deployments, we configure the homeserver and Element to trust local HTTP endpoints over the `192.168.10.0/24` subnet.

---

## Chapter 5: Low-Latency Offline Voice Channels

Voice communication uses the open-source Mumble protocol, designed for high-latency or low-bandwidth environments.

### 5.1 Server Config (Murmur)
* **Low Latency:** Audio packet payloads are kept small to minimize delay, achieving sub-100ms latency.
* **Bandwidth Sizing:** Configured with a default audio stream quality of **48 kbps** (using the Opus codec).
* **Bonjour Service Discovery:** Broadcasts the voice server over mDNS, enabling the Mumble client on mobile devices to auto-discover the voice channels inside the wireless range.

---

## Chapter 6: Local Offline Mapping & Static Resource Delivery

In emergency scenarios, having access to geographic data and survival guides is critical. The web portal hosts a lightweight, local Map Service and an Autoindexed Shared Storage Directory.

### 6.1 Interactive Maps (Leaflet.js)
Because Google Maps and other commercial platforms require active internet connections, Felei EmergencyNet runs a localized mapping engine.
1. **Frontend Library:** Leaflet.js is embedded directly in the static server folders.
2. **Tile Database Schema:** OpenStreetMap tiles are stored in a standard Z/X/Y structure inside `/usr/share/nginx/html/tiles/`. The directory mapping format is:
   `http://192.168.10.1/tiles/{zoom}/{x}/{y}.png`
3. **Caching Map Data:** Admin teams pre-cache tile sets for target zones (e.g. Freetown, Sierra Leone) using offline downloading tools like Mobile Atlas Creator (MOBAC) or custom python downloaders, saving them directly to the SD card.

### 6.2 Shared File Distribution
An open directory index is configured in Nginx to host field manuals, medical guides, and local maps.
* **Autoindexing:** Enabled on `/shared_files/`. When users click "Shared Storage" in the web dashboard, they get a dynamic browser directory listing all files inside `felei_emergencynet/shared_files/` on the server disk.
* **Low Overhead:** Requires no databases or complex PHP/Node frameworks.

---

## Chapter 7: Local Language Models & Offline AI Assistants

Running an AI assistant offline provides field workers with immediate access to technical manuals, medical diagnoses, and translation help.

### 7.1 Running LLMs on Raspberry Pi 4 CPU
The Broadcom BCM2711 CPU on the Pi 4 has no dedicated neural processing units (NPUs). We configure **Ollama** inside a Docker container using CPU-only inference.
1. **Memory Budgeting:** A 1.5B parameter model (e.g., Qwen-2.5-1.5B) takes approximately 950MB of RAM. This leaves plenty of memory on an 8GB or 4GB Pi for OS cache and communications databases.
2. **Performance metrics:** Expected generation speed on Pi 4 CPU is **~2.5 to 3.8 tokens per second**. While slower than cloud engines, it is completely functional and highly readable.

### 7.2 Preloading Models for Offline Use
Because the server operates entirely disconnected, models must be packaged on an internet-connected device beforehand using `scripts/download_models.sh`.
1. The script downloads the model to a temporary Docker volume.
2. It packages the raw model layers into a compressed tarball (`ollama_models.tar.gz`).
3. On-site admins copy this archive via a USB drive and extract it directly into the local Docker volume directory:
   `/var/lib/docker/volumes/felei_docker_ollama_data/_data/`

---

## Chapter 8: Power Resilience, Telemetry, and Filesystem Protection

Because emergency nodes are often run off-grid via batteries or fluctuating solar arrays, preventing sudden power loss is crucial to block SD card write corruption.

### 8.1 I2C Interface on Raspberry Pi 4
The Pi communicates with the battery management hardware using the I2C (Inter-Integrated Circuit) protocol. 
* **Physical Pins:** SDA (GPIO 2, Pin 3) and SCL (GPIO 3, Pin 5) provide the serial data and clock lines.
* **Driver Activation:** The interface is activated by verifying `dtparam=i2c_arm=on` exists in `/boot/config.txt` and ensuring the `i2c-dev` kernel module is loaded on startup.

### 8.2 Battery Telemetry Daemon (`monitor_ups.py`)
To prevent the OS from corrupting when power drops below the threshold needed for write cycles, we configure a Python daemon:
1. **Query Cycle:** Queries the current-sensor registers (INA219 on I2C address `0x42` or MAX17043 on `0x36`) every 30 seconds.
2. **Safe Shutdown Threshold:** If battery capacity falls below **5.0%**, the script initiates an emergency shutdown procedure:
   `os.system("shutdown -h now")`
   This flushes the filesystem buffers and halts all database transactions safely.
3. **Execution:** Hosted as a persistent service via a Systemd unit config saved to `/etc/systemd/system/felei-ups.service`.

---

## Chapter 9: Decentralized Ad-hoc Mesh Routing via B.A.T.M.A.N.

To expand coverage across a wider disaster zone without relying on telephone networks or internet backbones, multiple Felei EmergencyNet nodes connect in a wireless mesh network.

### 9.1 B.A.T.M.A.N. Advanced Architecture
Instead of using Layer 3 routing (like OSPF or RIP), Felei EmergencyNet uses **B.A.T.M.A.N. Advanced (Better Approach To Mobile Ad-hoc Networking)**.
* **Layer 2 Protocol:** Works entirely at the Ethernet layer (MAC addresses).
* **Virtual Interface:** Emulates a virtual ethernet switch (`bat0`). All nodes in the mesh behave as if they are plugged into the same local physical network switch.
* **Encapsulation Overhead:** To handle the BATMAN routing header, physical interfaces must support an increased Maximum Transmission Unit (MTU) of **1532 bytes**.

### 9.2 Interface Bridge Configuration
```text
          [Node 1: wlan0 (AP)]         [Node 2: wlan0 (AP)]
                   │                            │
             (Local Clients)              (Local Clients)
                   │                            │
             [bat0 Virtual] <=============> [bat0 Virtual]
             [10.10.10.1]    (Mesh Backhaul) [10.10.10.2]
                   │   wlan1 (Ad-hoc)  wlan1    │
                   └───────── / \ ──────────────┘
```

1. **Ad-Hoc Mode (IBSS):** The secondary wireless adapter (`wlan1`) is set to Ad-Hoc mode with a shared ESSID (`FeleiMesh`) on Channel 1.
2. **Dynamic Layer-2 Bridging:** `batman-adv` captures packets from `wlan1`, wraps them in mesh routing headers, and feeds them into the system via `bat0`.
3. **Firewall Trust:** The local UFW firewall configuration is updated to allow all inbound/outbound packets across the virtual `bat0` interface:
   `ufw allow in on bat0`



