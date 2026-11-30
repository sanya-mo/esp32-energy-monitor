# ⚡ ESPHome ESP32 Energy Monitor

ระบบตรวจวัดการใช้พลังงานไฟฟ้าแบบเรียลไทม์ด้วย **ESP32 + PZEM-004T V3.0** บน **ESPHome** พร้อมบันทึกข้อมูลระยะยาวขึ้น **Supabase**, ส่งข้อมูลเรียลไทม์ไป **ThingSpeak**, แจ้งเตือนผ่าน **Telegram**, แสดงผลบนจอ **CYD (Cheap Yellow Display)** และหน้า **Web Dashboard** สำหรับ GitHub Pages

---

## 📁 โครงสร้างไฟล์ในโปรเจกต์

| ไฟล์ | คำอธิบาย |
| :--- | :--- |
| [esphome-web-2f08c4.yaml](esphome-web-2f08c4.yaml) | ไฟล์คอนฟิกหลักสำหรับบอร์ด ESP32 + เซนเซอร์ PZEM-004T V3.0 |
| [cyd-energy-display.yaml](cyd-energy-display.yaml) | ไฟล์คอนฟิกสำหรับจอแสดงผล CYD (ดึงค่าจากโหนดหลัก `esphome-web-esp32`) |
| [supabase_schema.sql](supabase_schema.sql) | สคริปต์ SQL สำหรับสร้างตาราง `energy_logs`, Index และ RLS Policy บน Supabase |
| [docs/index.html](docs/index.html) | หน้า Web Dashboard (พร้อมใช้งานบน GitHub Pages) |
| `.gitignore` | กำหนดไม่ให้ commit โฟลเดอร์ `.esphome/` และไฟล์ `secrets.yaml` |

---

## ✨ ความสามารถหลัก

* **ตรวจวัดค่าไฟฟ้าครบถ้วน**: แรงดันไฟฟ้า (V), กระแสไฟฟ้า (A), กำลังไฟฟ้า (W), Power Factor (PF), ความถี่ (Hz), พลังงานสะสม (kWh), พลังงานรายวัน (`daily_energy`) และคำนวณค่าไฟประมาณการ (บาท)
* **บันทึกข้อมูลระยะยาว (Supabase)**: ESP32 ส่งข้อมูลขึ้นตาราง `energy_logs` ทุกๆ **60 วินาที**
* **อัปเดตเรียลไทม์ (ThingSpeak)**: ส่งข้อมูลขึ้น ThingSpeak ทุกๆ **20 วินาที**
* **แจ้งเตือนผ่าน Telegram**: รองรับการแจ้งเตือนสถานะและค่าผิดปกติผ่าน Telegram Bot
* **หน้าจอบนอุปกรณ์ (CYD Display)**: แสดงผลค่าพลังงานแบบแยกจอผ่าน `cyd-energy-display.yaml`
* **Web Dashboard (`docs/index.html`)**:
  * การ์ด KPI ปัจจุบัน: Active Power, Voltage/Freq, Current (เตือนสีแดงเมื่อเกิน `40 A`), Daily Energy & Cost และ Monthly Energy & Cost
  * เลือกช่วงเวลาดูย้อนหลังได้: `1 ชม.`, `6 ชม.`, `24 ชม.`, `7 วัน`, `30 วัน` (ดึงข้อมูลครบทุกหน้าและใช้ Min-Max downsampling เพื่อรักษาค่า Peak จริง)
  * กราฟเส้นกำลังไฟฟ้าและกระแส, กราฟแท่งสรุปรายวัน, กราฟแท่งและตารางสรุปการใช้ไฟรายเดือน และตารางบันทึกล่าสุด 10 รายการ
  * รีเฟรชอัตโนมัติทุก 30 วินาที และตั้งค่า Supabase URL / `anon` key ผ่านหน้าเว็บได้ทันที

---

## 🛠️ การต่อสายฮาร์ดแวร์ (โหนดหลัก)

