# Nintendo Switch 連接指南

本指南說明如何在 Nintendo Switch 上使用 BedrockConnect 連接到自訂 Minecraft Bedrock 伺服器。

## 📋 前置要求

在 Switch 上設定之前，確保：

1. ✅ 伺服器已安裝 BedrockConnect：`./bedrock_connect.sh`
2. ✅ 防火牆已開放端口：`sudo ufw allow 19132/udp`
3. ✅ BedrockConnect 正在運行：`screen -r bedrock`
4. ✅ 知道伺服器 IP：執行 `curl ifconfig.me` 查看

## 🎮 Switch DNS 設定步驟

### 步驟 1：進入網路設定

1. 按下 Switch 的 **HOME 按鈕**
2. 選擇**「系統設定」**（齒輪圖示）
3. 向下捲動，選擇**「網路」**
4. 選擇**「網路設定」**

### 步驟 2：選擇 Wi-Fi 網路

1. 你會看到可用的 Wi-Fi 網路列表
2. 找到你目前連線的網路（會顯示「已連線」）
3. 選擇該網路

### 步驟 3：變更 DNS 設定

1. 選擇**「變更設定」**
2. 向下捲動到**「DNS 設定」**
3. 目前應該顯示「自動取得」
4. 選擇**「手動」**

### 步驟 4：輸入 DNS 資訊

1. **主要 DNS**：
   - 輸入你的伺服器 IP（例如：`123.456.789.012`）
   - 這是最重要的步驟！

2. **次要 DNS**：
   - 輸入 `8.8.8.8`
   - 這是 Google 的公共 DNS，用作備用

### 步驟 5：儲存設定

1. 確認兩個 DNS 都已正確輸入
2. 選擇**「儲存」**
3. Switch 會測試連線
4. 等待測試完成（應該顯示連線成功）

## 🎯 連接到伺服器

### 步驟 1：啟動 Minecraft

1. 回到 Switch 主選單
2. 啟動 **Minecraft Bedrock Edition**

### 步驟 2：進入伺服器列表

1. 在主選單選擇**「遊玩」**
2. 選擇**「伺服器」**標籤
3. 你會看到 Featured Servers（特色伺服器）

### 步驟 3：查看自訂伺服器列表

1. 如果設定正確，你會看到**自訂的伺服器列表介面**
2. 這個列表會取代原本的 Featured Servers
3. 從列表中選擇你想要加入的伺服器
4. 點擊加入！

## 🔄 替代方法：好友系統

如果 DNS 方法不適用，或你不想改 DNS：

### 步驟 1：添加好友

1. 在 Minecraft 主選單，進入**「遊玩」**
2. 選擇**「好友」**標籤
3. 選擇**「新增好友」**
4. 輸入 **BCMain**（如果滿了試試 BCMain1 或 BCMain2）
5. 送出好友請求

### 步驟 2：加入世界

1. 等待好友請求被接受
2. 在好友列表中找到 **BCMain**
3. 查看他們正在遊玩的世界
4. 加入**「Join to Open Server List」**世界
5. 這會帶你進入伺服器列表介面

## ❓ 常見問題

### Q: 我看不到自訂伺服器列表，還是看到原本的 Featured Servers

**可能原因：**
1. DNS 設定不正確
2. BedrockConnect 沒有在運行
3. 防火牆沒有開放端口

**解決方法：**
```bash
# 在伺服器上檢查
screen -r bedrock          # 確認 BedrockConnect 運行中
sudo ufw status           # 確認 19132/udp 已開放
curl ifconfig.me          # 確認伺服器 IP
```

### Q: 設定 DNS 後無法連接網路

**解決方法：**
1. 回到網路設定
2. 將 DNS 設定改回**「自動取得」**
3. 檢查你輸入的伺服器 IP 是否正確
4. 或嘗試使用「好友系統法」

### Q: 進入伺服器後立即斷線

**可能原因：**
- 伺服器版本與 Switch 的 Minecraft 版本不相容
- 網路連線不穩定

**解決方法：**
- 確認伺服器支援你的 Minecraft 版本
- 檢查網路連線品質

### Q: 如何恢復原本的 Featured Servers？

**解決方法：**
1. 進入 Switch 網路設定
2. 選擇你的 Wi-Fi
3. 選擇「變更設定」
4. 將 DNS 設定改回**「自動取得」**
5. 儲存設定
6. 重新啟動 Minecraft

## 🎬 視覺化教學

如果需要影片教學，可以參考：
- [YouTube 教學影片](https://www.youtube.com/watch?v=zalT_oR1nPM)

## 📱 其他主機設定

- **Xbox 設定**：請參閱 README.md
- **PlayStation 設定**：請參閱 README.md

## 💡 小技巧

1. **記錄原本的 DNS**：在修改之前，記下原本的 DNS 設定，以便日後恢復
2. **固定伺服器 IP**：確保你的雲端伺服器有固定 IP，避免 IP 改變導致無法連線
3. **測試連線**：首次設定後，先測試能否看到伺服器列表再邀請朋友
4. **備用方法**：同時設定好友系統法作為備用

## 🆘 需要幫助？

如果遇到問題：
1. 檢查 README.md 的故障排除章節
2. 確認伺服器端的 BedrockConnect 正常運行
3. 檢查防火牆設定
4. 確認伺服器 IP 正確

---

**注意**：這個方法只適用於 Minecraft **Bedrock Edition**（基岩版），不支援 Java Edition。
