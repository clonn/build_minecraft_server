#!/bin/bash

# Minecraft Server Connection Test Script
# Diagnoses why players cannot connect to the server

echo "=========================================="
echo "Minecraft Server Connection Diagnostics"
echo "=========================================="
echo ""

# Get server IP
echo "1. Server IP Address:"
echo "----------------------------------------"
PUBLIC_IP=$(curl -s ifconfig.me)
echo "Public IP: $PUBLIC_IP"
echo "Local IPs:"
ip addr show | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}'
echo ""

# Check if server is running
echo "2. Server Process Status:"
echo "----------------------------------------"
if pgrep -f "minecraft.*server.jar" > /dev/null; then
    echo "✓ Minecraft server process is running"
    ps aux | grep -E "minecraft.*server.jar" | grep -v grep
else
    echo "✗ Minecraft server process NOT found!"
    echo "  Start the server with: cd ~/minecraft_server && ./start.sh"
fi
echo ""

# Check port listening
echo "3. Port Listening Status:"
echo "----------------------------------------"
echo "Checking port 25565 (Minecraft Java):"
if sudo ss -tulpn 2>/dev/null | grep -q ":25565"; then
    echo "✓ Port 25565 is LISTENING"
    sudo ss -tulpn | grep 25565
else
    echo "✗ Port 25565 is NOT listening!"
    echo "  This is why players cannot connect."
fi
echo ""

echo "Checking port 19132 (BedrockConnect):"
if sudo ss -tulpn 2>/dev/null | grep -q ":19132"; then
    echo "✓ Port 19132 is LISTENING"
    sudo ss -tulpn | grep 19132
else
    echo "✗ Port 19132 is NOT listening"
fi
echo ""

# Check firewall
echo "4. Firewall Configuration:"
echo "----------------------------------------"
if command -v ufw > /dev/null; then
    UFW_STATUS=$(sudo ufw status | head -1)
    echo "UFW Status: $UFW_STATUS"
    echo ""

    if echo "$UFW_STATUS" | grep -q "active"; then
        echo "Firewall rules for Minecraft ports:"
        sudo ufw status numbered | grep -E "(25565|19132)" || echo "⚠ No rules found for Minecraft ports!"
        echo ""

        # Check if ports are allowed
        if sudo ufw status | grep -q "25565"; then
            echo "✓ Port 25565 is allowed in firewall"
        else
            echo "✗ Port 25565 is NOT allowed in firewall"
            echo "  Fix: sudo ufw allow 25565/tcp"
            echo "       sudo ufw allow 25565/udp"
        fi
    else
        echo "✓ Firewall is inactive (all ports open)"
    fi
else
    echo "UFW not installed"
fi
echo ""

# Check server.properties
echo "5. Server Configuration:"
echo "----------------------------------------"
if [ -f "$HOME/minecraft_server/server.properties" ]; then
    echo "Server port:"
    grep "^server-port=" $HOME/minecraft_server/server.properties || echo "server-port=25565 (default)"

    echo ""
    echo "Server IP binding:"
    SERVER_IP=$(grep "^server-ip=" $HOME/minecraft_server/server.properties | cut -d'=' -f2)
    if [ -z "$SERVER_IP" ]; then
        echo "server-ip= (empty - listening on all interfaces) ✓"
    else
        echo "server-ip=$SERVER_IP"
        echo "⚠ Server is bound to specific IP. Make sure this is correct."
    fi

    echo ""
    echo "Online mode:"
    grep "^online-mode=" $HOME/minecraft_server/server.properties || echo "online-mode=true (default)"

    echo ""
    echo "Max players:"
    grep "^max-players=" $HOME/minecraft_server/server.properties || echo "max-players=20 (default)"
else
    echo "✗ server.properties not found!"
fi
echo ""

# Test local connection
echo "6. Local Connection Test:"
echo "----------------------------------------"
if command -v nc > /dev/null 2>&1; then
    echo "Testing connection to localhost:25565..."
    if timeout 2 nc -zv localhost 25565 2>&1 | grep -q "succeeded"; then
        echo "✓ Local connection successful"
    else
        echo "✗ Cannot connect locally"
        echo "  This indicates the server is not running properly"
    fi
