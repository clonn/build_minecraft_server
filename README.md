# Minecraft 伺服器安裝腳本

這個專案包含完整的腳本，用於在 Ubuntu 系統上快速設置和啟動 Minecraft 伺服器。

## 快速開始

```bash
# 1. 安裝系統依賴
sudo ./setup_ubuntu.sh

# 2. 設定防火牆（如果需要外部連線）
sudo ./firewall_setup.sh

# 3. 安裝並啟動 Minecraft 伺服器
./minecraft_server.sh
```

完成！伺服器將在 `~/minecraft_server` 目錄中運行。

## 檔案說明

- `setup_ubuntu.sh` - Ubuntu 系統依賴安裝腳本
- `minecraft_server.sh` - Minecraft **Java 版**伺服器（PC 玩家）
- `bedrock_server.sh` - Minecraft **Bedrock 版**伺服器（Switch/Xbox/PS/手機）
- `bedrock_connect.sh` - BedrockConnect（連接其他 Bedrock 伺服器的跳板）
- `firewall_setup.sh` - 防火牆自動設定腳本
- `fix_java.sh` - Java 版本快速修復腳本
- `README.md` - 本說明文件

## 詳細安裝步驟

### 步驟 1: 安裝系統依賴

首先需要安裝必要的系統套件（需要 sudo 權限）：

```bash
sudo ./setup_ubuntu.sh
```

這個腳本會安裝：
- OpenJDK 21 JRE（Minecraft 1.21+ 必需版本）
- wget 和 curl（下載工具）
- screen（背景執行工具）
- git（版本控制）
- nano 和 htop（實用工具）

### 步驟 2: 設定防火牆（重要）

如果需要從外部連接伺服器，必須設定防火牆：

```bash
sudo ./firewall_setup.sh
```

這個腳本會：
1. 安裝並配置 UFW 防火牆
2. 設定預設規則（拒絕入站，允許出站）
3. 開放 SSH 端口（避免失去連線）
4. 開放 Minecraft 端口 25565（TCP & UDP）
5. 可選：開放 RCON 遠端管理端口
6. 可選：限制特定 IP 存取

### 步驟 3: 安裝和啟動 Minecraft 伺服器

執行 Minecraft 伺服器安裝腳本：

```bash
./minecraft_server.sh
```

這個腳本會：
1. 在 `~/minecraft_server` 建立伺服器目錄
2. 下載 Minecraft 伺服器文件
3. 自動接受 EULA
4. 建立預設的 server.properties 配置
5. 建立啟動腳本
6. 詢問是否立即啟動伺服器

## 啟動伺服器

安裝完成後，有兩種方式啟動伺服器：

### 方式 1: 前台運行

```bash
cd ~/minecraft_server
./start.sh
```

這種方式會在當前終端運行伺服器，關閉終端會停止伺服器。

### 方式 2: 背景運行（建議）

```bash
cd ~/minecraft_server
./start_screen.sh
```

使用 screen 在背景運行伺服器。

## Screen 常用指令

- `screen -r minecraft` - 連接到伺服器控制台
- `Ctrl+A 然後按 D` - 從 screen 分離（伺服器繼續運行）
- `screen -ls` - 列出所有 screen 會話

## 伺服器設定

### 記憶體配置

編輯 `minecraft_server.sh` 中的以下變數來調整記憶體：

```bash
MIN_RAM="1024M"  # 最小記憶體（1GB）
MAX_RAM="6144M"  # 最大記憶體（6GB）
```

**記憶體配置建議：**
- 小型伺服器（1-10 玩家）：2-4GB
- 中型伺服器（10-20 玩家）：4-8GB
- 大型伺服器（20+ 玩家）：8-16GB
- 大量模組：12-24GB

**重要提醒：**
- 至少保留 1-2GB 給作業系統
- 建議 MIN_RAM 設為 MAX_RAM 的 50-75%

### 伺服器屬性

