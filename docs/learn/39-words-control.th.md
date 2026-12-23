# 3.1 คำสงวน: การควบคุมการทำงาน

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [40-words-declaration](40-words-declaration.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็น `control.jex`
2. หาคำ `loop`, `continue`, `break`, `for`, `in`, `while`, `if`, `else`, `switch`, `return` ในโปรแกรมแล้วบอกว่าแต่ละคำทำอะไร
3. คำนวณเลขสามตัวด้วยมือ: ผลรวมของลูปที่ข้าม 2 และหยุดหลัง 5; ผลรวมของ 0, 1, 2; การนับถอยหลังจาก 3
4. รันแล้วเทียบ

**แบบฝึกหัด:** ให้ลูปออกที่ 4 แทน 6 แล้วบอกผลรวมใหม่ก่อนรัน

## Read (อ่าน)

คำเหล่านี้บอกว่าโปรแกรมทำอะไรต่อ: เลือก (`if`, `else`, `switch`), ทำซ้ำ (`while`, `for ... in`, `loop`), ออก (`return`, `break`, `continue`) `loop` คือลูปไม่รู้จบ คุณออกเองด้วย `break` `for k in 0..3` นับ 0, 1, 2 (ไม่รวมตัวท้าย) `switch` บน enum มีสาขาละหนึ่งสมาชิกแบบ `Name:` และ `_:` สำหรับที่เหลือ สามคำในรายการถูกสงวนไว้แต่คอมไพเลอร์นี้ไม่รับในคำสั่ง: `case`, `default` และ `goto` ตารางบอกว่าคอมไพเลอร์ตอบอะไรเมื่อผมลองแต่ละคำ

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `if` | condition | used in the Show part |
| `else` | the other branch of `if` | used in the Show part |
| `while` | loop while a condition is true | used in the Show part |
| `for` | counting loop, `for i in 0..n` | used in the Show part |
| `in` | part of `for x in ...` | used in the Show part |
| `return` | leave a function with a value | used in the Show part |
| `break` | leave a loop | used in the Show part |
| `continue` | next turn of a loop | used in the Show part |
| `switch` | choose by a value | used in the Show part |
| `case` | one choice of `switch` | this compiler (1.2.49.12) does not accept `case 1:` (it says: a constant was expected); the `switch` of Jex chooses with `Name:` and `_:` |
| `default` | the other choice of `switch` | not accepted as `default:` (it says: unknown type 'default'); the other choice of a `switch` is `_:` |
| `loop` | an endless loop | used in the Show part |
| `goto` | jump to a label | not accepted (it says: unknown name 'goto') |

## Show (ดู)

```jex
enum class Op { Add, Sub };

int apply(Op o, int a, int b) {
    switch o {
        Op::Add: return a + b;
        Op::Sub: return a - b;
    }
    return 0;
}

void main() {
    int total = 0;
    int i = 0;
    loop {
        i += 1;
        if i == 2 { continue; }
        if i > 5 { break; }
        total += i;
    }
    for k in 0..3 { total += k; }
    int w = 3;
    while w > 0 { w -= 1; }
    if total > 10 { jout << "big "; } else { jout << "small "; }
    jout << total << " " << w << " " << apply(Op::Sub, 9, 4) << "\n";
}
```

รัน: `jexcmp 39-words-control.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
big 16 0 5
```

ลูปบวก 1, 3, 4, 5 (ข้าม 2 ด้วย `continue` และออกที่ 6 ด้วย `break`): 13 `for` บวก 0 + 1 + 2 = 3: รวม 16 16 มากกว่า 10 `if` จึงพิมพ์ `big` `while` นับถอยหลังจาก 3 ถึง 0 `apply(Op::Sub, 9, 4)` คือ 5

(ฉบับภาษาอังกฤษ: [39-words-control.md](39-words-control.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
