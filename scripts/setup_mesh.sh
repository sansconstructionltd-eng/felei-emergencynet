#!/usr/bin/env bash

# ==============================================================================
# Felei EmergencyNet - Episode 8 B.A.T.M.A.N. Advanced Mesh Setup Script
# Target System: Raspberry Pi OS Lite (64-bit)
# Run as: sudo ./setup_mesh.sh <NODE_ID>
# ==============================================================================

# Exit immediately if any command returns a non-zero status
set -euo pipefail

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "[-] ERROR: This script must be run as root (sudo)." >&2
  exit 1
fi

if [ "$#" -ne 1 ]; then
    echo "[-] Usage: sudo ./setup_mesh.sh <NODE_ID>" >&2
    echo "    Example: sudo ./setup_mesh.sh 2" >&2
    exit 1
fi

NODE_ID="$1"
MESH_IF="wlan1" # Defaults to external USB adapter. Set to wlan0 if using onboard chip.
MESH_SSID="FeleiMesh"
MESH_CHAN="1"
MESH_IP="10.10.10.${NODE_ID}"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}====================================================${NC}"
echo -e "${BLUE}     Felei EmergencyNet - Mesh Setup (Episode 8)     ${NC}"
echo -e "${BLUE}====================================================${NC}"
echo -e "[*] Configuring Mesh Node ID:  ${GREEN}${NODE_ID}${NC}"
echo -e "[*] Mesh Wireless Interface:   ${GREEN}${MESH_IF}${NC}"
echo -e "[*] Assigned Mesh IP Address:  ${GREEN}${MESH_IP}/24${NC}"

# 1. Install Batman Advanced tools (batctl)
echo -e "\n[*] Step 1: Installing batctl and loading kernel modules..."
apt-get update
apt-get install -y batctl wireless-tools

# Load the batman-adv kernel module
modprobe batman-adv

# Add to modules to ensure it loads at boot
if ! grep -q "^batman-adv" /etc/modules; then
    echo "batman-adv" >> /etc/modules
fi

# 2. Configure network interface down to edit physical parameters
echo -e "\n[*] Step 2: Configuring ${MESH_IF} to Ad-Hoc/Mesh mode..."
ip link set dev "$MESH_IF" down || {
    echo -e "${RED}[-] ERROR: Wireless interface ${MESH_IF} not found or busy.${NC}" >&2
    exit 1
}

# Set MTU to 1532 to accommodate BATMAN encapsulation overhead (minimum 1532)
ip link set dev "$MESH_IF" mtu 1532

# Configure wireless parameters for Ad-Hoc mesh
iwconfig "$MESH_IF" mode ad-hoc
iwconfig "$MESH_IF" essid "$MESH_SSID"
iwconfig "$MESH_IF" channel "$MESH_CHAN"
iwconfig "$MESH_IF" ap any

# Bring link back up
ip link set dev "$MESH_IF" up

# 3. Join Interface to BATMAN routing engine
echo -e "\n[*] Step 3: Registering ${MESH_IF} to BATMAN advanced..."
batctl routing_algo BATMAN_IV
batctl if add "$MESH_IF"

# 4. Configure Virtual Mesh interface bat0
echo -e "\n[*] Step 4: Booting bat0 virtual interface..."
ip link set dev bat0 down
ip link set dev bat0 mtu 1500 # Reset standard MTU on local layer
ip addr add "${MESH_IP}/24" dev bat0
ip link set dev bat0 up

# 5. Persist configurations on boot (/etc/network/interfaces.d/mesh)
echo -e "\n[*] Step 5: Generating persistent interface templates..."
MESH_AUTO_CONF="/etc/network/interfaces.d/mesh"

cat <<EOF > "$MESH_AUTO_CONF"
# Felei EmergencyNet Mesh configuration
auto $MESH_IF
iface $MESH_IF inet manual
    mtu 1532
    wireless-mode ad-hoc
    wireless-essid $MESH_SSID
    wireless-channel $MESH_CHAN
    wireless-ap any
    pre-up ip link set dev $MESH_IF down
    post-up ip link set dev $MESH_IF up
    post-up batctl if add $MESH_IF

auto bat0
iface bat0 inet static
    address $MESH_IP
    netmask 255.255.255.0
    pre-up modprobe batman-adv
    post-up ip link set dev bat0 up
EOF

# Update UFW firewall to trust the local mesh interface bat0
echo -e "\n[*] Step 6: Updating firewall to trust mesh interface..."
ufw allow in on bat0
ufw allow out on bat0

echo -e "\n${GREEN}====================================================${NC}"
echo -e "${GREEN}      Episode 8 Mesh Setup Complete!                ${NC}"
echo -e "${GREEN}      Mesh SSID: '${MESH_SSID}' (Channel ${MESH_CHAN})   ${NC}"
echo -e "${GREEN}      Interface 'bat0' IP: ${MESH_IP}               ${NC}"
echo -e "${GREEN}====================================================${NC}"
EOF
