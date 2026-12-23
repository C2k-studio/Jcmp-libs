# 4.2 ที่เก็บข้อมูล: list, map และ set

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 4
ต่อไป: [29-files](29-files.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `collections.jex` ต้องมี `#import <stdlib>` สำหรับ `Map` และ `Set`
2. ตาม list `xs` ทีละบรรทัด: `push`, `sort`, `insert(ตำแหน่ง, ค่า)`, `remove(ตำแหน่ง)` และเขียนเนื้อหาหลังแต่ละบรรทัด
3. ดู `Map<String, int>`: `put`, `get`, `has`, `len`
4. รันแล้วจับคู่ผลลัพธ์สี่บรรทัดกับบรรทัดของโปรแกรม

**แบบฝึกหัด:** ใส่ชื่อใน `Set<String>` แล้ว add "carol" สองครั้ง: บอกว่าแต่ละ `add` ตอบอะไร

## Read (อ่าน)

list คืออาร์เรย์ที่ขยายได้ (`int[]`, `String[]`) map หาค่าจากคีย์ set จำสิ่งที่เคยเห็น เลือกตามคำถาม: "ตัวที่ n คืออะไร" ใช้ list "อะไรคู่กับชื่อนี้" ใช้ map "เคยเจอสิ่งนี้หรือยัง" ใช้ set `add` ของ set บอกว่าค่านั้นใหม่หรือไม่ ซึ่งเป็นจุดประสงค์ทั้งหมดของมัน list ของ `String` เป็นเจ้าของสตริงและคัดลอกสิ่งที่ push เข้าไป `Map` และ `Set` คืนตัวเองเมื่อจบบล็อก ส่วน list ที่สร้างด้วย `arr` คุณคืนเองด้วย `free()` `get` ของคีย์ที่ไม่มีใน map จะ throw `key not found` ให้ถามด้วย `has` ก่อน

## Show (ดู)

```jex
#import <stdlib>

void main() {
    int[] xs = arr(4);
    xs.push(5);
    xs.push(-2);
    xs.push(9);
    xs.sort();
    xs.insert(1, 7);
    xs.remove(0);
    jout << xs.len << " " << xs[0] << " " << xs.index_of(9) << " " << xs.contains(4) << "\n";
    String[] names = arr(2);
    names.push("carol");
    names.push("alice");
    names.sort();
    jout << names[0] << " " << names[1] << "\n";
    Map<String, int> ages;
    ages.put("ann", 31);
    ages.put("bob", 25);
    jout << ages.get("bob") << " " << ages.has("zed") << " " << ages.len << "\n";
    Set<int> seen;
    bool first = seen.add(3);
    bool again = seen.add(3);
    jout << first << " " << again << "\n";
    xs.free();
    names.free();
}
```

รัน: `jexcmp 28-lists-maps-sets.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
3 7 2 false
alice carol
25 false 2
true false
```

list ไล่ไปเป็น 5, -2, 9; เรียง: -2 5 9; แทรก 7 ที่ตำแหน่ง 1: -2 7 5 9; ลบตำแหน่ง 0: 7 5 9 จึงมี 3 ตัว ตัวแรกคือ 7 เลข 9 อยู่ตำแหน่ง 2 และไม่มี 4 ชื่อเรียงเป็น alice, carol bob คือ 25 ไม่มี zed และ map มี 2 คีย์ `add(3)` ครั้งแรกเป็นของใหม่ ครั้งที่สองไม่ใช่

(ฉบับภาษาอังกฤษ: [28-lists-maps-sets.md](28-lists-maps-sets.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
