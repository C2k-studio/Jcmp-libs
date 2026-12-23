# 2.9 ฟังก์ชันเดียวสำหรับหลายชนิด: generics

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 22
ต่อไป: [24-interfaces](24-interfaces.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `generic.jex`
2. `largest<T>` มีพารามิเตอร์ชนิด `T` ใน `<>` หลังชื่อ
3. เรียกด้วยจำนวนเต็มและด้วย double: คอมไพเลอร์หา `T` จากอาร์กิวเมนต์เอง
4. สร้าง `Pair<int, double>`: struct ต้องเขียนชนิดเสมอ

**แบบฝึกหัด:** เขียน `T smallest<T>(T a, T b)` แล้วใช้กับ double สองตัว

## Read (อ่าน)

ถ้าไม่มี generics คุณต้องเขียน `largest_int` และ `largest_double` ข้อความเดียวกันสองครั้ง generic เขียนครั้งเดียว และคอมไพเลอร์สร้างสำเนาจริงหนึ่งชุดต่อหนึ่งชนิดที่คุณใช้ (`largest<int>` กลายเป็นฟังก์ชัน `largest__int`) จึงไม่มีต้นทุนตอนรัน ชนิดต้องตรงกัน: `largest(1, 2.5)` เป็นข้อผิดพลาด เพราะ `T` เป็นทั้งสองไม่ได้ ให้เขียน `largest<double>(1.0, 2.5)` หรือแปลงชนิด generic ต้องเขียนก่อนที่แรกที่ใช้มัน

## Show (ดู)

```jex
T largest<T>(T a, T b) { if a > b { return a; } return b; }
struct Pair<A, B> { A first; B second; }

void main() {
    jout << largest(3, 9) << " " << largest<int>(12, 4) << " " << largest(2.5, 1.5) << "\n";
    Pair<int, double> p = {1, 2.5};
    p.first = p.first + 10;
    jout << p.first << " " << p.second << "\n";
}
```

รัน: `jexcmp 23-generics.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
9 12 2.500000
11 2.500000
```

`largest(3, 9)` คือ 9 `largest<int>(12, 4)` คือ 12 (เขียนชนิดเอง) `largest(2.5, 1.5)` คือ 2.5 และ `double` พิมพ์ทศนิยมหกหลัก คู่เริ่มที่ `{1, 2.5}` ส่วนแรกบวกเพิ่ม 10: 11 และ 2.500000

(ฉบับภาษาอังกฤษ: [23-generics.md](23-generics.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
