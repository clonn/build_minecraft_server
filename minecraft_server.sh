#!/bin/bash

# Minecraft Server Installation and Startup Script
# This script downloads, installs, and starts a Minecraft server

set -e  # Exit on error

# Configuration
MINECRAFT_VERSION="1.21.4"  # Change this to desired version
SERVER_DIR="$HOME/minecraft_server"
MIN_RAM="1024M"  # Minimum RAM allocation
MAX_RAM="6144M"  # Maximum RAM allocation

echo "=========================================="
echo "Minecraft Server Setup Script"
echo "=========================================="
echo ""
echo "Configuration:"
echo "  Version: $MINECRAFT_VERSION"
echo "  Directory: $SERVER_DIR"
echo "  RAM: ${MIN_RAM} - ${MAX_RAM}"
echo ""

# Create server directory
if [ ! -d "$SERVER_DIR" ]; then
    echo "Creating server directory..."
    mkdir -p "$SERVER_DIR"
else
    echo "Server directory already exists."
fi

cd "$SERVER_DIR"

# Download server jar if not exists
SERVER_JAR="server.jar"
if [ ! -f "$SERVER_JAR" ]; then
    echo ""
    echo "Downloading Minecraft Server $MINECRAFT_VERSION..."
    DOWNLOAD_URL="https://piston-data.mojang.com/v1/objects/145ff0858209bcfc164859ba735d4199aafa1eea/server.jar"

    # Note: The URL above is for version 1.21.1. For other versions, visit:
    # https://www.minecraft.net/en-us/download/server

    wget -O "$SERVER_JAR" "$DOWNLOAD_URL"
    echo "Download complete!"
else
    echo "Server jar already exists, skipping download."
fi

# Accept EULA
if [ ! -f "eula.txt" ]; then
    echo ""
    echo "Accepting Minecraft EULA..."
    echo "By running this script, you agree to the Minecraft End User License Agreement"
    echo "See: https://www.minecraft.net/en-us/eula"
    echo "eula=true" > eula.txt
else
    # Make sure EULA is accepted
    if ! grep -q "eula=true" eula.txt; then
        echo "eula=true" > eula.txt
    fi
fi

# Create server.properties with basic settings if not exists
if [ ! -f "server.properties" ]; then
    echo ""
    echo "Creating default server.properties..."
    cat > server.properties << EOF
#Minecraft server properties
server-port=25565
gamemode=survival
difficulty=normal
max-players=20
online-mode=true
pvp=true
level-name=world
motd=A Minecraft Server
EOF
fi

# Create start script
echo ""
echo "Creating start script..."
cat > start.sh << EOF
#!/bin/bash
java -Xms${MIN_RAM} -Xmx${MAX_RAM} -jar server.jar nogui
EOF
chmod +x start.sh

# Create screen start script
cat > start_screen.sh << EOF
#!/bin/bash
echo "Starting Minecraft server in screen session..."
echo "Use 'screen -r minecraft' to attach to the server console"
echo "Use 'Ctrl+A then D' to detach from screen"
screen -dmS minecraft ./start.sh
echo "Server started in background!"
echo ""
echo "Useful commands:"
echo "  screen -r minecraft  - Attach to server console"
echo "  screen -ls           - List screen sessions"
EOF
chmod +x start_screen.sh

echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "Server location: $SERVER_DIR"
echo ""
echo "To start the server:"
echo "  1. Direct start (foreground):"
echo "     cd $SERVER_DIR && ./start.sh"
echo ""
echo "  2. Background start (with screen):"
echo "     cd $SERVER_DIR && ./start_screen.sh"
echo ""
echo "Configuration files:"
echo "  - server.properties: Server settings"
echo "  - eula.txt: EULA agreement"
echo "  - start.sh: Start script"
echo "  - start_screen.sh: Background start script"
echo ""
echo "Default server port: 25565"
echo ""

# Ask if user wants to start now
read -p "Do you want to start the server now in background? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "Starting server..."
    ./start_screen.sh
    echo ""
    echo "Server is starting! Please wait a moment for it to fully start."
    echo "Check status with: screen -r minecraft"
fi

echo ""
echo "Setup complete!"
