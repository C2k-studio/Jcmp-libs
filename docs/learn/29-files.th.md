# ไฟล์: เขียน อ่าน ตรวจ ลบ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 20
ต่อไป: หน้าของแต่ละไลบรารี (`docs/NAME.md`) หัวไฟล์ของไลบรารี และ `docs/LIBRARY-STYLE.md`

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `files.jex` รันในโฟลเดอร์ที่เขียนได้
2. `Fs::write_text` สร้างไฟล์ `Fs::append_text` ต่อท้าย
3. `Fs::read_lines` คืน `Result` เปิดด้วย `switch`
4. ลบไฟล์แล้วถาม `Fs::exists` อีกครั้ง จากนั้นอ่านไฟล์ที่ไม่มีและดูกรณี `Err`

**แบบฝึกหัด:** เขียน 3 บรรทัดด้วย `append_text` ในลูปแล้วอ่านกลับด้วย `read_lines`

## Read (อ่าน)

ทุกอย่างที่แตะโลกภายนอกล้มเหลวได้ (ไม่มีไฟล์ ไม่มีสิทธิ์) การเรียกไฟล์จึงให้ `Result` (หรือให้คำตอบตรง ๆ เมื่อล้มเหลวไม่ได้ เช่น `Fs::exists`) ไฟล์ในตัวอย่างยาว 12 ไบต์ (`hello\nworld\n`) บวก 5 (`again`) = 17 อ่านเป็นบรรทัดได้ 3 บรรทัด บรรทัดสุดท้ายไม่มีตัวจบบรรทัด `Fs::size` ก็เป็น `Result` (ไฟล์อาจหายไป): `.unwrap()` เอาตัวเลขเมื่อมั่นใจว่ามีอยู่ โฟลเดอร์ทำงานแบบเดียวกัน (`Dir::make`, `Dir::list`) และ `Env::get` ให้ `Option` เพราะตัวแปรอาจไม่มี

## Show (ดู)

```jex
#import <stdlib>

void main() {
    String path = "learn-29.tmp";
    Fs::write_text(path, "hello\nworld\n");
    Fs::append_text(path, "again");
    jout << Fs::exists(path) << " " << Fs::size(path).unwrap() << "\n";
    switch Fs::read_lines(path) {
        Result::Ok(lines): { jout << lines.len << " " << lines[0] << " " << lines[2] << "\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
    Fs::remove(path);
    jout << Fs::exists(path) << "\n";
    switch Fs::read_text("no-such-file.txt") {
        Result::Ok(t): { jout << "found\n"; }
        Result::Err(e): { jout << "not found\n"; }
    }
}
```

รัน: `jexcmp 29-files.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
true 17
3 hello again
false
not found
```

ไฟล์มีอยู่และยาว 17 ไบต์ มี 3 บรรทัด บรรทัดแรกคือ `hello` บรรทัดสุดท้ายคือ `again` หลัง `Fs::remove` ไฟล์ไม่มีแล้ว การอ่านไฟล์ที่ไม่มีเข้าสาขา `Err`

(ฉบับภาษาอังกฤษ: [29-files.md](29-files.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
