-- ========================================================
-- Supabase SQL Setup for ESPHome Energy Monitor
-- ให้นำโค้ดนี้ไปวางและกด Run ใน Supabase -> SQL Editor
-- ========================================================

-- 1. สร้างตารางเก็บข้อมูลพลังงานไฟฟ้า
CREATE TABLE IF NOT EXISTS public.energy_logs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  voltage REAL,
  current REAL,
  power REAL,
  power_factor REAL,
  energy_total REAL,
  frequency REAL,
  daily_energy REAL,
  estimated_cost REAL
);

-- 2. สร้าง Index บน created_at เพื่อให้ Query กราฟย้อนหลังเร็วมาก
CREATE INDEX IF NOT EXISTS idx_energy_logs_created_at
  ON public.energy_logs (created_at DESC);

-- 3. เปิดใช้งาน Row Level Security (RLS) เพื่อความปลอดภัยบน GitHub Pages
ALTER TABLE public.energy_logs ENABLE ROW LEVEL SECURITY;

-- 4. ให้สิทธิ์ (GRANT) แก่ role ของ Supabase API (anon อ่านอย่างเดียว, service_role บันทึกข้อมูลได้)
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT SELECT ON TABLE public.energy_logs TO anon, authenticated;
GRANT ALL ON TABLE public.energy_logs TO service_role;

-- 5. อนุญาตให้เว็บหน้าบ้าน (GitHub Pages ที่ใช้ anon key) อ่านข้อมูล (SELECT) ได้อย่างเดียว
--    (ไม่สามารถแทรก/แก้ไข/ลบข้อมูลได้ ส่วน ESP32 จะใช้ service_role key ใน secrets.yaml เพื่อ INSERT)
DROP POLICY IF EXISTS "Allow public read-only access" ON public.energy_logs;
CREATE POLICY "Allow public read-only access"
  ON public.energy_logs
  FOR SELECT
  TO anon
  USING (true);
