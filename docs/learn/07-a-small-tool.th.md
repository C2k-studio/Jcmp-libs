# 6.1 เครื่องมือเล็ก ๆ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Libraries ต้องมีมาก่อน: บทที่ 6
ต่อไป: [08-kernel-frames](08-kernel-frames.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** ลองความกว้าง 10 แล้วคำนวณบรรทัดด้วยมือก่อน

## Read (อ่าน)

เครื่องมือคือโปรแกรมที่ทำสิ่งเดียวกับข้อมูลเข้า ตรงนี้ `<textwrap>` ตัดข้อความเป็นบรรทัดยาวไม่เกิน 16 ตัวอักษร (กฎเหมือน `textwrap` ของ Python บรรทัดที่คาดไว้ข้างล่างตรวจเทียบกับมันแล้ว) ถ้าเปลี่ยนข้อความที่ตายตัวเป็นข้อความที่อ่านจากบรรทัดคำสั่ง (`Env::args()`) คุณก็ได้เครื่องมือ `fold`

## Show (ดู)

```jex
#import <stdlib>
#import <textwrap>

void main() {
    String text = "the quick brown fox jumps over the lazy dog";
    String[] lines = Textwrap::wrap(text, 16);
    for i in 0..lines.len { jout << "> " << lines[i] << "\n"; }
}
```

รัน: `jexcmp 07-a-small-tool.jex -o prog && ./prog` (บทที่ใช้ไลบรารีต้องมีไลบรารีนั้นด้วย: `jex install NAME` หรือ `J2K_PATH=<clone>/libs`) ผลลัพธ์คือ:

```text
> the quick brown
> fox jumps over
> the lazy dog
```

(ฉบับภาษาอังกฤษ: [07-a-small-tool.md](07-a-small-tool.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
