# 3.5 คำสงวน: ฟังก์ชันและตัวดำเนินการ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [44-words-lowlevel](44-words-lowlevel.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `funcs.jex`
2. `fn` ให้ `int` `fnv` ไม่ให้อะไร `fnf` ให้ `float` `fnd` ให้ `double` `=>` ทำฟังก์ชันจากนิพจน์เดียว
3. `self` คือค่าที่เมธอดทำงานด้วย
4. คำนวณ `5 xor 3`, `1 shl 4`, `256 shr 2` เป็นบิตแล้วรัน

**แบบฝึกหัด:** เขียน `fn cube(int a) => a * a * a;` แล้วพิมพ์ `cube(3)`

## Read (อ่าน)

คำ `fn`, `fnv`, `fnf` และ `fnd` เริ่มฟังก์ชันและบอกชนิดผลลัพธ์ในคำเดียว: จำนวนเต็ม (ปกติ `int`) ไม่มีผล `float` `double` `self` คือชื่อของวัตถุในเมธอด `xor`, `shl` และ `shr` คือตัวดำเนินการบิตที่เขียนเป็นคำ: ไม่มี `^` สำหรับ xor เพราะ `^` คือ pointer `5 xor 3` คือ `101` กับ `011` = `110` = 6 `1 shl 4` เลื่อนบิตสี่ตำแหน่ง = 16 `256 shr 2` = 64 `test` สงวนไว้ และคอมไพเลอร์นี้ยังไม่รับบล็อก `test`

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `fn` | function that returns `int` | used in the Show part |
| `fnv` | function that returns nothing | used in the Show part |
| `fnf` | function that returns `float` | used in the Show part |
| `fnd` | function that returns `double` | used in the Show part |
| `self` | the object of a method | used in the Show part |
| `test` | a test block | not accepted at the top of a file (it says: a type was expected, but found 'test') |
| `xor` | bit xor (the owner's word; there is no `^` for it) | used in the Show part |
| `shl` | shift left | used in the Show part |
| `shr` | shift right | used in the Show part |

## Show (ดู)

```jex
struct S {
    int v;
    fn get(self) { return self.v; }
}

fn sq(int a) => a * a;
fnf half(float x) { return x / 2.0; }
fnd third(double x) { return x / 3.0; }
fnv hi() { jout << "hi\n"; }

void main() {
    hi();
    S s = {7};
    jout << sq(5) << " " << s.get() << " " << (5 xor 3) << " " << (1 shl 4) << " " << (256 shr 2) << "\n";
    jout << half(5.0) << " " << third(1.0) << "\n";
}
```

รัน: `jexcmp 43-words-functions.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
hi
25 7 6 16 64
2.500000 0.333333
```

`hi()` พิมพ์ `hi` `sq(5)` คือ 25 `s.get()` คือ 7 แล้ว 6, 16 และ 64 `half(5.0)` คือ 2.5 และ `third(1.0)` คือ 0.333333 (ทศนิยมหกหลัก)

(ฉบับภาษาอังกฤษ: [43-words-functions.md](43-words-functions.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
