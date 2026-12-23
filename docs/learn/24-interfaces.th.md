# 2.7 หลายรูปร่าง เรียกครั้งเดียว: interface

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 23
ต่อไป: [25-tasks](25-tasks.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `shapes2.jex`
2. `itf Shape` ระบุเมธอดโดยไม่มีตัวโปรแกรม struct บอก `impl Shape` และเขียนครบทุกตัว (ขาดตัวหนึ่งคือข้อผิดพลาดตอนคอมไพล์)
3. `twice(Shape^ a)` รับ pointer ไปยัง interface: ใช้ได้กับทุก struct ที่ implement มัน
4. ส่ง `@q` และ `@r` (ที่อยู่) แล้วคำนวณผลทั้งสองด้วยมือ

**แบบฝึกหัด:** เพิ่ม `Tri` (ฐานและสูง พื้นที่ `b * h / 2`) แล้วส่งให้ `twice`

## Read (อ่าน)

interface คือคำมั่นเรื่องเมธอด ไม่ใช่เรื่องข้อมูล ฟังก์ชัน `twice` ไม่รู้ว่าได้สี่เหลี่ยมจัตุรัสหรือสี่เหลี่ยมผืนผ้า รู้แค่ว่าสิ่งนั้น `grow` ได้และให้ `area` ได้ การเรียกถูกเลือกตอนโปรแกรมรัน นี่คือวิธีเขียนโค้ดที่ทำงานกับสิ่งที่ยังไม่ได้เขียน: ฟังก์ชันวาดที่รับ `Shape` ใดก็ได้ ไดรเวอร์ที่รับอุปกรณ์ใดก็ได้ (การสืบทอดด้วย `virtual` และ `override` ก็มี interface เบากว่าเพราะไม่มีข้อมูลฐาน)

## Show (ดู)

```jex
itf Shape {
    double area(self);
    fnv grow(self, double k);
}

struct Sq impl Shape {
    double s;
    fnv init(self) { }
    double area(self) { return self.s * self.s; }
    fnv grow(self, double k) { self.s = self.s * k; }
}

struct Rect impl Shape {
    double w;
    double h;
    fnv init(self) { }
    double area(self) { return self.w * self.h; }
    fnv grow(self, double k) { self.w = self.w * k; self.h = self.h * k; }
}

double twice(Shape^ a) { a^.grow(2.0); return a^.area(); }

void main() {
    Sq q;
    q.init();
    q.s = 3.0;
    Rect r;
    r.init();
    r.w = 2.0;
    r.h = 5.0;
    jout << twice(@q) << " " << twice(@r) << "\n";
}
```

รัน: `jexcmp 24-interfaces.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
36.000000 40.000000
```

สี่เหลี่ยมจัตุรัสด้าน 3 ขยายเป็นด้าน 6: พื้นที่ 36 สี่เหลี่ยมผืนผ้า 2 คูณ 5 ขยายเป็น 4 คูณ 10: พื้นที่ 40 ทั้งสองผ่านฟังก์ชัน `twice` เดียวกัน

(ฉบับภาษาอังกฤษ: [24-interfaces.md](24-interfaces.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
