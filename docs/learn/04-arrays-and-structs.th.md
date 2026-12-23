# 2.5 อาร์เรย์ struct และ enum

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 3
ต่อไป: [05-functions-and-memory](05-functions-and-memory.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** เพิ่มฟิลด์ `int z` ใน `Point` แล้วพิมพ์ค่านั้น

## Read (อ่าน)

`int[] a = arr(4)` สร้างอาร์เรย์ที่ขยายได้ (เลข 4 คือที่ว่างเริ่มต้น) `push` เพิ่มค่า `a[i]` อ่านค่า `a.len` นับจำนวน `struct` รวมค่าไว้ด้วยกัน `Point p = {1, 2}` ใส่ค่าตามลำดับของฟิลด์ `enum class` คือรายการชื่อ เช่น `Color::Blue` หน่วยความจำที่สร้างด้วย `arr` คืนได้ด้วย `free()`

## Show (ดู)

```jex
struct Point { int x; int y; }
enum class Color { Red, Green, Blue };

void main() {
    int[] a = arr(4);
    a.push(10);
    a.push(20);
    a.push(30);
    int sum = 0;
    for i in 0..a.len { sum += a[i]; }
    Point p = {1, 2};
    p.x = 5;
    Color c = Color::Blue;
    String name = "none";
    if c == Color::Blue { name = "blue"; }
    jout << a.len << " " << sum << " " << p.x + p.y << " " << name << "\n";
    a.free();
}
```

รัน: `jexcmp 04-arrays-and-structs.jex -o prog && ./prog` (บทที่ใช้ไลบรารีต้องมีไลบรารีนั้นด้วย: `jex install NAME` หรือ `J2K_PATH=<clone>/libs`) ผลลัพธ์คือ:

```text
3 60 7 blue
```

(ฉบับภาษาอังกฤษ: [04-arrays-and-structs.md](04-arrays-and-structs.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
