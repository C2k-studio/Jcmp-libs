# การตัดสินใจและการวนซ้ำ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ ต้องมีมาก่อน: บทที่ 2
ต่อไป: [04-arrays-and-structs](04-arrays-and-structs.th.md)

`if เงื่อนไข { ... } else { ... }` ไม่ต้องใส่วงเล็บรอบเงื่อนไข `for i = 0 < 5; i++` นับจาก 0 ตราบที่ `i < 5` `for k in 1..4` นับ 1, 2, 3 (ไม่รวมตัวท้าย) `while` วนซ้ำตราบที่เงื่อนไขเป็นจริง `+=` บวกเข้าไปในตัวแปร

```jex
void main() {
    for i = 0 < 5; i++ {
        if i % 2 == 0 { jout << i << " even\n"; } else { jout << i << " odd\n"; }
    }
    int total = 0;
    for k in 1..4 { total += k; }
    int w = 10;
    while w > 1 { w = w / 2; }
    jout << total << " " << w << "\n";
}
```

รัน: `jexcmp 03-decisions-and-loops.jex -o prog && ./prog` (บทที่ใช้ไลบรารีต้องมีไลบรารีนั้นด้วย: `jex install NAME` หรือ `J2K_PATH=<clone>/libs`) ผลลัพธ์คือ:

```text
0 even
1 odd
2 even
3 odd
4 even
6 1
```

**ลองดู:** แก้ลูปแรกให้พิมพ์เฉพาะเลขคี่

(ฉบับภาษาอังกฤษ: [03-decisions-and-loops.md](03-decisions-and-loops.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
