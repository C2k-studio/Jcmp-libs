# 2.13 pointer และ function pointer

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 5
ต่อไป: [53-strings](53-strings.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `pointers.jex`
2. `int^ p = @x;` คือ pointer ไปยัง `x` `p^` คือค่าที่มันชี้ `q[2]` ใช้ดัชนีเป็นจำนวนสมาชิก
3. `int(int, int)^ op = add;` คือ pointer ไปยังฟังก์ชัน `op(3, 4)` เรียกมัน
4. คำนวณผลลัพธ์ห้าตัวด้วยมือแล้วรัน

**แบบฝึกหัด:** เขียน `void swap(int^ a, int^ b)` แล้วสลับตัวแปรสองตัว

## Read (อ่าน)

`^` หลังชนิดหมายถึง pointer ไปยังชนิดนั้น `@` เอาที่อยู่ของตัวแปร สมาชิก (`@a[i]`) หรือฟิลด์ (`@s.f`) `p^` คือสิ่งที่ถูกชี้ pointer ทำให้ฟังก์ชันเปลี่ยนตัวแปรของผู้เรียกได้ และให้สองส่วนของโปรแกรมใช้ค่าเดียวร่วมกัน `null` คือ pointer ที่ไม่ชี้ไปไหน และการใช้มันเป็นค่าคือบั๊กที่ build แบบ `-d` หยุดพร้อมข้อความ ไม่มี `p + 1`: ใช้ดัชนี `p[i]` (นับเป็นสมาชิก) ชื่อฟังก์ชันเป็นค่าด้วย: `int(int, int)^` คือชนิด "pointer ไปยังฟังก์ชันที่รับ int สองตัวและให้ int" และคอมไพเลอร์ตรวจ signature ตอนกำหนดค่า

## Show (ดู)

```jex
fn add(int a, int b) { return a + b; }
fn mul(int a, int b) { return a * b; }
fn apply(int(int, int)^ f, int x, int y) { return f(x, y); }

void main() {
    int x = 10;
    int^ p = @x;
    p^ = p^ + 5;
    int a[3];
    int^ q = @a;
    q[2] = 7;
    int(int, int)^ op = add;
    jout << x << " " << a[2] << " " << op(3, 4) << " ";
    op = mul;
    jout << apply(op, 3, 4) << "\n";
    int(int, int)^ none = null;
    if none == null { jout << "empty\n"; }
}
```

รัน: `jexcmp 52-pointers.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
15 7 7 12
empty
```

`x` เป็น 10 และ `p^ = p^ + 5` ทำให้เป็น 15 `q[2] = 7` เขียนลงอาร์เรย์ `a`: 7 `op` คือ `add`: 3 + 4 = 7 จากนั้น `op = mul` และ `apply(op, 3, 4)` คือ 12 `none` เป็น `null` จึงพิมพ์ `empty`

(ฉบับภาษาอังกฤษ: [52-pointers.md](52-pointers.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