else
    echo "netcat not installed, skipping local test"
fi
echo ""

# Check cloud platform
echo "7. Cloud Platform Check:"
echo "----------------------------------------"
if [ -f /sys/hypervisor/uuid ]; then
    echo "⚠ This appears to be a virtual machine (cloud server)"
    echo ""
    echo "IMPORTANT: Cloud Platform Security Groups"
    echo "You MUST also configure security rules in your cloud provider:"
    echo ""
    echo "Vultr:"
    echo "  1. Go to https://my.vultr.com/"
    echo "  2. Click on your server"
    echo "  3. Go to 'Firewall' tab"
    echo "  4. Add rule: Protocol=TCP, Port=25565, Source=Anywhere"
    echo "  5. Add rule: Protocol=UDP, Port=25565, Source=Anywhere"
    echo ""
    echo "Or use Vultr Firewall Groups:"
    echo "  1. Go to 'Firewall' in main menu"
    echo "  2. Create new firewall group or edit existing"
    echo "  3. Add inbound rules for port 25565 (TCP & UDP)"
    echo ""
else
    echo "Not detected as cloud server"
fi
echo ""

# Show recent server logs
echo "8. Recent Server Activity:"
echo "----------------------------------------"
if [ -f "$HOME/minecraft_server/logs/latest.log" ]; then
    echo "Last 10 lines of server log:"
    tail -10 $HOME/minecraft_server/logs/latest.log
    echo ""

    # Check for errors
    if tail -50 $HOME/minecraft_server/logs/latest.log | grep -q -i "error"; then
        echo "⚠ Errors found in recent logs:"
        tail -50 $HOME/minecraft_server/logs/latest.log | grep -i "error" | tail -5
    fi
else
    echo "✗ Log file not found"
fi
echo ""

echo "=========================================="
echo "Connection Test Summary"
echo "=========================================="
echo ""

# Summary and recommendations
ISSUES=0

if ! pgrep -f "minecraft.*server.jar" > /dev/null; then
    echo "✗ Server is not running"
    ISSUES=$((ISSUES+1))
fi

if ! sudo ss -tulpn 2>/dev/null | grep -q ":25565"; then
    echo "✗ Port 25565 is not listening"
    ISSUES=$((ISSUES+1))
fi

if sudo ufw status 2>/dev/null | grep -q "Status: active"; then
    if ! sudo ufw status | grep -q "25565"; then
        echo "✗ Firewall blocking port 25565"
        ISSUES=$((ISSUES+1))
    fi
fi

echo ""
if [ $ISSUES -eq 0 ]; then
    echo "✓ All basic checks passed!"
    echo ""
    echo "If players still cannot connect, check:"
    echo "  1. Cloud provider firewall/security groups"
    echo "  2. Players using correct IP: $PUBLIC_IP"
    echo "  3. Players using correct port: 25565"
    echo "  4. Server version matches client version"
else
    echo "Found $ISSUES issue(s) that need fixing."
    echo ""
    echo "Quick Fixes:"
    echo ""
    echo "1. If server is not running:"
    echo "   cd ~/minecraft_server && ./start_screen.sh"
    echo ""
    echo "2. If firewall is blocking:"
    echo "   sudo ufw allow 25565/tcp"
    echo "   sudo ufw allow 25565/udp"
    echo ""
    echo "3. If port is not listening:"
    echo "   Check server logs: tail -f ~/minecraft_server/logs/latest.log"
    echo "   Server may have crashed or failed to start"
    echo ""
fi

echo ""
echo "Connection Information for Players:"
echo "=========================================="
echo "Server IP: $PUBLIC_IP"
echo "Port: 25565"
echo ""
echo "In Minecraft multiplayer, add server:"
echo "  Address: $PUBLIC_IP:25565"
echo "  (or just: $PUBLIC_IP if using default port)"
echo ""
