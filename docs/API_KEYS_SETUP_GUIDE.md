# คู่มือการตั้งค่า API Keys ส่วนตัว (Hand-Holding API Keys Setup Guide)

> **นโยบายความปลอดภัย Zero-Exposure Security Policy**:  
> Repository นี้ **ไม่มีการบันทึกหรือแนบ API Key หรือ Personal Access Token (PAT) ส่วนตัวของผู้สร้าง (`ffram`)** มาในระบบแม้แต่อันเดียว เพื่อป้องกันปัญหา Credential Leakage และให้เป็นไปตามมาตรฐาน DevSecOps ระดับ Enterprise  
> ผู้ใช้งานทุกคนจะต้องใช้ Key บัญชีของตนเองในการเชื่อมต่อบริการภายนอก

---

## 📍 ตำแหน่งไฟล์สำหรับใส่ API Keys (Configuration Path)

ไฟล์ที่ใช้เก็บการตั้งค่า MCP Server ทั้งหมดจะอยู่ที่:
- **Windows**: `C:\Users\<ชื่อผู้ใช้ของคุณ>\.gemini\config\mcp_config.json` (หรือพิมพ์ `%USERPROFILE%\.gemini\config\mcp_config.json` ใน Run / File Explorer)
- **macOS / Linux**: `~/.gemini/config/mcp_config.json`

---

## 🛠️ รายการบริการที่ต้องใช้ API Key และวิธีนำไปใส่แบบจับมือทำ

### 1. GitHub MCP (`github`) — *จำเป็นสำหรับฟังก์ชัน Git & PRs*
ใช้สำหรับให้ Antigravity สามารถสร้าง Branch, ค้นหาโค้ดข้าม Repos, เปิด Pull Request, ตรวจสอบ CI status, และ Merge PR ได้อัตโนมัติ

#### วิธีขอ Token:
1. ล็อกอินเข้า GitHub แล้วเปิดลิงก์: [https://github.com/settings/tokens](https://github.com/settings/tokens)
2. กดปุ่ม **"Generate new token"** -> เลือก **"Generate new token (classic)"**
3. ในช่อง **Note**: พิมพ์ชื่อจำง่าย เช่น `Antigravity-Agent-Token`
4. ในช่อง **Expiration**: แนะนำเลือก `90 days` หรือ `No expiration` (หากใช้ส่วนตัว)
5. ในหัวข้อ **Select scopes**: ติ๊กถูกที่ช่อง:
   - [x] `repo` (Full control of private repositories)
   - [x] `workflow` (Update GitHub Action workflows)
   - [x] `read:org` (Read org and team membership)
6. เลื่อนลงล่างสุดแล้วกดปุ่มสีเขียว **"Generate token"**
7. **คัดลอก Token ทันที** (จะมีรูปแบบขึ้นต้นด้วย `ghp_...`) *ระวัง: จะเห็นรหัสนี้แค่ครั้งเดียวเท่านั้น*

#### วิธีนำไปใส่ใน `mcp_config.json`:
ค้นหาหัวข้อ `"github"` แล้วนำ Token ไปวางในฟิลด์ `"GITHUB_PERSONAL_ACCESS_TOKEN"`:
```json
"github": {
  "command": "npx",
  "args": [
    "-y",
    "@modelcontextprotocol/server-github"
  ],
  "env": {
    "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_วางTokenของคุณตรงนี้"
  }
}
```

---

### 2. Notion MCP (`notion`) — *ล็อกอินผ่านเว็บอัตโนมัติ (Zero Key)*
**Notion** เชื่อมต่อผ่านโปรโตคอลมาตรฐาน **MCP-Remote OAuth**:
- **ไม่ต้องกรอก Key ใดๆ ในไฟล์ Config**
- เมื่อใดก็ตามที่ Antigravity เรียกใช้ฟังก์ชันของ Notion เป็นครั้งแรก ระบบจะเด้งเปิดหน้าต่างเบราว์เซอร์ให้คุณกด **"Login & Authorize Access"** อัตโนมัติในคลิกเดียว

---

## 🧪 การทดสอบยืนยันหลังใส่ Key

หลังจากแก้ไขและบันทึกไฟล์ `mcp_config.json` แล้ว ให้เปิด Antigravity ขึ้นมา แล้วพิมพ์ทดสอบได้ทันที:
1. **ทดสอบ GitHub**: `ให้ดึงรายการ repository ล่าสุดของฉันผ่าน github mcp หน่อย`
2. **ทดสอบความพร้อมทั้งหมด**: `ตรวจสอบสถานะของ mcp tools ทั้งหมดว่าเชื่อมต่อสมบูรณ์หรือไม่`
