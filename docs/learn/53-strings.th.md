# 4.1 สตริงเชิงลึก

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 2
ต่อไป: หน้าของแต่ละไลบรารี (`docs/NAME.md`) หัวไฟล์ของไลบรารี และ `docs/LIBRARY-STYLE.md`

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `strings.jex`
2. `String b = a;` คือสำเนาแยก: `b.push('d')` ไม่เปลี่ยน `a`
3. ในข้อความ `{x}` และ `{x + 1}` ใส่ค่าเข้าไป `{{` และ `}}` คือวงเล็บปีกกาจริง
4. คำนวณห้าบรรทัดด้วยมือ (ความยาวเป็นไบต์ของคำไทยคือ 18 ตัวอักษร 6) แล้วรัน

**แบบฝึกหัด:** แยก `"one two three"` ที่ช่องว่างแล้วพิมพ์ส่วนสุดท้าย

## Read (อ่าน)

`String` คือข้อความที่ขยายได้ เป็น UTF-8 `len` จึงนับไบต์ และ `s[i]` คือไบต์ ส่วน `count()` นับตัวอักษร (คำไทยมี 6 ตัวอักษรใน 18 ไบต์) `find` ให้ตำแหน่งหรือ -1 `slice(from, to)` ไม่รวมตัวท้าย `split(sep)` ให้รายการและ `join(sep)` ต่อกลับ เมธอดส่วนใหญ่ (`trim`, `upper`, `replace`, `contains`, `starts_with`) ทำงานกับตัวแปรและให้ String ใหม่ `to_int()` ของข้อความที่ไม่ใช่ตัวเลขจะ throw String ที่สร้างจากนิพจน์ถูกคอมไพเลอร์คืนเมื่อจบคำสั่ง ส่วนที่เป็นฟิลด์ของ struct หรือตัวแปรโกลบอลคุณคืนเอง ห้ามสร้าง String ใหม่ทางขวาของ `&&` หรือ `||`: ใส่ตัวแปรก่อน

## Show (ดู)

```jex
void main() {
    String a = "abc";
    String b = a;
    b.push('d');
    String c = a + "-" + b;
    jout << c << " " << c.len << " " << c[0] << "\n";
    jout << c.find("-") << " " << c.slice(2, 5) << "\n";
    int x = 5;
    String name = "Jao";
    jout << "x = {x}, next = {x + 1}, hi {name}! {{braces}}\n";
    String t = "  Hello  ";
    String u = t.trim();
    String up = u.upper();
    String rep = up.replace("L", "l");
    jout << "[" << rep << "] " << rep.contains("ll") << " " << rep.starts_with("HE") << "\n";
    String csv = "a,b,c";
    String[] parts = csv.split(",");
    String n = "42";
    jout << parts.len << " " << parts.join("+") << " " << n.to_int() + 1 << "\n";
    String th = "สวัสดี";
    jout << th.len << " " << th.count() << "\n";
}
```

รัน: `jexcmp 53-strings.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
abc-abcd 8 a
3 c-a
x = 5, next = 6, hi Jao! {braces}
[HEllO] true true
3 a+b+c 43
18 6
```

`c` คือ `abc-abcd`: 8 ไบต์ ตัวแรก `a` `-` อยู่ที่ 3 `slice(2, 5)` คือ `c-a` ข้อความที่มี `{x}` กลายเป็น `x = 5, next = 6, hi Jao! {braces}` `trim`, `upper`, `replace` ให้ `HEllO` มี `ll` และขึ้นต้นด้วย `HE` `a,b,c` แยกเป็น 3 ส่วนที่ join เป็น `a+b+c` `"42".to_int() + 1` คือ 43 คำไทยยาว 18 ไบต์ 6 ตัวอักษร

(ฉบับภาษาอังกฤษ: [53-strings.md](53-strings.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
