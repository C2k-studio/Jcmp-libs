# 2.3 เลือกตามค่า: switch

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 22
ต่อไป: [51-functions](51-functions.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `switch.jex`
2. อ่าน `apply`: แต่ละสาขาคือ `Value:` แล้วคำสั่งหรือบล็อก `{ }`; `_:` คือที่เหลือทั้งหมด
3. อ่าน `word`: หนึ่งสาขามีหลายค่าได้ `1, 2, 3:`
4. คำนวณผลลัพธ์หกตัวแล้วรัน

**แบบฝึกหัด:** เพิ่มสาขา `4, 5:` ที่คืน `medium` แล้วทดสอบ `word(5)`

## Read (อ่าน)

`switch x { ... }` เลือกสาขาตามค่าของ `x` ไม่มี fall-through: ทำเฉพาะสาขาที่เลือก และไม่ต้องใช้ `break` `_` คือสาขาของค่าอื่นทั้งหมด หนึ่งสาขาระบุหลายค่าได้ (`1, 2, 3:`) บน enum `switch` ที่ขาดสมาชิกและไม่มี `_` จะได้คำเตือน (`-Wswitch`) การเพิ่มสมาชิกใน enum จึงทำให้เห็นทุกที่ที่ต้องแก้ (คำ `case` และ `default` แบบ C สงวนไว้แต่ใช้เป็นคำสั่งในคอมไพเลอร์นี้ไม่ได้: ดูบท 3.1)

## Show (ดู)

```jex
enum class Kind { Num, Plus, Minus };

int apply(Kind k, int a, int b) {
    int r = 0;
    switch k {
        Kind::Plus: r = a + b;
        Kind::Minus: { r = a - b; r += 0; }
        _: r = -1;
    }
    return r;
}

String word(int n) {
    switch n {
        1, 2, 3: return "small";
        10: return "ten";
        _: return "other";
    }
    return "";
}

void main() {
    jout << apply(Kind::Plus, 3, 4) << " " << apply(Kind::Minus, 9, 4) << " " << apply(Kind::Num, 1, 1) << "\n";
    jout << word(2) << " " << word(10) << " " << word(7) << "\n";
}
```

รัน: `jexcmp 50-switch.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
7 5 -1
small ten other
```

`Plus` ได้ 3 + 4 = 7; `Minus` ได้ 9 - 4 = 5; `Num` ไม่มีสาขา จึงเป็น `_` ได้ -1 ส่วนตัวเลข: 2 อยู่ใน `1, 2, 3` จึง `small`; 10 คือ `ten`; 7 คือ `other`

(ฉบับภาษาอังกฤษ: [50-switch.md](50-switch.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
