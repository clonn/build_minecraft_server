#!/bin/bash

# Ubuntu Minecraft Server Dependencies Installation Script
# This script installs all necessary dependencies for running a Minecraft server

set -e  # Exit on error

echo "=========================================="
echo "Minecraft Server - Ubuntu Setup Script"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root or with sudo"
    exit 1
fi

echo "Updating package lists..."
apt-get update

echo ""
echo "Installing Java (OpenJDK 21)..."
echo "Java 21 is required for Minecraft 1.21+"
apt-get install -y openjdk-21-jre-headless

echo ""
echo "Installing additional utilities..."
apt-get install -y \
    wget \
    curl \
    screen \
    git \
    nano \
    htop

echo ""
echo "Verifying Java installation..."
java -version

echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "Installed packages:"
echo "  - OpenJDK 21 JRE"
echo "  - wget & curl (for downloading)"
echo "  - screen (for background server)"
echo "  - git (version control)"
echo "  - nano & htop (utilities)"
echo ""
echo "You can now run the Minecraft server installation script."
echo ""
