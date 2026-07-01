# Felei EmergencyNet - Deployment & Operations Manual
## Volume 4: Field Operations & Community Deployment

---

## Chapter 1: Field Deployment & Hardware Site Planning

For successful operations in disaster areas, proper mechanical and radio placement of the Felei EmergencyNet node is essential to ensure maximum signal range and node stability.

### 1.1 Node Placement & Elevation Sizing
Wi-Fi signals in the 2.4 GHz spectrum degrade rapidly when encountering physical obstacles (foliage, concrete walls, soil berms).

* **Height Above Ground Level (AGL):** Elevating the node significantly increases signal footprint. A node placed 1.5 meters AGL has a practical range of ~40m. Elevating the node to **4.5 to 6 meters AGL** (mounted on a bamboo pole, building roof, or tree branch) expands the coverage radius to **100+ meters** in line-of-sight conditions.
* **Fresnel Zone Clearance:** For mesh links (Node-to-Node), ensure the direct path between antennas is free of obstacles. At 100 meters distance, the radius of the first Fresnel zone is approximately 1.7 meters. Keep the link path elevated above trees and vehicles.

### 1.2 Solar Panel Azimuth & Tilt Orientation
To maintain 24/7 continuous operation, solar panels must collect maximum irradiance.
1. **Tilt Angle:** Set the tilt angle of the solar panel relative to the horizontal. As a rule of thumb, the tilt angle should match the local latitude:
   * *Example:* In Sierra Leone (Latitude \(\approx 8.5^\circ\text{ N}\)), set the panel to a tilt of **\(10^\circ\) to \(15^\circ\)** facing **South** to allow rainwater to wash off dust while optimizing solar collection.
2. **Azimuth Angle:** Face the panel directly due **South** in the Northern Hemisphere (or due **North** in the Southern Hemisphere).
3. **Shading Mitigation:** Even a tiny shadow covering \(5\%\) of a solar panel's surface can reduce its power output by over \(50\%\) due to serial cell layouts. Mount panels completely clear of overhanging trees or wires.

---

## Chapter 2: Community Onboarding & User Instruction Leaflet

The platform is designed to require minimal training for end-users. Below is the standard protocol for introducing the system to local communities.

```text
                  +-----------------------------------+
                  |      Step 1: Connect to Wi-Fi     |
                  |     SSID: Felei-EmergencyNet      |
                  +-----------------+-----------------+
                                    |
                                    v
                  +-----------------------------------+
                  |     Step 2: Launch Web Browser    |
                  |       Go to: http://felei.local   |
                  +-----------------+-----------------+
                                    |
                                    v
                  +-----------------+-----------------+
                  |      Step 3: Access Services      |
                  |   [Chat]   [Voice]   [Maps]  [AI] |
                  +-----------------------------------+
```

### 2.1 Basic Client Connection Steps
1. **Network Discovery:** Instruct users to open their mobile device's Wi-Fi settings and select the network named **`Felei-EmergencyNet`**.
2. **Web Portal Access:** Once connected, open any browser (Chrome, Safari, Firefox) and navigate to **`http://felei.local`** (or `http://192.168.10.1`). The landing dashboard loads instantly.
3. **Registering a Chat Account:** Click **Secure Chat** to load the Element login page. Users click "Register" and create a local username and password. No email verification is requested.
4. **Voice Setup:** Click **Voice Portal** to open the Mumble system guide, which provides local download links to the Mumble app and auto-fills connection parameters.

---

## Chapter 3: Field Diagnostics & Troubleshooting

When a node experiences degradation, field operators utilize this guide to perform rapid recovery.

### 3.1 Flowchart Diagnostic Checklist
1. **LED Status Check:**
   * Pi Power LED (Red): Solid red indicates clean 5V power. Flashing red indicates under-voltage (< 4.63V), warning of UPS battery exhaustion.
   * Pi Act LED (Green): Intermittent flashing indicates storage read/write cycles.
2. **Service Verification Command:**
   Connect via SSH on port 22 and run:
   ```bash
   # Verify that all server containers are active
   docker-compose -f /var/felei/software/server/docker/docker-compose.yml ps
   ```
3. **Mesh Telemetry Diagnostics:**
   To check active neighbor links in the BATMAN mesh network:
   ```bash
   # List all active neighbor nodes seen by the wireless card
   batctl o
   ```
4. **Reviewing Battery Telemetry Logs:**
   If the node shuts down unexpectedly, check the telemetry daemon log file:
   ```bash
   tail -n 50 /var/log/felei-ups.log
   ```
