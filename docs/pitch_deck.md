# Felei EmergencyNet - Humanitarian Pitch Deck
**Topic:** Portable, Secure, Offline Emergency Communications & AI Platform
**Target Audience:** NGOs, Disaster Management Agencies, and Field Operators

---

## Slide 1: Cover & Vision
### [FELEI EmergencyNet]
**Subtitle:** A portable, secure emergency communications network that works without the Internet.
* **Visual:** Minimalist logo of a glowing broadcast antenna node emitting clean concentric radio waves, combined with a cryptographic shield on a rugged field case.
* **Key Message:** Restoring communication within minutes of a disaster, grid outage, or remote field deployment.

---

## Slide 2: The Critical Challenge
### [The Offline Communication Crisis]
* **The Problem:** In natural disasters, conflict zones, or remote regions (such as rural areas in Sierra Leone), telecommunications infrastructure (cellular, internet) is often damaged, disabled, or non-existent.
* **The Impact:** Disaster response teams, medical personnel, and local communities are isolated. Decision-making is blind, and coordination is paralyzed.
* **NGO Bottleneck:** Deploying commercial satellite or cellular trailer hubs is slow, expensive ($10k+ per node), and requires specialized radio engineers.

---

## Slide 3: The Felei Solution
### [Felei EmergencyNet Hub]
* **The Concept:** A portable, battery-powered Raspberry Pi-based server container that creates an immediate, local offline Wi-Fi footprint.
* **Zero Infrastructure Required:** Nearby users connect their standard smartphones, tablets, or laptops directly to the local hotspot. No mobile apps installation or internet required to get started.
* **Features:** End-to-end encrypted messaging, Push-to-Talk voice channels, offline Leaflet GIS maps, and localized AI query assistants.

---

## Slide 4: Core Software Stack
### [Humanitarian-Focused Features]
1. **Secure Chat:** Local Matrix Synapse engine with Element client, enabling end-to-end encrypted incident reporting and team coordination.
2. **PTT Voice:** Low-latency Mumble audio server supporting sub-100ms voice communications for search-and-rescue teams.
3. **Offline GIS Maps:** Leaflet.js client loaded over local HTTP proxy, rendering pre-cached local map directories (OSM) down to street level.
4. **Local AI Assistant:** High-performance, quantized Qwen-2.5-1.5B LLM running locally on CPU, answering first-aid and technical triage questions.

---

## Slide 5: The Mesh Backhaul Extension
### [Decentralized Mesh Networks]
* **Dynamic Scaling:** Nodes communicate peer-to-peer using B.A.T.M.A.N. Advanced (Layer-2 routing).
* **Self-Healing Topology:** If Node A loses line of sight, packets are automatically rerouted through Node B and Node C.
* **Grid Independence:** Each node operates independently using low-power solar panel arrays and integrated UPS battery packs.

---

## Slide 6: Cost Sizing (BOM)
### [Rapid Scalability at Low Cost]
* **Budget per Node:** Approximately **$212 USD** utilizing off-the-shelf components:
  * Raspberry Pi 4 (8GB RAM): $75
  * Waveshare UPS Battery HAT + 18650 cells: $59
  * IP67 Waterproof Hard Enclosure Case: $25
  * Open-source software stack: $0 (Free, MIT/Apache licensed)
* **Comparison:** Commercial field routers cost between $5,000 and $15,000. Felei EmergencyNet allows NGOs to deploy **25 to 70 nodes** for the price of one single commercial unit.

---

## Slide 7: Next Phase & Roadmap
### [Scaling Felei EmergencyNet]
* **Phase 1 (Completed):** Core single-node system, security hardening, access point, E2EE chat, voice server, maps, local AI preloading, and batman-adv mesh routing.
* **Phase 2 (Proposed):** Custom PCB power HAT layouts, integrated LoRa long-range telemetry modules, and field testing in remote community clinics.
* **Call to Action:** Partner with Felei Tech to build pilot deployment packages for disaster response simulations.
