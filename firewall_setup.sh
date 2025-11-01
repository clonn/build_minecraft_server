#!/bin/bash

# Minecraft Server Firewall Setup Script
# This script configures UFW firewall for Minecraft server

set -e  # Exit on error

# Configuration
MINECRAFT_PORT="25565"
SSH_PORT="22"
RCON_PORT="25575"  # Optional: Remote console port
BEDROCK_PORT="19132"  # Optional: BedrockConnect port

echo "=========================================="
echo "Minecraft Server Firewall Setup"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root or with sudo"
    exit 1
fi

# Check if UFW is installed
if ! command -v ufw &> /dev/null; then
    echo "UFW is not installed. Installing..."
    apt-get update
    apt-get install -y ufw
fi

echo "Current firewall status:"
ufw status
echo ""

# Ask for confirmation
read -p "This will configure firewall rules. Continue? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Setup cancelled."
    exit 0
fi

echo ""
echo "Configuring firewall rules..."
echo ""

# Step 1: Set default policies
echo "1. Setting default policies (deny incoming, allow outgoing)..."
ufw default deny incoming
ufw default allow outgoing
echo "   ✓ Default policies set"
echo ""

# Step 2: Allow SSH (critical to avoid lockout)
echo "2. Allowing SSH (port $SSH_PORT)..."
ufw allow $SSH_PORT/tcp
echo "   ✓ SSH allowed"
echo ""

# Step 3: Allow Minecraft server port
echo "3. Allowing Minecraft server (port $MINECRAFT_PORT)..."
ufw allow $MINECRAFT_PORT/tcp
ufw allow $MINECRAFT_PORT/udp
echo "   ✓ Minecraft ports allowed (TCP & UDP)"
echo ""

# Step 4: Optional - RCON port
read -p "Do you want to enable RCON (remote console) on port $RCON_PORT? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "4. Allowing RCON (port $RCON_PORT)..."
    ufw allow $RCON_PORT/tcp
    echo "   ✓ RCON port allowed"
    echo ""
else
    echo "4. RCON not enabled (skipped)"
    echo ""
fi

# Step 5: Optional - BedrockConnect port
read -p "Do you want to enable BedrockConnect (Bedrock servers) on port $BEDROCK_PORT? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "5. Allowing BedrockConnect (port $BEDROCK_PORT)..."
    ufw allow $BEDROCK_PORT/udp
    echo "   ✓ BedrockConnect port allowed"
    echo ""
else
    echo "5. BedrockConnect not enabled (skipped)"
    echo ""
fi

# Step 6: Optional - Restrict by IP
echo "Do you want to restrict Minecraft access to specific IP addresses?"
read -p "This is recommended for private servers (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "Current rules will be removed and replaced with IP-restricted rules."
    read -p "Enter allowed IP address or CIDR (e.g., 192.168.1.100 or 192.168.1.0/24): " ALLOWED_IP

    if [ ! -z "$ALLOWED_IP" ]; then
        # Remove previous rules
        ufw delete allow $MINECRAFT_PORT/tcp 2>/dev/null || true
        ufw delete allow $MINECRAFT_PORT/udp 2>/dev/null || true

        # Add IP-restricted rules
        ufw allow from $ALLOWED_IP to any port $MINECRAFT_PORT proto tcp
        ufw allow from $ALLOWED_IP to any port $MINECRAFT_PORT proto udp
        echo "   ✓ Minecraft access restricted to $ALLOWED_IP"
    fi
    echo ""
fi

# Step 6: Enable firewall
echo "Enabling firewall..."
ufw --force enable
echo "   ✓ Firewall enabled"
echo ""

# Step 7: Show final status
echo "=========================================="
echo "Firewall Configuration Complete!"
echo "=========================================="
echo ""
echo "Active firewall rules:"
ufw status numbered
echo ""

echo "Important Information:"
echo "  • SSH port $SSH_PORT is open (don't lose access!)"
echo "  • Minecraft port $MINECRAFT_PORT is open (TCP & UDP)"
echo "  • All other incoming connections are blocked"
echo ""
echo "Useful commands:"
echo "  sudo ufw status          - Check firewall status"
echo "  sudo ufw status numbered - Show rules with numbers"
echo "  sudo ufw delete [number] - Delete a specific rule"
echo "  sudo ufw disable         - Disable firewall"
echo "  sudo ufw reload          - Reload firewall rules"
echo ""

# Additional cloud platform reminder
echo "=========================================="
echo "Important: Cloud Platform Users"
echo "=========================================="
echo ""
echo "If you're using a cloud platform (AWS, GCP, Azure, etc.),"
echo "you MUST also configure security groups/firewall rules"
echo "in your cloud provider's console:"
echo ""
echo "  AWS EC2:    Security Groups → Inbound Rules"
echo "  GCP:        VPC → Firewall Rules"
echo "  Azure:      Network Security Groups"
echo "  DigitalOcean: Networking → Firewalls"
echo ""
echo "Required ports to open:"
echo "  • TCP/UDP $MINECRAFT_PORT (Minecraft)"
echo "  • TCP $SSH_PORT (SSH - if remote access needed)"
echo ""

echo "Setup complete! Your Minecraft server firewall is configured."
