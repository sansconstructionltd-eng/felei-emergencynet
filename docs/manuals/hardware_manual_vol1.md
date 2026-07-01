# Felei EmergencyNet - Hardware Engineering Manual
## Volume 1: Hardware & Power Subsystem

---

## Chapter 1: System Overview & Bill of Materials

### 1.1 Architectural Concept
Felei EmergencyNet is designed as a standalone, portable, deployable emergency communications hub. The device operates under critical constraints:
1. **Grid Independence:** Must run on battery power and recharge via solar panels or low-power generators.
2. **Environmental Hardening:** Operates in high-temperature, high-humidity, and dusty environments (e.g., matching the climate of Sierra Leone).
3. **Local Coverage:** Generates a reliable local Wi-Fi footprint of approximately 50-100 meters radius in open areas.

```text
               +-------------------------------------------------------+
               |                 WEATHERPROOF ENCLOSURE                 |
               |                                                       |
               |   +---------------+               +---------------+   |
SOLAR PANEL -->|-->|  Solar Charger|               |   12V/5V UPS  |   |
               |   +-------+-------+               +-------+-------+   |
               |           |                               |           |
               |           v                               v           |
               |     [LiFePO4 BATTERY] ------------> [Raspberry Pi 4]  |
               |                                           |           |
               |       +-----------------------------------+           |
               |       |           |           |           |           |
               |       v           v           v           v           |
               |    [Wi-Fi]     [OLED]       [GPS]      [USB Mic]      |
               +-------------------------------------------------------+
```

### 1.2 Master Bill of Materials (BOM)
Below is the default hardware list for compiling a standard Felei EmergencyNet portable server unit.

| Ref ID | Item Name | Specifications / Requirements | Qty | Target Cost (USD) | Purpose |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **HW-01** | Raspberry Pi 4 Model B | 8GB LPDDR4 recommended (4GB minimum) | 1 | $75.00 | Main application server & services gateway |
| **HW-02** | MicroSD Card | 128GB Class 10 U3 A2 (SanDisk Extreme or similar) | 1 | $18.00 | OS storage, local AI models, map databases |
| **HW-03** | UPS Battery HAT | Waveshare UPS HAT (B) or Geekworm UPS board | 1 | $35.00 | Provides clean power handoff and battery management |
| **HW-04** | Battery Pack | 18650 Li-ion cells (3.7V 3000mAh, unprotected) | 4 | $24.00 | Battery backup storage (approx. 12000mAh total) |
| **HW-05** | GPS Expansion USB | U-blox7 or U-blox8 USB GPS dongle | 1 | $12.00 | Provides localized NMEA coordinate feeds & NTP time synchronization |
| **HW-06** | Enclosure | IP67 Waterproof Hard Plastic Case (Pelican 1040 Micro style) | 1 | $25.00 | Protects electronics from dust, moisture, and impact |
| **HW-07** | Custom I/O Ports | Waterproof RJ45 & USB-C chassis mount pass-throughs | 2 | $15.00 | Extends external communication & power lines without opening case |
| **HW-08** | Cooling | 5V DC low-profile brushless cooling fan & heatsinks | 1 | $8.00 | Thermal throttling prevention under high load |
| **Total** | | | | **$212.00** | |

---

## Chapter 2: Power Subsystem Design & Solar Budgeting

Because the EmergencyNet server is intended to run continuously in off-grid disaster zones, precise power budgeting is critical to prevent system brownouts.

### 2.1 Power Consumption Breakdown
Let us establish the load profile of a Raspberry Pi 4 running our complete suite (Matrix Synapse, Murmur, SQLite, local maps, and localized LLM inference tasks).

| System State | CPU Load | Active Modules | Volts (V) | Current (A) | Power (W) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Idle** | < 5% | Base Linux kernel, local routing | 5.1 | 0.6 | 3.06 |
| **Active Comm** | 20-30% | Matrix Synapse API calls, active voice streams | 5.1 | 1.1 | 5.61 |
| **AI Inference** | 90-100% | Ollama local model execution (CPU inference) | 5.1 | 2.4 | 12.24 |
| **Average Load** | **~25%** | **Typical operational state over 24 hours** | **5.1** | **0.95** | **4.85** |

