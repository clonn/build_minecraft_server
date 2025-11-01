#!/bin/bash

# Minecraft Bedrock Dedicated Server Installation Script
# For Switch, Xbox, PlayStation, and Mobile players

set -e  # Exit on error

# Configuration
BEDROCK_VERSION="1.21.50.07"  # Latest Bedrock version
BEDROCK_DIR="$HOME/bedrock_server"
BEDROCK_PORT="19132"
DOWNLOAD_URL="https://minecraft.azureedge.net/bin-linux/bedrock-server-${BEDROCK_VERSION}.zip"

echo "=========================================="
echo "Minecraft Bedrock Server Setup"
echo "=========================================="
echo ""
echo "This installs Minecraft Bedrock Dedicated Server"
echo "Compatible with: Switch, Xbox, PlayStation, Mobile, Windows 10/11"
echo ""
echo "Configuration:"
echo "  Version: ${BEDROCK_VERSION}"
echo "  Directory: ${BEDROCK_DIR}"
echo "  Port: ${BEDROCK_PORT} (UDP)"
echo ""

# Check for required tools
if ! command -v unzip &> /dev/null; then
    echo "Installing unzip..."
    sudo apt-get update
    sudo apt-get install -y unzip
fi

if ! command -v wget &> /dev/null; then
    echo "Installing wget..."
    sudo apt-get install -y wget
fi

# Create directory
if [ ! -d "$BEDROCK_DIR" ]; then
    echo "Creating Bedrock server directory..."
    mkdir -p "$BEDROCK_DIR"
else
    echo "Bedrock server directory already exists."
fi

cd "$BEDROCK_DIR"

# Download Bedrock server
SERVER_ZIP="bedrock-server-${BEDROCK_VERSION}.zip"
if [ ! -f "bedrock_server" ]; then
    echo ""
    echo "Downloading Minecraft Bedrock Server ${BEDROCK_VERSION}..."
    echo "This may take a few minutes..."

    if wget -O "$SERVER_ZIP" "$DOWNLOAD_URL" 2>/dev/null; then
        echo "Download complete!"
        echo ""
        echo "Extracting files..."
        unzip -o "$SERVER_ZIP"
        rm "$SERVER_ZIP"
        echo "Extraction complete!"
    else
        echo ""
        echo "⚠ Automatic download failed!"
        echo ""
        echo "Please manually download the Bedrock server:"
        echo "1. Visit: https://www.minecraft.net/en-us/download/server/bedrock"
        echo "2. Download the Ubuntu Server Software"
        echo "3. Upload to: ${BEDROCK_DIR}"
        echo "4. Extract: unzip bedrock-server-*.zip"
        exit 1
    fi
else
    echo "Bedrock server already exists, skipping download."
fi

# Set executable permissions
chmod +x bedrock_server

# Backup default config
if [ -f "server.properties" ] && [ ! -f "server.properties.backup" ]; then
    cp server.properties server.properties.backup
fi

# Configure server.properties
echo ""
echo "Configuring server.properties..."
cat > server.properties << EOF
server-name=Minecraft Bedrock Server
gamemode=survival
difficulty=normal
allow-cheats=false
max-players=10
online-mode=true
allow-list=false
server-port=${BEDROCK_PORT}
server-portv6=${BEDROCK_PORT}
view-distance=32
tick-distance=4
player-idle-timeout=30
max-threads=8
level-name=Bedrock level
level-seed=
default-player-permission-level=member
texturepack-required=false
content-log-file-enabled=false
compression-threshold=1
server-authoritative-movement=server-auth
player-movement-score-threshold=20
player-movement-distance-threshold=0.3
player-movement-duration-threshold-in-ms=500
correct-player-movement=false
server-authoritative-block-breaking=false
EOF

echo "✓ server.properties configured"

# Create start script
echo ""
echo "Creating start script..."
cat > start.sh << 'EOF'
#!/bin/bash
LD_LIBRARY_PATH=. ./bedrock_server
EOF
chmod +x start.sh

# Create screen start script
cat > start_screen.sh << 'EOF'
#!/bin/bash
echo "Starting Bedrock server in screen session..."
echo "Use 'screen -r bedrock-server' to attach to the console"
echo "Use 'Ctrl+A then D' to detach from screen"

