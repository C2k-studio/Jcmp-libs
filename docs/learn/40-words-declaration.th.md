# 3.2 คำสงวน: การประกาศ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [41-words-memory](41-words-memory.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `declare.jex`
2. หาการประกาศหกแบบ: `struct Money` ที่มี `operator`, `itf Named`, `struct Dev impl Named`, `local fn`, `pool<Bullet>`, `packed struct`
3. คำนวณด้วยมือ: 250 + 250; id ของ `d`; `twice(21)`; จำนวนที่ใช้ใน pool; ขนาดของ struct แบบ packed (1 + 4)
4. รันแล้วเทียบ

**แบบฝึกหัด:** หยิบที่ที่สองจาก pool แล้วบอกว่า `bullets.used` พิมพ์อะไร

## Read (อ่าน)

คำเหล่านี้สร้างสิ่งใหม่ `struct` คือเรคอร์ดที่มีฟิลด์และเมธอด `enum` คือรายการชื่อ `itf` คือ interface (เมธอดที่ไม่มีตัวโปรแกรม) ที่ struct สัญญาด้วย `impl` `operator` หน้าเมธอดบอกว่า `+` (เมธอด `add`), `*`, `==` เรียกมัน `local` ซ่อนชื่อจากไฟล์ที่ import ไฟล์นี้ `pool<T>` คือคลังที่ที่ขนาดเท่ากันซึ่งหยิบและคืนได้ในไม่กี่คำสั่ง `packed` เอาช่องว่างระหว่างฟิลด์ออก `class` และ `module` สงวนไว้และยังไม่ใช้

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `struct` | a value type with fields and methods | used in the Show part |
| `enum` | a list of named values | used in the lesson 3.1 (`enum class Op`) |
| `class` | reserved, not used: there is only `struct` | reserved and not used: there is only `struct` (it says: a type was expected, but found 'class') |
| `itf` | an interface (methods without a body) | used in the Show part |
| `using` | bring a name or a layer into scope | used in lesson 3.3 (`using stdlib;`) |
| `module` | reserved for a module | reserved and not used yet (it says: a type was expected, but found 'module') |
| `import` | take another file (`#import` is the usual form) | `#import` is the usual form and is used in this program; a plain `import` works with a warning (LANGUAGE.md) |
| `export` | a function other files and programs may use | makes a function visible to other programs in a shared library (LANGUAGE.md, `export` and `-l`): not run here |
| `local` | a name that only its own file may use | used in the Show part |
| `operator` | an operator method, `operator vec3 add(self, vec3 o)` | used in the Show part |
| `pool` | `pool<T> name;` a pool of fixed-size objects (the library struct `Pool<T>`) | used in the Show part |
| `packed` | `packed struct`: no filling between the fields | used in the Show part |

## Show (ดู)

```jex
#import <stdlib>

struct Money {
    int cents;
    operator Money add(self, Money o) { Money r = {self.cents + o.cents}; return r; }
}

itf Named { int id(self); }

struct Dev impl Named {
    int n;
    fnv init(self) { }
    int id(self) { return self.n; }
}

local fn twice(int a) { return a * 2; }

struct Bullet { double x; i64 life; }

packed struct Hdr { u8 a; u32 b; }

void main() {
    Money a = {250};
    Money b = a + a;
    Dev d;
    d.init();
    d.n = 7;
    pool<Bullet> bullets(4);
    Bullet^ p = bullets.take();
    p^.life = 60;
    jout << b.cents << " " << d.id() << " " << twice(21) << " " << bullets.used << " " << sizeof(Hdr) << "\n";
}
```

รัน: `jexcmp 40-words-declaration.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
500 7 42 1 5
```

250 + 250 คือ 500 (เมธอด `add` แบบ `operator` ถูกเรียกโดย `+`) `d.id()` คือ 7 `twice(21)` คือ 42 (`twice` เป็น `local`: เฉพาะไฟล์นี้เรียกได้) หยิบหนึ่งที่จาก pool: 1 struct แบบ packed ยาว 1 + 4 = 5 ไบต์

(ฉบับภาษาอังกฤษ: [40-words-declaration.md](40-words-declaration.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
