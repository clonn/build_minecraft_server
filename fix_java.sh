#!/bin/bash

# Java Version Fix Script
# This script upgrades Java to version 21 for Minecraft 1.21+

set -e  # Exit on error

echo "=========================================="
echo "Java Version Fix for Minecraft 1.21+"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root or with sudo"
    exit 1
fi

echo "Current Java version:"
java -version 2>&1 || echo "Java not found"
echo ""

echo "Minecraft 1.21+ requires Java 21"
echo "This script will install OpenJDK 21"
echo ""

read -p "Continue with Java 21 installation? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 0
fi

echo ""
echo "Updating package lists..."
apt-get update

echo ""
echo "Installing OpenJDK 21..."
apt-get install -y openjdk-21-jre-headless

echo ""
echo "Setting Java 21 as default..."
update-alternatives --set java /usr/lib/jvm/java-21-openjdk-amd64/bin/java 2>/dev/null || true

echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "New Java version:"
java -version

echo ""
echo "You can now start your Minecraft server:"
echo "  cd ~/minecraft_server"
echo "  ./start.sh"
echo ""
