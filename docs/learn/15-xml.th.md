# 6.12 รูปแบบข้อมูล: XML

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Data formats ต้องมีมาก่อน: บทที่ 14
ต่อไป: [16-mail-message](16-mail-message.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** แยกวิเคราะห์ `<a><b></a>` แล้วพิมพ์ `d.error`

## Read (อ่าน)

`<xml>` อ่านเอกสารเป็นต้นไม้: เดินลูกด้วย `first` และ `next` อ่านแอตทริบิวต์ด้วย `attr` และเอาข้อความทั้งหมดในโหนดด้วย `text_of` (entity เช่น `&amp;` กลายเป็นตัวอักษร และ CDATA เป็นข้อความธรรมดา) ตรวจด้วยมือ: item แรกมีข้อความ `apples &amp; pears` ซึ่งอ่านได้ `apples & pears` ตัวที่สองเก็บ `<raw>` เป็นข้อความเพราะอยู่ใน CDATA ตัวเขียนทำกลับกัน: เติม escape ให้ `&` ในแอตทริบิวต์ (`Ann &amp; Bo`) และ `<` ในข้อความ (`1 &lt; 2`) และ `take()` ปิดองค์ประกอบที่ยังเปิดอยู่ เอกสารที่รูปแบบไม่ถูกต้องจะถูกปฏิเสธพร้อมเลขบรรทัด และ DOCTYPE ไม่ขยาย entity เลย

## Show (ดู)

```jex
#import <stdlib>
#import <xml>

void main() {
    XmlDoc d = Xml::parse("<list><item id=\"1\">apples &amp; pears</item><item id=\"2\"><![CDATA[<raw>]]></item></list>");
    if !d.ok { jout << d.error << "\n"; return; }
    i64 n = d.first(d.root());
    while n >= 0 {
        jout << d.attr(n, "id") << ": " << d.text_of(n) << "\n";
        n = d.next(n);
    }
    XmlWriter w = Xml::writer();
    w.start("note");
    w.attr("to", "Ann & Bo");
    w.text("1 < 2");
    jout << w.take() << "\n";
    w.free();
    d.free();
}
```

รัน: `jexcmp 15-xml.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
1: apples & pears
2: <raw>
<note to="Ann &amp; Bo">1 &lt; 2</note>
```

(ฉบับภาษาอังกฤษ: [15-xml.md](15-xml.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
