# 2.10 ข้อผิดพลาดที่จัดการได้: Result

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 5
ต่อไป: [21-option](21-option.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็น `errors.jex` ต้องมี `#import <stdlib>` สำหรับ `Result`
2. อ่าน `parse`: คืน `Result<int, Error>` คือ `Ok(ตัวเลข)` หรือ `Err(ข้อผิดพลาด)`
3. อ่าน `add`: `parse(a)?` ให้ตัวเลขเมื่อเป็น `Ok` และเมื่อเป็น `Err` ฟังก์ชันคืนข้อผิดพลาดนั้นทันที
4. รันแล้วจับคู่แต่ละบรรทัดผลลัพธ์กับการเรียกที่ทำให้เกิด

**แบบฝึกหัด:** ให้ `parse` ปฏิเสธข้อความที่ยาวเกิน 3 ตัวอักษรด้วยข้อความ `too long` แล้วเรียก `add("1234", "1")`

## Read (อ่าน)

ฟังก์ชันที่อาจล้มเหลวควรบอกไว้ในชนิดของมัน เพื่อให้ผู้เรียกลืมไม่ได้ `Result<T, E>` เก็บค่า (`Ok`) หรือข้อผิดพลาด (`Err`) อย่างใดอย่างหนึ่ง `Error` คือข้อผิดพลาดมาตรฐานที่มี `kind` และ `message` เครื่องหมาย `?` หลังการเรียกคือทางลัดส่งข้อผิดพลาดขึ้นไป: ให้ค่าออกมา หรือออกจากฟังก์ชันพร้อมข้อผิดพลาดเดิม (และคืนสิ่งที่ฟังก์ชันเป็นเจ้าของระหว่างทาง) `Result` ที่เก็บในตัวแปรเปิดด้วย `switch` ซึ่งบังคับให้จัดการทั้งสองกรณี ใช้ `Result` เมื่อคาดว่าผู้เรียกจะจัดการความล้มเหลว และใช้ `try`/`catch` เฉพาะที่การ throw ดีกว่าจริง ๆ

## Show (ดู)

```jex
#import <stdlib>

Result<int, Error> parse(String s) {
    if s.len == 0 { return Result<int, Error>::Err(Error::make(ErrorKind::Invalid, "empty text")); }
    return Result<int, Error>::Ok(s.to_int());
}

Result<int, Error> add(String a, String b) {
    int x = parse(a)?;
    int y = parse(b)?;
    return Result<int, Error>::Ok(x + y);
}

void show(Result<int, Error> r) {
    switch r {
        Result::Ok(v): { jout << "ok " << v << "\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
}

void main() {
    show(add("20", "22"));
    show(add("20", ""));
    show(add("", "22"));
}
```

รัน: `jexcmp 20-errors-result.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
ok 42
error: empty text
error: empty text
```

`add("20", "22")` ได้ `Ok(42)` ในการเรียกที่สอง ข้อความที่สองว่าง `parse` จึงให้ `Err` `?` ออกจาก `add` และ `show` พิมพ์ข้อความ ในการเรียกที่สามข้อความแรกว่าง: ข้อผิดพลาดออกที่ `?` ตัวแรก และ `parse` ตัวที่สองไม่ถูกรันเลย

(ฉบับภาษาอังกฤษ: [20-errors-result.md](20-errors-result.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