# Check if already running
if screen -list | grep -q "bedrock-server"; then
    echo "⚠ Bedrock server is already running!"
    echo "Use 'screen -r bedrock-server' to attach"
    exit 1
fi

screen -dmS bedrock-server ./start.sh
sleep 2

if screen -list | grep -q "bedrock-server"; then
    echo "✓ Bedrock server started in background!"
    echo ""
    echo "Useful commands:"
    echo "  screen -r bedrock-server  - Attach to server console"
    echo "  screen -ls                - List screen sessions"
else
    echo "✗ Failed to start server. Check for errors."
    exit 1
fi
EOF
chmod +x start_screen.sh

# Create systemd service
cat > bedrock-server.service << EOF
[Unit]
Description=Minecraft Bedrock Dedicated Server
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=${BEDROCK_DIR}
ExecStart=${BEDROCK_DIR}/bedrock_server
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "✓ Start scripts created"
echo ""

echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "Bedrock server location: ${BEDROCK_DIR}"
echo ""
echo "IMPORTANT: Firewall Setup"
echo "-------------------------"
echo "Bedrock server requires port ${BEDROCK_PORT}/UDP to be open."
echo ""
echo "Open the port with:"
echo "  sudo ufw allow ${BEDROCK_PORT}/udp"
echo ""
echo "Starting Bedrock Server:"
echo "------------------------"
echo "  1. Direct start (foreground):"
echo "     cd ${BEDROCK_DIR} && ./start.sh"
echo ""
echo "  2. Background start (with screen) - RECOMMENDED:"
echo "     cd ${BEDROCK_DIR} && ./start_screen.sh"
echo ""
echo "  3. As a system service:"
echo "     sudo cp ${BEDROCK_DIR}/bedrock-server.service /etc/systemd/system/"
echo "     sudo systemctl daemon-reload"
echo "     sudo systemctl enable bedrock-server"
echo "     sudo systemctl start bedrock-server"
echo ""
echo "Server Management:"
echo "-----------------"
echo "  Attach to console:  screen -r bedrock-server"
echo "  Detach (keep running): Ctrl+A then D"
echo "  Stop server: (in console) stop"
echo "  View logs:          tail -f ${BEDROCK_DIR}/logs/latest.log"
echo ""
echo "How to Connect:"
echo "==============="
echo ""
echo "On Switch/Xbox/PlayStation/Mobile:"
echo "1. Open Minecraft Bedrock Edition"
echo "2. Go to 'Play'"
echo "3. Go to 'Servers' tab"
echo "4. Scroll down and click 'Add Server'"
echo "5. Enter:"
echo "   Server Name: My Server"
echo "   Server Address: $(curl -s ifconfig.me || echo "YOUR_SERVER_IP")"
echo "   Port: ${BEDROCK_PORT}"
echo "6. Click 'Save' and then 'Join Server'"
echo ""
echo "Configuration:"
echo "-------------"
echo "Edit server settings: nano ${BEDROCK_DIR}/server.properties"
echo "Edit allowlist: nano ${BEDROCK_DIR}/allowlist.json"
echo "Edit permissions: nano ${BEDROCK_DIR}/permissions.json"
echo ""

# Check if port is already in use
if sudo ss -tulpn 2>/dev/null | grep -q ":${BEDROCK_PORT}"; then
    echo "⚠ WARNING: Port ${BEDROCK_PORT} is already in use!"
    echo "This might be BedrockConnect or another service."
    echo "You may need to:"
    echo "  1. Stop BedrockConnect: screen -r bedrock -X quit"
    echo "  2. Or change Bedrock server port in server.properties"
    echo ""
fi

# Ask if user wants to start now
read -p "Do you want to start Bedrock server now in background? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "Starting Bedrock server..."
    ./start_screen.sh
    echo ""
    echo "Server is starting! Wait a few seconds, then check status:"
    echo "  screen -r bedrock-server"
    echo ""
    echo "Press Ctrl+A then D to detach from screen"
fi

echo ""
echo "Next Steps:"
echo "1. Open firewall: sudo ufw allow ${BEDROCK_PORT}/udp"
echo "2. Get server IP: curl ifconfig.me"
echo "3. Connect from your console/mobile device"
echo ""
echo "For Switch players:"
echo "  Just add the server directly in Minecraft (no DNS needed!)"
echo ""
echo "Setup complete!"
