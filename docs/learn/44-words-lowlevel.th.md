# 3.6 คำสงวน: ระดับเครื่อง

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [45-words-types](45-words-types.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `layout.jex`
2. struct มีขนาดเท่าฟิลด์รวมกับช่องว่างที่ทำให้แต่ละฟิลด์เริ่มตรงที่ CPU ชอบ
3. คำนวณทั้งสองขนาดด้วยมือ: `u8` + `u32` แบบหลวม (1, ช่องว่าง 3, 4 = 8) และแบบ packed (1 + 4 = 5)
4. รันแล้วอ่านตาราง: คำอื่นเป็นของ kernel และไดรเวอร์

**แบบฝึกหัด:** เพิ่มฟิลด์ `u16` ให้ทั้งสอง struct แล้วคำนวณขนาดใหม่

## Read (อ่าน)

คำเหล่านี้สำหรับผู้เขียน kernel ไดรเวอร์ หรือโปรแกรมที่คุยกับฮาร์ดแวร์: `naked` (ฟังก์ชันที่ไม่มี prologue), `frame` (เรคอร์ดของรีจิสเตอร์ที่บันทึก), `interrupt` (ฟังก์ชันที่ CPU เรียก), `abi` (วิธีเรียกของคุณเอง), `device` (รีจิสเตอร์ฮาร์ดแวร์เป็นข้อมูล), `register` กับ `clobber` และ `reg` (ใช้รีจิสเตอร์เอง), `raw` (คำเครื่องตามที่เป็น), `asm` (บรรทัดแอสเซมบลี) และ `fnos` (บล็อกของระบบปฏิบัติการ) ต้องมีเครื่องที่ถูกต้อง บทเหล่านี้จึงไม่รันมัน (LANGUAGE.md มีหัวข้อของแต่ละคำ) สองคำปลอดภัยทุกเครื่องและแสดงไว้: `packed` และ `align(N)`

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `naked` | a function with no prologue or epilogue (you write all of it) | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `frame` | a record of saved registers, `frame Context { x19..x30; sp; }` | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `interrupt` | a function that the CPU calls on an interrupt (saves x0..x18, ends with `eret`) | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `align` | `align(N)`: place a function or a value at a multiple of N | used in the Show part |
| `abi` | your own calling convention for system calls | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `device` | hardware registers as data | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `register` | `register { }`: a block that uses the registers itself | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `clobber` | the registers an `asm` block changes | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `raw` | `raw<u32>[0x...]`: a machine word written as it is | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `asm` | `asm { }`: lines of assembly | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `reg` | a register name, only before `<` (`reg<int x19>`) | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `fnos` | `fnos NAME { ... }`: the block of an operating system | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `packed` | `packed struct`: no filling between the fields | used in the Show part |

## Show (ดู)

```jex
packed struct Hdr { u8 a; u32 b; }
struct Loose { u8 a; u32 b; }
align(16) i64 g;

void main() {
    jout << sizeof(Hdr) << " " << sizeof(Loose) << "\n";
}
```

รัน: `jexcmp 44-words-lowlevel.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
5 8
```

struct แบบ packed ยาว 5 ไบต์ แบบหลวมที่มีฟิลด์เดียวกันยาว 8 (ช่องว่าง 3 ไบต์หลัง `u8`) `align(16)` วางตัวแปรโกลบอล `g` ที่ที่อยู่ซึ่งเป็นพหุคูณของ 16 (ไม่พิมพ์อะไร แค่ต้องคอมไพล์และลิงก์ได้)

(ฉบับภาษาอังกฤษ: [44-words-lowlevel.md](44-words-lowlevel.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
