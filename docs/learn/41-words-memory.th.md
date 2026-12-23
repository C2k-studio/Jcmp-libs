# 3.3 คำสงวน: หน่วยความจำและความเป็นเจ้าของ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [42-words-errors](42-words-errors.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `memory.jex` ต้องมี `#import <stdlib>` และ `using stdlib;` สำหรับ `alloc`
2. `move(a)` ส่งอาร์เรย์ให้ `b`: หลังจากนั้น `a` ว่าง
3. `sizeof(Node)` คือขนาดเป็นไบต์: `int` (4) บวกช่องว่าง (4) และ pointer (8)
4. `defer` ทำบรรทัดของมันเมื่อบล็อกจบ: `bye` มาท้ายสุด

**แบบฝึกหัด:** เพิ่ม `defer` ตัวที่สองพิมพ์ `bye bye` แล้วบอกลำดับ

## Read (อ่าน)

ตัวแปรที่สร้างด้วย `arr` หรือ `alloc` เป็นเจ้าของหน่วยความจำของมัน และคอมไพเลอร์คืนให้ทุกทางที่ออกจากบล็อก `move(a)` ส่งความเป็นเจ้าของต่อ เพื่อให้มีตัวแปรเดียวที่คืนมัน `sizeof(T)` ให้ขนาดชนิดเป็นไบต์ ซึ่ง `alloc` ต้องใช้ `null` คือ pointer ที่ไม่ชี้ไปไหน `defer` วางบรรทัดเก็บกวาดไว้ติดบรรทัดที่ต้องใช้ `new`, `delete` และ `view` เป็นคำสงวน แต่คอมไพเลอร์นี้ไม่รับ (ตารางบอกว่าตอบอะไร): ใช้ `alloc`, `free` และ view แบบ `a[lo..hi]`

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `new` | make an object | not accepted (it says: expected ';', but found the type); make memory with `alloc` and `arr` |
| `delete` | free an object | not accepted (it says: unknown name 'delete'); give memory back with `free` |
| `move` | hand an owned value to another owner | used in the Show part |
| `view` | a read-only look at a value | not accepted as a word (it says: unknown name 'view'); a view of an array is written `a[lo..hi]` (LANGUAGE.md) |
| `sizeof` | the size of a type in bytes | used in the Show part |
| `null` | no pointer | used in the Show part |
| `defer` | run a statement when the block ends | used in the Show part |

## Show (ดู)

```jex
#import <stdlib>
using stdlib;

struct Node { int value; Node^ next; }

void main() {
    int[] a = arr(4);
    a.push(1);
    a.push(2);
    a.push(3);
    int[] b = move(a);
    Node^ n = (Node^)alloc(sizeof(Node));
    n^.value = 9;
    n^.next = null;
    defer jout << "bye\n";
    jout << b.len << " " << sizeof(Node) << " " << (n^.next == null) << "\n";
}
```

รัน: `jexcmp 41-words-memory.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
3 16 true
bye
```

`b` มีเลข 3 ตัวที่ `a` เคยมี: 3 `Node` ยาว 16 ไบต์ pointer `next` ตั้งเป็น `null` การเปรียบเทียบจึงเป็น `true` บรรทัดที่ defer พิมพ์ทีหลังเมื่อ `main` จบ

(ฉบับภาษาอังกฤษ: [41-words-memory.md](41-words-memory.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
