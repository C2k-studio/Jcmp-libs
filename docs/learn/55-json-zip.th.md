# 6.14 ฟอร์แมตข้อมูล: JSON และ DEFLATE

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Data formats ต้องมีมาก่อน: บทที่ 14
ต่อไป: หน้าของแต่ละไลบรารี (`docs/NAME.md`) หัวไฟล์ของไลบรารี และ `docs/LIBRARY-STYLE.md`

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `formats.jex` ต้องมี `<data>` (ไลบรารีมาตรฐาน สำหรับ `Json`) และ `<zipcore>` (ไลบรารี)
2. `Json::parse` ให้ `Result` ที่มีเอกสาร คุณเดินในมันด้วยหมายเลขโหนด: `root()`, `get(node, name)`, `at(node, i)`, `text`, `integer`, `len`
3. `Zipcore::deflate` บีบอัดข้อความและ `inflate` เอากลับมา `crc32` คือเลขตรวจของไฟล์
4. คำนวณผลลัพธ์ (CRC-32 ของ `123456789` คือค่าตรวจที่รู้จักกัน 3421780262) แล้วรัน

**แบบฝึกหัด:** อ่านข้อความ JSON ที่มี object ซ้อนแล้วพิมพ์ตัวเลขจากข้างใน

## Read (อ่าน)

JSON คือฟอร์แมตข้อความที่โปรแกรมบนเว็บส่วนใหญ่ใช้: object `{"name": value}`, รายการ `[...]`, ข้อความ ตัวเลข true false null เอกสารถูกอ่านครั้งเดียวเป็นตารางโหนด คุณจึงขอส่วนหนึ่งด้วยพ่อแม่และชื่อหรือตำแหน่ง และคืนเอกสารเมื่อเสร็จ `Json::quote` เขียนข้อความพร้อมเครื่องหมายคำพูดและ escape ที่ JSON ต้องใช้ DEFLATE คือการบีบอัดข้างใน ZIP, PNG และ gzip: `deflate` ทำให้ไบต์เล็กลงเมื่อข้อมูลซ้ำ (ตัวอักษร `abcabc...` 300 ตัวเหลือไม่กี่สิบไบต์) `inflate` สร้างกลับและบอกว่าข้อมูลดีหรือไม่ (`ok`) และ CRC-32 ของไบต์คือวิธีที่ไฟล์ ZIP ตรวจว่าไม่มีอะไรเปลี่ยน ค่า `3421780262` ของ `123456789` คือค่าตรวจมาตรฐานของ CRC-32: ไลบรารีที่ได้เลขอื่นผิด

## Show (ดู)

```jex
#import <stdlib>
#import <data>
#import <zipcore>

void main() {
    Result<JsonDoc, Error> r = Json::parse("{\"name\":\"Ann\",\"age\":31,\"tags\":[\"a\",\"b\"]}");
    JsonDoc d = r.take();
    i64 root = d.root();
    i64 tags = d.get(root, "tags");
    jout << d.text(d.get(root, "name")) << " " << d.integer(d.get(root, "age")) << " " << d.len(tags) << " " << d.text(d.at(tags, 1)) << "\n";
    jout << Json::quote("a\"b") << "\n";
    d.free();
    String data = "";
    for i in 0..100 { data.append("abc"); }
    String z = Zipcore::deflate(data);
    bool ok = false;
    String back = Zipcore::inflate(z, @ok);
    jout << Zipcore::crc32("123456789") << " " << data.len << " " << (z.len < data.len) << " " << ok << " " << (back == data) << "\n";
}
```

รัน: `jexcmp 55-json-zip.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
Ann 31 2 b
"a\"b"
3421780262 300 true true true
```

บรรทัดแรกอ่านเอกสาร: ชื่อ `Ann` อายุ 31 รายการ tags มี 2 ตัวและตัวที่สองคือ `b` `Json::quote` ใส่เครื่องหมายคำพูดและ backslash: `"a\"b"` บรรทัดสุดท้าย: ค่าตรวจ CRC-32; ข้อความคือ `abc` 100 ครั้ง = 300 ไบต์; รูปที่บีบสั้นกว่า (`true`); `inflate` บอก `ok` (`true`) และคืนข้อความเดิม (`true`)

(ฉบับภาษาอังกฤษ: [55-json-zip.md](55-json-zip.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
