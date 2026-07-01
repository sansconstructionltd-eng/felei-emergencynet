#!/usr/bin/env bash

# ==============================================================================
# Felei EmergencyNet - Episode 1 Setup & Hardening Script
# Target System: Raspberry Pi OS Lite (64-bit)
# Run as: sudo ./setup_pi.sh
# ==============================================================================

# Exit immediately if any command returns a non-zero status
set -euo pipefail

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "[-] ERROR: This script must be run as root (sudo)." >&2
  exit 1
fi

# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}====================================================${NC}"
echo -e "${BLUE}       Felei EmergencyNet - Server Bootstrapper     ${NC}"
echo -e "${BLUE}====================================================${NC}"

# Define Defaults
ETH0_IP="192.168.1.200"
ETH0_ROUTER="192.168.1.1"
ETH0_DNS="192.168.1.1"
WLAN0_IP="192.168.10.1"
SSH_PORT="22"
TARGET_USER=${SUDO_USER:-felei}

echo -e "[*] Target Administrator User: ${GREEN}${TARGET_USER}${NC}"
echo -e "[*] Ethernet Interface Configuration IP: ${GREEN}${ETH0_IP}${NC}"
echo -e "[*] Wireless Access Point Interface IP:  ${GREEN}${WLAN0_IP}${NC}"
echo -e "[*] SSH Port configuration:             ${GREEN}${SSH_PORT}${NC}"

# 1. Update Package Database and Upgrade System
echo -e "\n[*] Step 1: Upgrading OS packages..."
apt-get update
apt-get upgrade -y

# 2. Install Essential Tools
echo -e "\n[*] Step 2: Installing core packages (UFW, Git, Docker, System utilities)..."
apt-get install -y \
    ufw \
    curl \
    git \
    docker.io \
    docker-compose \
    htop \
    fail2ban \
    dnsmasq \
    hostapd \
    iptables

# 3. Apply DHCPCD configurations from template
echo -e "\n[*] Step 3: Configuring static network interfaces..."
TEMPLATE_DIR="$(dirname "$0")/templates"
DHCPCD_TEMPLATE="${TEMPLATE_DIR}/dhcpcd.conf.template"

if [ -f "$DHCPCD_TEMPLATE" ]; then
    # Create config by replacing placeholders
    sed -e "s|{{ETH0_IP}}|${ETH0_IP}|g" \
        -e "s|{{ETH0_ROUTER}}|${ETH0_ROUTER}|g" \
        -e "s|{{ETH0_DNS}}|${ETH0_DNS}|g" \
        -e "s|{{WLAN0_IP}}|${WLAN0_IP}|g" \
        "$DHCPCD_TEMPLATE" > /etc/dhcpcd.conf
    echo -e "${GREEN}[+] /etc/dhcpcd.conf updated successfully.${NC}"
else
    echo -e "${RED}[-] Warning: dhcpcd.conf.template not found. Network config skipped.${NC}"
fi

# 4. Hardening SSH Configuration
echo -e "\n[*] Step 4: Applying secure SSH parameters..."
SSHD_TEMPLATE="${TEMPLATE_DIR}/sshd_config.template"

if [ -f "$SSHD_TEMPLATE" ]; then
    sed -e "s|{{SSH_PORT}}|${SSH_PORT}|g" \
        "$SSHD_TEMPLATE" > /etc/ssh/sshd_config
    
    # Reload SSH to apply changes safely (without breaking existing connection)
    systemctl restart sshd || systemctl restart ssh
    echo -e "${GREEN}[+] Hardened SSH configuration applied on port ${SSH_PORT}.${NC}"
else
    echo -e "${RED}[-] Warning: sshd_config.template not found. SSH hardening skipped.${NC}"
fi

# 5. Configuring UFW Firewall Gatekeeper
echo -e "\n[*] Step 5: Configuring system firewall (UFW)..."
ufw --force reset
ufw default deny incoming
ufw default allow outgoing

# Port openings
ufw allow "${SSH_PORT}/tcp"   # SSH management
ufw allow 80/tcp             # HTTP portal dashboard
ufw allow 443/tcp            # HTTPS portal dashboard
ufw allow 8448/tcp           # Matrix federation/client
ufw allow 64738/tcp          # Mumble controller
ufw allow 64738/udp          # Mumble voice
ufw allow 53/udp             # DNS resolver
ufw allow 67/udp             # DHCP broadcast

ufw --force enable
echo -e "${GREEN}[+] UFW Firewall successfully enabled and hardened.${NC}"

# 6. Configure Docker group for the target administrator user
echo -e "\n[*] Step 6: Setting up Docker user access..."
systemctl enable docker
systemctl start docker

if id "$TARGET_USER" &>/dev/null; then
    usermod -aG docker "$TARGET_USER"
    echo -e "${GREEN}[+] Added user '${TARGET_USER}' to the docker group.${NC}"
else
    echo -e "${RED}[-] Warning: Target user '${TARGET_USER}' does not exist. Docker group skip.${NC}"
fi

echo -e "\n${GREEN}====================================================${NC}"
echo -e "${GREEN}      Episode 1 Installation Complete!              ${NC}"
echo -e "${GREEN}      Please reboot your Raspberry Pi to apply.     ${NC}"
echo -e "${GREEN}====================================================${NC}"
