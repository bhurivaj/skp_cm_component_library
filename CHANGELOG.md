# Changelog

## [0.5.1] - 2026-12-20

### Fixed
- อ่านตัวเลขใน Code List: ค่าติดลบ (`-5`, แบบบัญชี `(5.00)`) และรูป `1.2e3` ไม่ถูกแปลงผิดเป็นค่าบวก / ตัวเลขเพี้ยนแล้ว

## [0.5.0] - 2026-12-20

### Added
- น้ำหนัก (`นน.`) และค่าเช่า (`เช่า/วัน`) จาก Code List ขึ้นไปกับ `index.json` (`rates` ของทุก code ใน CSV) ทุกครั้งที่ Publish — ค่าว่าง / `฿-` เป็น 0
- `Library.rates` สำหรับ BoQ Counter

## [0.4.0] - 2026-12-19

### Added
- `Library.definition(code, model) { |definition, error| }` สำหรับ plugin อื่น (เช่น Scaffold Generator) — โหลด + mark component โดยไม่ห้อยติดเมาส์, ใช้ index ใน cache ได้แม้ไม่เคยเปิดหน้าต่าง Library

## [0.3.1] - 2026-12-15

### Fixed
- อัปเดตในงาน: มองไม่เห็น component ที่ SketchUp เปลี่ยนชื่อเป็น `VB-#n` หลังเลือกหลายตัวแล้วแก้ค่า Dynamic Component พร้อมกัน — ตอนนี้อ่านเลขที่หายไปจาก `_name` ของ DC แล้วจับคู่กลับเป็น `VB-3019`

## [0.3.0] - 2026-11-04

### Changed
- อัปเดตในงาน: Dynamic Component คงค่าที่ปรับไว้ใน Component Options (ช่องกรอก / dropdown เช่น Level, Width ของ VB-3019) แล้ว redraw ด้วยสูตรของเวอร์ชันใหม่ — ยัง undo ได้ขั้นเดียว; geometry ที่แก้เองด้วยมือยังถูกแทนเหมือนเดิม

## [0.2.1] - 2026-11-03

### Fixed
- รายการ component (`index.json`) อาจค้าง cache ใน SketchUp ทำให้ทีมไม่เห็นของที่ Publish ใหม่ และ Publish เตือนผิดว่า "ยังอ่าน index.json แบบ public ไม่ได้" — อ่านแบบไม่ใช้ cache และ upload `index.json` พร้อม `Cache-Control: no-cache`

## [0.2.0] - 2026-11-03

### Added
- เวอร์ชันรายตัว: `index.json` schema 2 — แต่ละ component มี `version` ของตัวเอง ไฟล์อยู่ใต้ `library/<version>/`
- Publish ตัวที่เลือก (เมนู + คลิกขวา): เลือก component ใน CM Structure Set แล้วส่งขึ้นเฉพาะตัวนั้น ตัวอื่นคงเวอร์ชันเดิม
- Upload ขึ้น Azure จากใน SketchUp ด้วย SAS ของ container (ถามครั้งแรก จำไว้ในเครื่อง) — Publish ทั้งหมด / ตัวที่เลือก upload ให้เอง
- แถบ "ไฟล์นี้มี component เวอร์ชันเก่า N ตัว" + ปุ่ม อัปเดตในงาน (ดาวน์โหลดครบก่อน แล้วแทนในขั้นเดียว undo ได้) — นับตัวที่ copy จาก Structure Set เองด้วยถ้าชื่อตรง Code
- คลิกวางตัวที่ในไฟล์เป็นเวอร์ชันเก่า → ถาม อัปเดตทั้งหมดแล้ววางตัวใหม่ / วางตัวเดิม
- แจ้งเตือนของใหม่ในหน้าต่าง: ป้าย ใหม่/อัปเดต บน tile, หมวด "ใหม่/อัปเดต", ปุ่ม รับทราบ

### Changed
- Publish ใช้ได้เฉพาะในไฟล์ `CM Structure Set.skp`; จำ path CSV ไว้ใช้ครั้งต่อไป
- plugin 0.1.0 อ่านรายการ schema 2 ไม่ได้ — ต้องอัปเดตผ่าน Hub

### Removed
- `tools/upload_library.sh` (plugin upload เองแล้ว)

## [0.1.0] - 2026-11-03

### Added
- หน้าต่าง Component Library: หมวดด้านซ้าย (พร้อมจำนวน), ตาราง thumbnail, ค้นหาจาก code / ชื่อ — คลิกแล้ว component ติดเมาส์ให้วาง (ใช้ definition เดิมถ้ามีในงานแล้ว)
- โหลดรายการจาก Azure Blob (`sketchup` / `component-library`) และเก็บ cache ในเครื่อง — offline ใช้รายการและไฟล์ที่เคยโหลดไว้
- เมนู Publish Library…: อ่าน sheet Code List (CSV UTF-8) แล้วแตก component ที่ชื่อตรง Code ใน CM Structure Set เป็นไฟล์ `.skp` + รูป + `index.json` ลงโฟลเดอร์ staging พร้อมสรุป Code ที่ไม่มี component
- `tools/upload_library.sh`: upload ไฟล์ Publish ขึ้น Azure (index.json เป็นไฟล์สุดท้าย)
- ต้อง login SKP CM Extensions Hub (0.4.0 ขึ้นไป)
