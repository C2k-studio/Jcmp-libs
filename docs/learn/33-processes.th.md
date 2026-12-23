# รันโปรแกรมอื่น

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 29
ต่อไป: หน้าของแต่ละไลบรารี (`docs/NAME.md`) หัวไฟล์ของไลบรารี และ `docs/LIBRARY-STYLE.md`

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `run.jex` ต้องมี `#import <process>`
2. `Process::sh("...")` รันหนึ่งบรรทัดด้วย shell และให้ `Result<Output, Error>`
3. เปิดด้วย `switch`: `o.status` คือรหัสออก `o.out` คือสิ่งที่โปรแกรมพิมพ์
4. เปลี่ยนคำสั่งที่สองเป็น `exit 0` แล้วบอกว่าจะพิมพ์อะไร

**แบบฝึกหัด:** รัน `ls` กับโฟลเดอร์ที่ไม่มีแล้วพิมพ์ status และข้อความผิดพลาด (`o.err`)

## Read (อ่าน)

เครื่องมือมักต้องใช้เครื่องมืออื่น: `git`, `tar`, คอมไพเลอร์ `<process>` เริ่มโปรแกรมแล้วเอาทุกอย่างกลับมา: สิ่งที่มันพิมพ์ สิ่งที่พิมพ์เป็นข้อผิดพลาด และการจบ (`status` คือรหัสออก: 0 คือสำเร็จ 127 คือเริ่มไม่ได้ 128 + n คือถูกสัญญาณ n ฆ่า) โปรแกรมที่ไม่จบหยุดได้ด้วยขีดเวลาของ `Process::run` การเริ่มโปรแกรมที่คุณไม่ได้เขียนมีความเสี่ยง: อย่าเอาข้อความจากคนแปลกหน้าใส่ในบรรทัดคำสั่ง

## Show (ดู)

```jex
#import <stdlib>
#import <process>

void main() {
    switch Process::sh("echo hi | tr a-z A-Z") {
        Result::Ok(o): { jout << o.status << " [" << o.out.trim() << "]\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
    switch Process::sh("exit 3") {
        Result::Ok(o): { jout << "status " << o.status << "\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
}
```

รัน: `jexcmp 33-processes.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
0 [HI]
status 3
```

`echo hi | tr a-z A-Z` พิมพ์ `HI` และจบด้วย status 0 (ไลบรารีให้ `HI` กับตัวจบบรรทัด `trim` ตัดตัวจบบรรทัดออก) `exit 3` ไม่พิมพ์อะไรและจบด้วย status 3

(ฉบับภาษาอังกฤษ: [33-processes.md](33-processes.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
