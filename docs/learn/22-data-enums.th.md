# 2.6 enum ที่พกค่า

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 21
ต่อไป: [23-generics](23-generics.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `shapes.jex`
2. แต่ละสมาชิกพกค่าของตัวเองได้: `Circle(r)`, `Rect(w, h)`, ส่วน `Empty` ไม่พกอะไร
3. อ่าน `switch`: แต่ละ case ระบุสมาชิกและตั้งชื่อให้ค่า (`Rect(w, h)`) ส่วน `_` คือที่เหลือทั้งหมด
4. ตรวจด้วยมือ: `Rect(2, 3)` มีพื้นที่ 6 และ 4 มุม

**แบบฝึกหัด:** เพิ่ม `Triangle(int b, int h)` และให้ `area_of_box` คืน `b * h / 2` สำหรับมัน

## Read (อ่าน)

enum ธรรมดาคือรายการชื่อ enum ที่พกค่าคือสิ่งเดียวที่เป็นสมาชิกต่างกันในเวลาต่างกัน: คอมไพเลอร์เก็บ tag และค่าของสมาชิกที่อยู่ข้างใน คุณจึงอ่านความกว้างของวงกลมโดยพลาดไม่ได้ `switch` ตรวจว่าจัดการทุกสมาชิกครบ เว้นแต่มี `_` `Option` และ `Result` ก็เป็น enum แบบนี้ และของคุณก็มีเมธอดได้ (`corners` ในตัวอย่าง)

## Show (ดู)

```jex
enum class Shape { Circle(int r), Rect(int w, int h), Empty;
    int corners(self) {
        switch self^ {
            Shape::Circle(r):  return 0;
            Shape::Rect(w, h): return 4;
            Shape::Empty:      return 0;
        }
        return 0;
    }
};

int area_of_box(Shape s) {
    switch s {
        Shape::Rect(w, h): return w * h;
        _:                 return 0;
    }
    return 0;
}

void main() {
    Shape a = Shape::Rect(2, 3);
    Shape b = Shape::Circle(5);
    Shape c = Shape::Empty;
    jout << area_of_box(a) << " " << area_of_box(b) << " " << area_of_box(c) << "\n";
    jout << a.corners() << " " << b.corners() << " " << c.corners() << "\n";
}
```

รัน: `jexcmp 22-data-enums.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
6 0 0
4 0 0
```

`area_of_box` ตอบ 6 สำหรับสี่เหลี่ยมและ 0 สำหรับที่เหลือ (case `_`) `corners` เป็นเมธอดของ enum: 4 สำหรับสี่เหลี่ยม 0 สำหรับวงกลมและรูปว่าง

(ฉบับภาษาอังกฤษ: [22-data-enums.md](22-data-enums.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