編輯 `~/minecraft_server/server.properties` 來修改伺服器設定：

- `server-port` - 伺服器端口（預設 25565）
- `gamemode` - 遊戲模式（survival/creative/adventure）
- `difficulty` - 難度（peaceful/easy/normal/hard）
- `max-players` - 最大玩家數
- `online-mode` - 線上模式（正版驗證）
- `pvp` - PvP 開關
- `level-name` - 世界名稱
- `motd` - 伺服器訊息

## 版本更新

要使用不同的 Minecraft 版本：

1. 編輯 `minecraft_server.sh`
2. 修改 `MINECRAFT_VERSION` 變數
3. 更新 `DOWNLOAD_URL`（可從 https://www.minecraft.net/en-us/download/server 取得）

## 防火牆設定

### 自動設定（建議）

使用提供的腳本自動設定：

```bash
sudo ./firewall_setup.sh
```

### 手動設定

如果需要手動設定防火牆：

```bash
# 檢查防火牆狀態
sudo ufw status

# 允許 SSH（避免失去連線）
sudo ufw allow 22/tcp

# 允許 Minecraft 端口
sudo ufw allow 25565/tcp
sudo ufw allow 25565/udp

# 啟用防火牆
sudo ufw enable

# 查看規則
sudo ufw status verbose
```

### IP 限制（私人伺服器）

只允許特定 IP 連接：

```bash
# 允許單一 IP
sudo ufw allow from 192.168.1.100 to any port 25565

# 允許 IP 段
sudo ufw allow from 192.168.1.0/24 to any port 25565
```

### 雲端平台設定

使用雲端服務時，還需要在平台控制台設定安全群組：

- **AWS EC2**: Security Groups → Inbound Rules → 允許 TCP/UDP 25565
- **GCP**: VPC Network → Firewall Rules → 建立規則允許 25565
- **Azure**: Network Security Groups → 新增入站規則 25565
- **DigitalOcean**: Networking → Firewalls → 建立防火牆規則

## 停止伺服器

如果使用 screen 背景運行：

```bash
screen -r minecraft
```

然後在伺服器控制台輸入：
```
stop
```

## 系統需求

- Ubuntu 20.04 或更新版本
- 至少 2GB RAM（建議 4GB+）
- 至少 1GB 可用磁碟空間
- 網路連接

## 防火牆管理

### 查看防火牆狀態
```bash
sudo ufw status          # 簡單狀態
sudo ufw status verbose  # 詳細資訊
sudo ufw status numbered # 顯示規則編號
```

### 刪除規則
```bash
# 先查看規則編號
sudo ufw status numbered

# 刪除指定編號的規則（例如編號 3）
sudo ufw delete 3

# 或直接刪除特定規則
sudo ufw delete allow 25565/tcp
```

### 重新載入與重設
```bash
sudo ufw reload  # 重新載入規則
sudo ufw reset   # 重設所有規則（慎用！）
```

### 停用防火牆
```bash
sudo ufw disable
```

## 故障排除

### Java 版本錯誤

**錯誤訊息：**
```
UnsupportedClassVersionError: has been compiled by a more recent version of the Java Runtime
```

**原因：** Minecraft 1.21+ 需要 Java 21，但系統安裝的是舊版本。

**解決方法 1（快速修復）：**
```bash
sudo ./fix_java.sh
```

**解決方法 2（手動安裝）：**
```bash
# 更新套件列表
sudo apt-get update

# 安裝 Java 21
sudo apt-get install -y openjdk-21-jre-headless

# 確認版本
java -version
```

**確認 Java 版本：**
```bash
java -version
```
應該顯示 `openjdk version "21.x.x"`

**版本對應表：**
- Minecraft 1.21+：需要 Java 21
- Minecraft 1.18-1.20：需要 Java 17
- Minecraft 1.17：需要 Java 16
- Minecraft 1.12-1.16：需要 Java 8

