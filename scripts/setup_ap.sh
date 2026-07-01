#!/usr/bin/env bash

# ==============================================================================
# Felei EmergencyNet - Episode 2 Wi-Fi Access Point Setup Script
# Target System: Raspberry Pi OS Lite (64-bit)
# Run as: sudo ./setup_ap.sh
# ==============================================================================

# Exit immediately if any command returns a non-zero status
set -euo pipefail

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "[-] ERROR: This script must be run as root (sudo)." >&2
  exit 1
fi

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}====================================================${NC}"
echo -e "${BLUE}    Felei EmergencyNet - Wi-Fi AP Setup (Episode 2)  ${NC}"
echo -e "${BLUE}====================================================${NC}"

# Define Defaults (editable or configurable via parameters)
SSID="Felei-EmergencyNet"
CHANNEL="6"
WPA_PASSPHRASE="emergencyconnect"
DOMAIN="felei.local"
DHCP_START="192.168.10.10"
DHCP_END="192.168.10.150"
SECURITY_ENABLED="true" # Set to false to make the access point open (no password)

# 1. Stop hostapd and dnsmasq services during configuration
echo -e "\n[*] Stopping running network services..."
systemctl stop hostapd || true
systemctl stop dnsmasq || true

# 2. Process hostapd configuration from template
echo -e "\n[*] Step 1: Processing hostapd.conf template..."
TEMPLATE_DIR="$(dirname "$0")/templates"
HOSTAPD_TEMPLATE="${TEMPLATE_DIR}/hostapd.conf.template"
HOSTAPD_CONF="/etc/hostapd/hostapd.conf"

if [ -f "$HOSTAPD_TEMPLATE" ]; then
    if [ "$SECURITY_ENABLED" = "true" ]; then
        # Substitute WPA parameters
        sed -e "s|{{SSID}}|${SSID}|g" \
            -e "s|{{CHANNEL}}|${CHANNEL}|g" \
            -e "s|{{WPA_PASSPHRASE}}|${WPA_PASSPHRASE}|g" \
            "$HOSTAPD_TEMPLATE" > "$HOSTAPD_CONF"
    else
        # Open network config: strip the WPA-specific settings
        sed -e "s|{{SSID}}|${SSID}|g" \
            -e "s|{{CHANNEL}}|${CHANNEL}|g" \
            "$HOSTAPD_TEMPLATE" | grep -v -E "(wpa=2|wpa_passphrase|wpa_key_mgmt|wpa_pairwise|rsn_pairwise)" > "$HOSTAPD_CONF"
    fi
    chmod 600 "$HOSTAPD_CONF"
    echo -e "${GREEN}[+] Generated hostapd config at ${HOSTAPD_CONF}.${NC}"
else
    echo -e "${RED}[-] ERROR: hostapd.conf.template not found!${NC}" >&2
    exit 1
fi

# Point hostapd daemon configuration to the correct file path
if [ -f /etc/default/hostapd ]; then
    sed -i 's|#DAEMON_CONF=""|DAEMON_CONF="/etc/hostapd/hostapd.conf"|' /etc/default/hostapd
    sed -i 's|DAEMON_CONF=""|DAEMON_CONF="/etc/hostapd/hostapd.conf"|' /etc/default/hostapd
fi

# 3. Process dnsmasq configuration from template
echo -e "\n[*] Step 2: Processing dnsmasq.conf template..."
DNSMASQ_TEMPLATE="${TEMPLATE_DIR}/dnsmasq.conf.template"
DNSMASQ_CONF="/etc/dnsmasq.conf"

if [ -f "$DNSMASQ_TEMPLATE" ]; then
    sed -e "s|{{WLAN0_DHCP_START}}|${DHCP_START}|g" \
        -e "s|{{WLAN0_DHCP_END}}|${DHCP_END}|g" \
        -e "s|{{DOMAIN}}|${DOMAIN}|g" \
        "$DNSMASQ_TEMPLATE" > "$DNSMASQ_CONF"
    echo -e "${GREEN}[+] Generated dnsmasq config at ${DNSMASQ_CONF}.${NC}"
else
    echo -e "${RED}[-] ERROR: dnsmasq.conf.template not found!${NC}" >&2
    exit 1
fi

# 4. Enable IPv4 Packet Forwarding (for routing and traffic redirection)
echo -e "\n[*] Step 3: Enabling IPv4 routing forwarding..."
sysctl -w net.ipv4.ip_forward=1
# Make it persistent across boots
if ! grep -q "^net.ipv4.ip_forward=1" /etc/sysctl.conf; then
    echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
fi

# 5. Build iptables NAT routing rules (Masquerade traffic from wlan0 to eth0)
echo -e "\n[*] Step 4: Configuring NAT routing tables..."
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE || true
iptables -A FORWARD -i eth0 -o wlan0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true
iptables -A FORWARD -i wlan0 -o eth0 -j ACCEPT || true

# Install iptables-persistent to save the iptables config
if ! dpkg -s iptables-persistent &>/dev/null; then
    echo "[*] Installing iptables-persistent for saving firewall rules..."
    echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
    echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections
    apt-get install -y iptables-persistent
fi

# Save the routing tables
iptables-save > /etc/iptables/rules.v4

# 6. Unmask and restart services
echo -e "\n[*] Step 5: Booting network services..."
systemctl unmask hostapd
systemctl enable hostapd
systemctl enable dnsmasq

# Restart network interfaces and system daemons
systemctl restart dhcpcd
systemctl restart hostapd
systemctl restart dnsmasq

echo -e "\n${GREEN}====================================================${NC}"
echo -e "${GREEN}      Episode 2 AP Setup Complete!                  ${NC}"
echo -e "${GREEN}      Wi-Fi Network: '${SSID}'                      ${NC}"
echo -e "${GREEN}      Portal Address: http://portal.${DOMAIN}/      ${NC}"
echo -e "${GREEN}====================================================${NC}"
