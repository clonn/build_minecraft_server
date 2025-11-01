#!/bin/bash

# Minecraft Server Diagnostic Script
# Helps diagnose common server issues

echo "=========================================="
echo "Minecraft Server Diagnostics"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo "⚠ Warning: Running as root. Consider using a regular user."
    echo ""
fi

# 1. Check Java processes
echo "1. Checking Java/Minecraft processes:"
echo "----------------------------------------"
ps aux | grep -E "(java|minecraft)" | grep -v grep
echo ""

# 2. Check screen sessions
echo "2. Active screen sessions:"
echo "----------------------------------------"
screen -ls
echo ""

# 3. Check port usage
echo "3. Port usage (Minecraft ports):"
echo "----------------------------------------"
echo "Port 25565 (Java Edition):"
sudo netstat -tulpn 2>/dev/null | grep 25565 || sudo ss -tulpn 2>/dev/null | grep 25565 || echo "Not listening"
echo ""
echo "Port 19132 (Bedrock/BedrockConnect):"
sudo netstat -tulpn 2>/dev/null | grep 19132 || sudo ss -tulpn 2>/dev/null | grep 19132 || echo "Not listening"
echo ""

# 4. Check firewall status
echo "4. Firewall status:"
echo "----------------------------------------"
sudo ufw status
echo ""

# 5. Check for RCON connections
echo "5. Checking for RCON connections (port 25575):"
echo "----------------------------------------"
sudo netstat -tulpn 2>/dev/null | grep 25575 || sudo ss -tulpn 2>/dev/null | grep 25575 || echo "Not listening"
echo ""

# 6. Check server directory
echo "6. Server directory status:"
echo "----------------------------------------"
if [ -d "$HOME/minecraft_server" ]; then
    echo "Minecraft server directory: $HOME/minecraft_server"
    ls -lah $HOME/minecraft_server/ | grep -E "(server.jar|start.sh|eula.txt)"
    echo ""

    # Check for plugins/mods
    if [ -d "$HOME/minecraft_server/plugins" ]; then
        echo "Plugins found:"
        ls -1 $HOME/minecraft_server/plugins/ 2>/dev/null | head -10
        PLUGIN_COUNT=$(ls -1 $HOME/minecraft_server/plugins/ 2>/dev/null | wc -l)
        if [ "$PLUGIN_COUNT" -gt 10 ]; then
            echo "... and $((PLUGIN_COUNT - 10)) more"
        fi
    fi

    if [ -d "$HOME/minecraft_server/mods" ]; then
        echo "Mods found:"
        ls -1 $HOME/minecraft_server/mods/ 2>/dev/null | head -10
        MOD_COUNT=$(ls -1 $HOME/minecraft_server/mods/ 2>/dev/null | wc -l)
        if [ "$MOD_COUNT" -gt 10 ]; then
            echo "... and $((MOD_COUNT - 10)) more"
        fi
    fi
else
    echo "⚠ Minecraft server directory not found at $HOME/minecraft_server"
fi
echo ""

# 7. Check recent logs
echo "7. Recent server logs (last 20 lines):"
echo "----------------------------------------"
if [ -f "$HOME/minecraft_server/logs/latest.log" ]; then
    tail -20 $HOME/minecraft_server/logs/latest.log
else
    echo "⚠ Log file not found"
fi
echo ""

# 8. System resources
echo "8. System resource usage:"
echo "----------------------------------------"
echo "Memory usage:"
free -h
echo ""
echo "Disk usage:"
df -h / | tail -1
echo ""
echo "CPU load:"
uptime
echo ""

# 9. Check for automation/cron jobs
echo "9. Checking for cron jobs:"
echo "----------------------------------------"
crontab -l 2>/dev/null | grep -i minecraft || echo "No minecraft-related cron jobs found"
echo ""

# 10. Check server.properties
echo "10. Server configuration (server.properties):"
echo "----------------------------------------"
if [ -f "$HOME/minecraft_server/server.properties" ]; then
    grep -E "(rcon|enable-command-block|function-permission-level)" $HOME/minecraft_server/server.properties
else
    echo "⚠ server.properties not found"
fi
echo ""

echo "=========================================="
echo "Diagnostics Complete"
echo "=========================================="
echo ""
echo "Common Issues and Solutions:"
echo ""
echo "1. Unknown command errors:"
echo "   - Check if RCON is enabled and something is connecting"
echo "   - Check for plugins/mods sending invalid commands"
echo "   - Check start.sh for any command injection"
echo ""
echo "2. Port conflicts:"
echo "   - Make sure only one server is running per port"
echo "   - Check firewall rules"
echo ""
echo "3. High resource usage:"
echo "   - Consider increasing memory allocation"
echo "   - Reduce view distance or max players"
echo ""
echo "To view live logs:"
echo "  tail -f ~/minecraft_server/logs/latest.log"
echo ""
echo "To attach to server console:"
echo "  screen -r minecraft"
echo ""