### 端口被佔用

如果端口 25565 被佔用，修改 `server.properties` 中的 `server-port`。

### 記憶體不足

增加系統記憶體或減少 `MAX_RAM` 設定。

### 無法從外部連接伺服器

1. 檢查防火牆是否開啟端口：
   ```bash
   sudo ufw status
   ```

2. 確認伺服器正在運行：
   ```bash
   screen -r minecraft
   ```

3. 檢查端口監聽：
   ```bash
   sudo netstat -tulpn | grep 25565
   # 或
   sudo ss -tulpn | grep 25565
   ```

4. 如果使用雲端服務，檢查雲端平台的安全群組設定

5. 確認 `server.properties` 中的 `server-ip` 設定（通常留空即可）

### 伺服器延遲或卡頓

1. 增加記憶體配置
2. 減少同時在線玩家數
3. 降低視距（`server.properties` 中的 `view-distance`）
4. 使用 `htop` 檢查系統資源使用情況

## Bedrock Server - 主機版專用伺服器

### 什麼是 Bedrock Server？

Minecraft Bedrock Dedicated Server 是專為主機和行動裝置設計的伺服器：
- ✅ Switch、Xbox、PlayStation 可直接連接
- ✅ 手機（Android/iOS）和 Windows 10/11 版
- ✅ **這是你自己的世界和伺服器**
- ✅ 完整的伺服器管理功能

### 安裝 Bedrock Server

```bash
./bedrock_server.sh
```

這個腳本會：
1. 下載 Minecraft Bedrock Dedicated Server（最新版本）
2. 自動配置 server.properties
3. 建立啟動腳本
4. 設定系統服務（可選）

### Bedrock Server 設定

伺服器位置：`~/bedrock_server`
端口：`19132/udp`

**重要：開放防火牆**
```bash
sudo ufw allow 19132/udp
```

**啟動伺服器**
```bash
cd ~/bedrock_server
./start_screen.sh
```

**管理伺服器**
```bash
# 查看控制台
screen -r bedrock-server

# 離開控制台（不停止伺服器）
Ctrl+A 然後按 D

# 停止伺服器（在控制台內）
stop
```

### 如何連接 Bedrock Server

#### Nintendo Switch 連接方式：

1. 開啟 **Minecraft**
2. 點擊 **遊玩**
3. 點擊 **伺服器** 標籤
4. 向下捲動，點擊 **新增伺服器**
5. 輸入：
   - **伺服器名稱**：任意名稱（例如：My Server）
   - **伺服器地址**：`149.28.17.87`（你的伺服器 IP）
   - **端口**：`19132`
6. 點擊 **儲存**
7. 點擊伺服器加入遊戲！

#### Xbox/PlayStation/手機：

步驟相同，在遊戲內新增伺服器即可。

### Bedrock Server 配置

**編輯伺服器設定：**
```bash
nano ~/bedrock_server/server.properties
```

**常用設定：**
- `server-name` - 伺服器名稱
- `gamemode` - 遊戲模式（survival/creative/adventure）
- `difficulty` - 難度
- `max-players` - 最大玩家數
- `allow-list` - 是否啟用白名單
- `online-mode` - 線上驗證

**白名單管理：**
```bash
nano ~/bedrock_server/allowlist.json
```

修改設定後重啟伺服器生效。

### 版本對應

- **Switch v1.21.120** → Bedrock Server 1.21.x ✅ 相容
- 伺服器會自動使用最新版本

---

## BedrockConnect - 連接其他伺服器

**注意：BedrockConnect 不是遊戲伺服器！**

BedrockConnect 讓 Xbox、Nintendo Switch 和 PlayStation 玩家能夠連接到**其他公開的** Minecraft Bedrock 伺服器。

### 安裝 BedrockConnect

```bash
./bedrock_connect.sh
```

這個腳本會：
1. 下載 BedrockConnect 伺服器
2. 建立啟動腳本
3. 配置系統服務（可選）

