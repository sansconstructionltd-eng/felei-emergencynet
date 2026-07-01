# Felei EmergencyNet

**Felei EmergencyNet** is a portable, secure, offline emergency communications and local AI platform powered by a Raspberry Pi 4. It acts as an offline communications hub, allowing smartphones, laptops, and tablets to connect over a local Wi-Fi network to chat securely, sync offline maps, share files, use local voice channels, and run offline artificial intelligence.

---

## 🏗️ System Architecture

```mermaid
graph TD
    subgraph Client Devices [Local Clients]
        AP[Android Phone]
        IP[iPhone]
        LP[Laptop]
    end

    subgraph FeleiServer [Felei EmergencyNet Hub / Raspberry Pi 4]
        AP_Service[Wi-Fi Access Point / Hostapd]
        Web_Dash[Local Web Portal / React]
        FastAPI_Gateway[REST API Gateway / Python]
        
        subgraph Services [Local Services Dockerized]
            Matrix[Synapse / Matrix Encrypted Chat]
            Mumble[Murmur / Voice Server]
            Ollama[Ollama / Local 1.5B-3B LLM]
            MapServer[OpenStreetMap Offline Tiles]
            Storage[Local Shared Storage]
        end
        
        DB[(SQLite / Local Sync DB)]
        FW[UFW Firewall Security]
    end

    %% Network Connections
    Client Devices <-->|Wi-Fi Local Network| AP_Service
    AP_Service <--> FW
    FW <--> Web_Dash
    FW <--> FastAPI_Gateway
    
    %% Internal Server Connections
    FastAPI_Gateway <--> Matrix
    FastAPI_Gateway <--> Mumble
    FastAPI_Gateway <--> Ollama
    FastAPI_Gateway <--> MapServer
    FastAPI_Gateway <--> Storage
    FastAPI_Gateway <--> DB
```

---

## 📁 Repository Directory Layout

This workspace contains all engineering files, code, documentation, and training guides:

```text
felei_emergencynet/
├── docs/                      # Project documentation and visuals
│   ├── manuals/               # Complete multi-volume engineering manuals
│   └── images/                # Diagrams, wireframes, and screenshots
├── hardware/                  # Hardware engineering files
│   ├── cad/                   # 3D enclosure concepts (STEP/STL files)
│   └── pcb/                   # Custom battery HAT or circuit schematics
├── software/                  # Source code directories
│   ├── flutter/               # Flutter mobile app (Android/iOS)
│   └── server/                # Python backend & services configuration
│       ├── ai/                # Offline LLM prompt templates & scripts
│       ├── docker/            # Docker Compose & service definitions
│       ├── matrix/            # Matrix Synapse configurations
│       ├── mqtt/              # MQTT broker broker configs & topics
│       ├── voice/             # Mumble server (murmur) config
│       └── web/               # React local administrator dashboard
├── scripts/                   # Workspace bootstrap and installation helper scripts
│   └── templates/             # Network and system configurations templates
├── deployment/                # Scripts & guides for deployment (Ansible/Docker)
├── training/                  # Training materials, lab guides, slides
├── tests/                     # Verification test suites & validation scripts
└── README.md                  # Master project document (this file)
```

---

## 🚀 Episode Roadmap

This project is built incrementally:

1. **Episode 1: Preparing Raspberry Pi OS Lite** - OS installation, static IP setup, firewall configuration, SSH hardening.
2. **Episode 2: Creating a Wi-Fi Access Point** - Transforming the Raspberry Pi into a local, standalone wireless hotspot.
3. **Episode 3: Building the Secure Chat** - Deploying the Matrix Synapse chat server and client interfaces.
4. **Episode 4: Voice Communication** - Setting up a low-latency voice server (Mumble) for Push-to-Talk communication.
5. **Episode 5: Offline File Sharing & Maps** - Offline local mapping (OpenStreetMap) and storage configuration.
6. **Episode 7: Battery, Solar & UPS** - Designing the portable power budget, enclosure, and charging loop.
7. **Episode 8: Mesh Networking** - Linking multiple Pi nodes using B.A.T.M.A.N. advanced mesh routing.