### 2.2 Battery Backup Autonomy Calculation
We use 4 x 18650 lithium cells configured in parallel (1S4P) at \(3.7\text{V}\) with a combined capacity of \(12,000\text{mAh}\) (\(12\text{Ah}\)).

1. **Total Available Energy (\(E_{\text{batt}}\)):**
   \[
   E_{\text{batt}} = \text{Voltage} \times \text{Capacity} = 3.7\text{ V} \times 12\text{ Ah} = 44.4\text{ Wh}
   \]

2. **System Efficiency Loss:**
   Assuming the UPS boost converter is \(85\%\) efficient:
   \[
   E_{\text{usable}} = 44.4\text{ Wh} \times 0.85 = 37.74\text{ Wh}
   \]

3. **Autonomy Duration (Worst-Case Continuous Load at 4.85W average):**
   \[
   T_{\text{autonomy}} = \frac{E_{\text{usable}}}{P_{\text{avg}}} = \frac{37.74\text{ Wh}}{4.85\text{ W}} \approx 7.78\text{ hours}
   \]

> [!NOTE]
> During active local AI inference (running at 12.24W), the battery autonomy drops to approximately **3.08 hours** if unsupported by external power.

### 2.3 Solar Recharge Sizing
To achieve full continuous autonomy (24/7/365 operation), the solar panel must provide enough energy during daylight hours to power the system *and* completely recharge the battery.

* **Daily Energy Consumption:**
  \[
  E_{\text{day}} = P_{\text{avg}} \times 24\text{ hours} = 4.85\text{ W} \times 24 = 116.4\text{ Wh}
  \]
* **Solar Insolation (Equivalent Sun Hours):**
  Assuming a conservative average of **5.0 Peak Sun Hours** per day (standard for tropical regions like Sierra Leone):
  \[
  P_{\text{solar required}} = \frac{E_{\text{day}}}{\text{Sun Hours} \times \text{Efficiency Loss}} = \frac{116.4\text{ Wh}}{5.0\text{ h} \times 0.70} \approx 33.25\text{ W}
  \]
  
Therefore, a minimum **35W to 40W Solar Panel** coupled with a standard MPPT/PWM charge controller is required for permanent autonomous deployment.

---

## Chapter 3: Physical Enclosure & Thermal Hardening

### 3.1 Environmental Hardening Specifications
The unit must survive and operate under extreme field conditions.

* **Dust & Moisture Protection:** IP67 standard. The case is sealed, but when active, it must vent heat. We configure a physical internal circulation loop or passive internal thermal block coupling to transfer heat to the outer case shell.
* **Ambient Thermal Load:** Operating ambient temperature ranges from \(0^\circ\text{C}\) to \(45^\circ\text{C}\).

### 3.2 Thermal Dissipation Strategy
Since a Raspberry Pi 4 starts thermal throttling at \(80^\circ\text{C}\) and throttles aggressively at \(85^\circ\text{C}\), active thermal mitigation is mandatory.

```text
               +--------------------------------------+
               |          IP67 Pelican Case           |
               |                                      |
               |       [Internal Fan Circulation]     |
               |                   |                  |
               |                   v                  |
               |     +--------------------------+     |
               |     |  Aluminium Heat Block    |     |
               |     +--------------------------+     |
               |                   |                  |
               |                   v                  |
               |        [Raspberry Pi 4 CPU]          |
               |                   |                  |
               |                   v                  |
               |      [Thermal Interface Material]    |
               |                   |                  |
               |                   v                  |
               |          Case Aluminium Plate        |
               +--------------------------------------+
```

1. **Internal Heatsink Mounting:** Deploy high-profile copper or aluminium heatsinks directly to the Broadcom BCM2711 CPU.
2. **Thermal Conduction block:** Mount a thermal block (e.g. gap pad) connecting the primary heatsink directly to an external aluminium plate integrated into the wall of the plastic case. This allows the heat to radiate externally without compromising the IP67 moisture seal.
