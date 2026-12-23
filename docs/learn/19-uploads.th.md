# 6.6 เครือข่าย: อัปโหลดไฟล์

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Networking ต้องมีมาก่อน: บทที่ 18
ต่อไป: [20-errors-result](20-errors-result.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** เพิ่มไฟล์ที่มีไบต์ `--` อยู่ข้างใน แล้วตรวจว่าอ่านกลับได้ครบ

## Read (อ่าน)

ฟอร์มเว็บที่ส่งไฟล์ใช้ `multipart/form-data`: ส่วนต่าง ๆ คั่นด้วยคำ boundary แต่ละส่วนมี header ของตัวเองและไบต์ของมัน `<multipart>` สร้างเนื้อหาแบบนี้ (`field` สำหรับข้อความ `file` สำหรับไฟล์พร้อมชื่อและชนิด `content_type()` คือ header ที่ต้องส่งคู่กัน) และอ่านกลับได้ ตรวจด้วยมือ: ฟิลด์ `title` มีค่า `holiday` (7 ไบต์) ไฟล์ `a.txt` มี `line1` ขึ้นบรรทัด และ `line2` (5 + 2 + 5 = 12 ไบต์) การขึ้นบรรทัดในไฟล์ถูกเก็บไว้ตรง ๆ: การขึ้นบรรทัดก่อน boundary ไม่ใช่ส่วนของข้อมูล boundary สุ่มและยาว จึงไม่บังเอิญอยู่ในข้อมูล

## Show (ดู)

```jex
// build an upload body, then read it back as a server would
#import <stdlib>
#import <multipart>

fnv main() {
    MultipartBuild b = Multipart::builder();
    b.field("title", "holiday");
    b.file("photo", "a.txt", "text/plain", "line1\r\nline2");
    MultipartForm f = Multipart::parse(b.content_type(), b.body());
    for i in 0..f.count() { jout << f.name(i) << " [" << f.filename(i) << "] " << f.data(i).len << " bytes\n"; }
    jout << f.get("title") << "\n";
    f.free();
    b.free();
}
```

รัน: `jexcmp 19-uploads.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
title [] 7 bytes
photo [a.txt] 12 bytes
holiday
```

(ฉบับภาษาอังกฤษ: [19-uploads.md](19-uploads.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
