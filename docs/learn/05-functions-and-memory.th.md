# ฟังก์ชัน pointer และหน่วยความจำ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ ต้องมีมาก่อน: บทที่ 4
ต่อไป: [06-using-libraries](06-using-libraries.th.md)

ฟังก์ชันมีชนิด ชื่อ และพารามิเตอร์ `return` ส่งค่ากลับ พารามิเตอร์ถูกคัดลอก ถ้าอยากให้ฟังก์ชันแก้ตัวแปรของคุณ ให้ส่งที่อยู่ด้วย `@n` แล้วรับเป็น `int^ v` (pointer; `v[0]` คือค่าที่ชี้อยู่) `String` ที่สร้างด้วย `+` เป็นเจ้าของหน่วยความจำของตัวเอง คืนด้วย `free()` เมื่อไม่ใช้แล้ว (โปรแกรมที่รันด้วย `jexcmp -d` จะบอกว่าลืมอะไร)

```jex
int square(int x) { return x * x; }
void bump(int^ v) { v[0] = v[0] + 1; }

void main() {
    int n = 4;
    bump(@n);
    jout << square(n) << "\n";
    String s = "ab";
    String t = s + "cd";
    jout << t << " " << t.len << "\n";
    s.free();
    t.free();
}
```

รัน: `jexcmp 05-functions-and-memory.jex -o prog && ./prog` (บทที่ใช้ไลบรารีต้องมีไลบรารีนั้นด้วย: `jex install NAME` หรือ `J2K_PATH=<clone>/libs`) ผลลัพธ์คือ:

```text
25
abcd 4
```

**ลองดู:** เขียน `void twice(int^ v)` ที่เพิ่มค่าเป็นสองเท่า

(ฉบับภาษาอังกฤษ: [05-functions-and-memory.md](05-functions-and-memory.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
