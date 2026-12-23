# 6.11 รูปแบบข้อมูล: MessagePack และ CBOR

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Data formats ต้องมีมาก่อน: บทที่ 6
ต่อไป: [13-kernel-hardware](13-kernel-hardware.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** เพิ่มคีย์ที่สาม `"c"` ค่า `true` แล้วคำนวณจำนวนไบต์ใหม่ก่อนรัน

## Read (อ่าน)

โปรแกรมแลกเปลี่ยนข้อมูลเป็นไบต์ MessagePack และ CBOR เป็นรูปแบบไบนารีกะทัดรัดสองแบบ (คล้าย JSON แต่เล็กกว่าและมีข้อมูลไบต์จริง) ไลบรารีทั้งสองมีตัวเขียน (`map(n)` แล้วตามด้วยคีย์และค่า `array(n)` แล้วตามด้วยสมาชิก) และตัวอ่าน และพิมพ์ค่าใด ๆ เป็นข้อความได้ (`show`, `diag`) เพื่อดูข้างใน ค่าที่ใช้คือ `{"a": 1, "b": [2, 3]}` คำนวณด้วยมือ: MessagePack เขียน map ที่มี 2 คู่เป็น `82` ข้อความหนึ่งตัวอักษรเป็น `a1` ตามด้วยตัวอักษร เลขเล็กเป็นตัวมันเอง array ที่มี 2 ตัวเป็น `92` ได้ `82 a1 61 01 a1 62 92 02 03` เก้าไบต์ ส่วน CBOR เขียน map 2 คู่เป็น `a2` ข้อความหนึ่งตัวอักษรเป็น `61` ตามด้วยตัวอักษร array 2 ตัวเป็น `82` ได้ `a2 61 61 01 61 62 82 02 03` เก้าไบต์เท่ากัน (ตารางของทั้งสองอยู่ในสเปก และเทสของไลบรารีใช้ตัวอย่างจากสเปก)

## Show (ดู)

```jex
#import <stdlib>
#import <msgpack>
#import <cbor>

void main() {
    // the same value {"a": 1, "b": [2, 3]} in two binary formats
    MsgpackWriter m = Msgpack::writer();
    m.map(2);
    m.str("a");
    m.integer(1);
    m.str("b");
    m.array(2);
    m.integer(2);
    m.integer(3);
    String mb = m.take();
    CborWriter c = Cbor::writer();
    c.map(2);
    c.text("a");
    c.integer(1);
    c.text("b");
    c.array(2);
    c.integer(2);
    c.integer(3);
    String cb = c.take();
    jout << "msgpack " << mb.len << " bytes " << Msgpack::hex(mb) << " " << Msgpack::show(mb) << "\n";
    jout << "cbor " << cb.len << " bytes " << Cbor::hex(cb) << " " << Cbor::diag(cb) << "\n";
    m.free();
    c.free();
}
```

รัน: `jexcmp 14-data-formats.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
msgpack 9 bytes 82a16101a162920203 {"a": 1, "b": [2, 3]}
cbor 9 bytes a26161016162820203 {"a": 1, "b": [2, 3]}
```

(ฉบับภาษาอังกฤษ: [14-data-formats.md](14-data-formats.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
