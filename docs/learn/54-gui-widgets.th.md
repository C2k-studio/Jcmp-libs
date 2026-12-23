# 6.10 หน้าต่าง: tabs และตาราง

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Windows (jexui) ต้องมีมาก่อน: บทที่ 17
ต่อไป: [55-json-zip](55-json-zip.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `widgets.jex`
2. เพิ่มแถบ tab และตารางในคอลัมน์เดียวกัน ตารางมีขนาดคงที่ 200 คูณ 36
3. ส่งเมาส์และปุ่มแล้วอ่านคำตอบของแต่ละครั้ง: `tab:...`, `select:...`
4. คำนวณห้าบรรทัดด้วยมือ (ขนาดและตำแหน่งอยู่ในส่วน Read) แล้วรัน

**แบบฝึกหัด:** ซ่อนตารางด้วย `u.set_hidden("t", true)` เรียก `layout` อีกครั้งแล้วบอกว่ามันอยู่ที่ไหนตอนนี้

## Read (อ่าน)

แถบ tab เป็นวิดเจ็ตเดียว: ชื่อเขียนเป็น `One|Two|Three` แต่ละ tab กว้างเท่าชื่อ (ตัวอักษรละ 8 จุด) บวก 16 (`One` กว้าง 40, `Two` 40 และ `Three` 56: เริ่มที่ 0, 40 และ 80) การกดที่ x = 45 อยู่ใน tab ที่สอง: คำตอบคือ `tab:tabs:1` ปุ่ม Right ย้ายไปอันที่สาม: `tab:tabs:2` ตารางรับบรรทัดหัวและแถว (`name|size` แล้ว `ab|1` ...) หัวอยู่กับที่และแถวเลื่อน ตารางสูง 36 จุดแสดงหัวและหนึ่งแถว ตารางเริ่มใต้แถบ tab (สูง 24) แถวแรกจึงอยู่ที่ y 42 ถึง 58: การกดที่ y = 45 เลือกแถว 0 (`select:t:0`) Down ได้แถว 1 และ End ได้แถวสุดท้ายคือ 2 (มีแถวข้อมูลสามแถว) ภาพถูกวาดบน `SoftCanvas` (ไม่ต้องมีหน้าต่าง): tab ที่เลือกทาด้วยสี accent ที่เหลือด้วยสี panel

## Show (ดู)

```jex
#import <stdlib>
#import <softcanvas>
#import <jexui>

void main() {
    Jexui u = Jexui::make();
    i64 tabs = u.tabs(0, "tabs", "One|Two|Three");
    i64 table = u.table(0, "t", "name|size\nab|1\ncdef|22\ng|3");
    u.set_size(table, 200, 36);
    u.layout(300, 100);
    jout << u.mouse(1, 45, 5) << "\n";
    jout << u.key(Jexui::RIGHT()) << "\n";
    jout << u.mouse(1, 10, 45) << "\n";
    jout << u.key(Jexui::DOWN()) << " " << u.key(Jexui::END()) << "\n";
    jout << "selected row " << u.selected("t") << " of " << u.lines(table) << "\n";
    SoftCanvas sc;
    sc.make(300, 100);
    u.draw(@sc);
    jout << (sc.get(82, 2) == u.c_accent) << " " << (sc.get(2, 2) == u.c_panel) << "\n";
    sc.free();
    u.free();
}
```

รัน: `jexcmp 54-gui-widgets.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
tab:tabs:1
tab:tabs:2
select:t:0
select:t:1 select:t:2
selected row 2 of 3
true true
```

การกดครั้งแรกได้ `tab:tabs:1` ปุ่ม Right ได้ `tab:tabs:2` การกดในตารางเลือกแถว 0 จากนั้น Down ได้แถว 1 และ End ได้แถว 2 ตารางมี 3 แถวข้อมูลและแถว 2 ถูกเลือก ในภาพพิกเซล (82, 2) เป็นของ tab ที่สาม (ที่เลือก): สี accent: `true` พิกเซล (2, 2) เป็นของ tab แรก (ที่ไม่เลือก): สี panel: `true`

(ฉบับภาษาอังกฤษ: [54-gui-widgets.md](54-gui-widgets.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
