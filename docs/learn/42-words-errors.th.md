# 3.4 คำสงวน: ข้อผิดพลาดและค่าความจริง

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [43-words-functions](43-words-functions.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `errors2.jex`
2. `throw "ข้อความ"` ยกข้อผิดพลาด `try { } catch (e) { }` รับมัน: `e` คือข้อความ
3. การเรียกแรกปกติ ครั้งที่สอง throw และบรรทัดหลังมันไม่ถูกรัน
4. `true` และ `false` คือสองค่าของ `bool` การเปรียบเทียบให้ค่าใดค่าหนึ่ง

**แบบฝึกหัด:** หาร 7 ด้วย 0 ใน `try` ในลูปของเลข 3 ตัวแล้วพิมพ์ผลหรือข้อผิดพลาดของแต่ละตัว

## Read (อ่าน)

`try`/`catch`/`throw` จัดการสิ่งที่ข้อมูลทำให้เกิดได้ เช่น การหารด้วยศูนย์ที่ผู้เรียกขอมาเพราะข้อมูลเข้าผิด โยนได้เฉพาะข้อความ บั๊กของโปรแกรม (ดัชนีนอกอาร์เรย์) ไม่ใช่ exception: โปรแกรมหยุดด้วย `panic` สำหรับความล้มเหลวที่คาดว่าผู้เรียกจะจัดการ ควรใช้ `Result` (บทที่ 2.10) `true` และ `false` คือค่าของ `bool` และ `jout` พิมพ์เป็นคำ

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `try` | start of error handling | used in the Show part |
| `catch` | handle the error of `try` | used in the Show part |
| `throw` | raise an error | used in the Show part |
| `true` | the value yes | used in the Show part |
| `false` | the value no | used in the Show part |

## Show (ดู)

```jex
fn divide(int a, int b) {
    if b == 0 { throw "division by zero"; }
    return a / b;
}

void main() {
    try {
        jout << divide(10, 2) << "\n";
        jout << divide(1, 0) << "\n";
    } catch (e) {
        jout << "error: " << e << "\n";
    }
    bool yes = true;
    bool no = false;
    jout << yes << " " << no << " " << (1 < 2) << " " << (2 < 1) << "\n";
}
```

รัน: `jexcmp 42-words-errors.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
5
error: division by zero
true false true false
```

`divide(10, 2)` คือ 5 `divide(1, 0)` throw ก่อนให้ค่า โปรแกรมจึงกระโดดไป `catch` แล้วพิมพ์ข้อความ ค่าความจริงสี่ตัว: `true`, `false`, `1 < 2` เป็นจริง, `2 < 1` เป็นเท็จ

(ฉบับภาษาอังกฤษ: [42-words-errors.md](42-words-errors.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
