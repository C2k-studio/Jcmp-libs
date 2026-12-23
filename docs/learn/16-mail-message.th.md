# 6.7 จดหมายอิเล็กทรอนิกส์: อ่านข้อความ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Mail ต้องมีมาก่อน: บทที่ 14
ต่อไป: [17-gui-layout](17-gui-layout.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** เปลี่ยน subject เป็น `Hello` ธรรมดา (ไม่มี encoded word) แล้วรันใหม่

## Read (อ่าน)

อีเมลคือข้อความที่มี header บรรทัดว่าง และตัวเนื้อหา `<mime>` อ่านมัน: ยกเลิกการพับบรรทัดของ header ถอดรหัส encoded word (`=?utf-8?B?...?=` คือ base64 ของ UTF-8 ที่นี่เป็นคำไทย `สวัสดี`) และถอดรหัสเนื้อหาตาม `Content-Transfer-Encoding` (`quoted-printable`: `=C3=A9` คือสองไบต์ของ `é` และ `=E2=9C=93` คือสามไบต์ของ `✓`) ข้อความที่เสียไม่ทำให้การอ่านหยุด ตรวจด้วยมือ: เนื้อหา `café ✓` ยาว 3 + 2 + 1 + 3 = 9 ไบต์ ไลบรารี `<smtp>` `<imap>` `<pop3>` และ `<oauth>` ส่งและดึงข้อความเหล่านี้ผ่าน TLS ทดสอบกับเซิร์ฟเวอร์ที่เขียนสำหรับเทส และหน้าของแต่ละตัวแสดงทุกคำสั่ง

## Show (ดู)

```jex
#import <stdlib>
#import <mime>

void main() {
    String raw = "From: Ann <ann@example.org>\r\nTo: bob@example.org\r\nSubject: =?utf-8?B?4Liq4Lin4Lix4Liq4LiU4Li1?=\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Transfer-Encoding: quoted-printable\r\n\r\ncaf=C3=A9 =E2=9C=93\r\n";
    MimeMsg m = Mime::parse(raw);
    jout << "subject: " << m.header("subject") << "\n";
    jout << "from: " << m.header("from") << "\n";
    String body = m.first_text("text/plain");
    jout << "body: " << body.trim() << " (" << body.trim().len << " bytes)\n";
    m.free();
}
```

รัน: `jexcmp 16-mail-message.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
subject: สวัสดี
from: Ann <ann@example.org>
body: café ✓ (9 bytes)
```

(ฉบับภาษาอังกฤษ: [16-mail-message.md](16-mail-message.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