安裝後記得開放防火牆端口：
```bash
sudo ufw allow 19132/udp
```

### Nintendo Switch 設定步驟

#### 第一步：設定 DNS

1. 在 Switch 主選單，進入「系統設定」
2. 選擇「網路」→「網路設定」
3. 選擇你目前使用的 Wi-Fi 網路
4. 選擇「變更設定」
5. 向下捲動，選擇「DNS 設定」
6. 選擇「手動」
7. 設定 DNS：
   - **主要 DNS**: `你的伺服器 IP`（執行 `curl ifconfig.me` 查看）
   - **次要 DNS**: `8.8.8.8`
8. 儲存設定

#### 第二步：連接到伺服器

1. 啟動 Minecraft Bedrock Edition
2. 點擊「遊玩」
3. 進入「伺服器」分頁
4. 你會看到自訂的伺服器列表介面
5. 從列表中選擇並加入你想要的伺服器

### Xbox 設定步驟

1. 按下 Xbox 按鈕開啟指南
2. 進入「設定」→「一般」→「網路設定」
3. 選擇「進階設定」
4. 選擇「DNS 設定」→「手動」
5. 設定主要 DNS 為你的伺服器 IP
6. 設定次要 DNS 為 `8.8.8.8`
7. 儲存並測試連線
8. 啟動 Minecraft，進入伺服器分頁

### PlayStation 設定步驟

1. 進入「設定」→「網路」→「設定網際網路連線」
2. 選擇 Wi-Fi 或 LAN（依你的連線方式）
3. 選擇「自訂」設定
4. IP 位址設定：自動
5. DHCP 主機名稱：不指定
6. DNS 設定：**手動**
   - 主要 DNS：你的伺服器 IP
   - 次要 DNS：8.8.8.8
7. MTU 設定：自動
8. Proxy 伺服器：不使用
9. 完成設定並測試連線
10. 啟動 Minecraft，進入伺服器分頁

### 替代方法：好友系統法

如果不想更改 DNS 設定，可以使用好友方法：

1. 在遊戲中添加好友 **BCMain**（如果滿了試試 BCMain1 或 BCMain2）
2. 在好友列表中找到 BCMain
3. 加入他們的「Join to Open Server List」世界
4. 這會帶你進入伺服器列表介面

### BedrockConnect 管理

```bash
# 查看 BedrockConnect 狀態
screen -r bedrock

# 停止 BedrockConnect
screen -r bedrock
# 然後按 Ctrl+C

# 重新啟動
cd ~/bedrock_connect
./start_screen.sh
```

### 注意事項

- BedrockConnect 只支援 **Bedrock Edition** 伺服器，不支援 Java Edition
- 確保你的伺服器 IP 是固定的（雲端伺服器通常是固定 IP）
- 修改 DNS 設定只會影響 Minecraft 連線，不影響其他功能
- 如果要恢復原本設定，將 DNS 改回「自動」即可

### 故障排除

**無法看到自訂伺服器列表：**
1. 確認 BedrockConnect 正在運行：`screen -r bedrock`
2. 確認防火牆已開放 19132/udp：`sudo ufw status`
3. 確認 DNS 設定正確
4. 嘗試重啟 Minecraft

**DNS 設定後無法連網：**
- 將 DNS 設定改回「自動」
- 檢查伺服器 IP 是否正確
- 嘗試使用「好友系統法」替代

## 參考資源

- [Minecraft 官方網站](https://www.minecraft.net/)
- [Minecraft 伺服器下載](https://www.minecraft.net/en-us/download/server)
- [Minecraft Wiki - 伺服器設定](https://minecraft.wiki/w/Server.properties)
- [BedrockConnect GitHub](https://github.com/Pugmatt/BedrockConnect)

## 授權

這些腳本是開源的，可自由使用和修改。請確保遵守 Minecraft EULA。