* **บอร์ด**: ESP32 (`esp32dev`)
* **โมดูลวัดไฟ**: PZEM-004T V3.0 เชื่อมต่อผ่าน UART2 (`9600` baud)
  * `TX Pin`: `GPIO17`
  * `RX Pin`: `GPIO16`

> หมายเหตุ: หลีกเลี่ยงการใช้ `GPIO16` / `GPIO17` หากใช้บอร์ด ESP32-WROVER ที่มี PSRAM

---

## 🚀 ขั้นตอนการติดตั้งและใช้งาน

### 1. ตั้งค่าฐานข้อมูล Supabase
1. สร้างโปรเจกต์ใหม่บน [Supabase](https://supabase.com/)
2. เปิด **SQL Editor** แล้วนำโค้ดทั้งหมดจาก [supabase_schema.sql](supabase_schema.sql) ไปวางและกด **Run**
3. ไปที่ **Settings → API** เพื่อเก็บค่า:
   * `Project URL`
   * `anon` (public) key — สำหรับใช้บนหน้าเว็บ `docs/index.html`
   * `service_role` key — สำหรับให้ ESP32 ใช้ `INSERT` ข้อมูล

### 2. สร้างไฟล์ `secrets.yaml`
สร้างไฟล์ `secrets.yaml` ที่โฟลเดอร์หลักของโปรเจกต์ (ไฟล์นี้ถูก ignore ใน `.gitignore` แล้ว) และกรอกข้อมูลของคุณ:

```yaml
wifi_ssid: "YOUR_WIFI_SSID"
wifi_password: "YOUR_WIFI_PASSWORD"
ota_password: "YOUR_OTA_PASSWORD"

telegram_bot_token: "YOUR_TELEGRAM_BOT_TOKEN"
telegram_chat_id: "YOUR_TELEGRAM_CHAT_ID"
thingspeak_write_api_key: "YOUR_THINGSPEAK_WRITE_KEY"

supabase_url: "https://YOUR_PROJECT_ID.supabase.co"
supabase_service_key: "YOUR_SUPABASE_SERVICE_ROLE_KEY"
```

### 3. แฟลชเฟิร์มแวร์ ESPHome
```bash
esphome run esphome-web-2f08c4.yaml
```
หากมีจอ CYD แยก ให้แฟลชไฟล์หน้าจอด้วย:
```bash
esphome run cyd-energy-display.yaml
```

### 4. เปิดใช้งาน Web Dashboard (GitHub Pages)
1. ใน Repository บน GitHub ไปที่ **Settings → Pages**
2. ตั้งค่า Source เป็น **Deploy from a branch** และเลือกโฟลเดอร์ `/docs`
3. เปิดหน้าเว็บ Dashboard แล้วกดปุ่ม **⚙️ ตั้งค่า Supabase** เพื่อกรอก `Supabase URL` และ `anon key` (หรือแก้ไขค่าเริ่มต้น `DEFAULT_SUPABASE_URL` / `DEFAULT_SUPABASE_ANON_KEY` ใน [docs/index.html](docs/index.html) โดยตรง)

---

## 📌 ข้อควรทราบสำหรับ Supabase Free Tier
* **พื้นที่ฐานข้อมูล (ลิมิต 500 MB)**: ที่ความถี่ 1 แถว/นาที (`525,600 แถว/ปี`) ใช้พื้นที่ประมาณ **80–100 MB/ปี** (ใช้งานต่อเนื่องได้หลายปี)
* **Egress (ลิมิต 5 GB/เดือน)**: หน้าเว็บรีเฟรชทุก 30 วินาที หากเปิดโหมด `7 วัน` หรือ `30 วัน` ทิ้งไว้ตลอดเวลาจะใช้แบนด์วิดท์สูง แนะนำให้สลับกลับมาที่ `1 ชม.`–`24 ชม.` หรือปิดแท็บเมื่อไม่ได้ใช้งาน
