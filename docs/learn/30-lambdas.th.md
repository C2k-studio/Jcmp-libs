# ฟังก์ชันเป็นค่า: lambda

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 5
ต่อไป: [31-inheritance](31-inheritance.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `lambda.jex`
2. lambda คือฟังก์ชันที่ไม่มีชื่อ: ชนิดผลลัพธ์ พารามิเตอร์ ตัวโปรแกรม: `int(int a, int b) { return a + b; }`
3. ส่งให้ฟังก์ชันที่ต้องการ function pointer `int(int, int)^` และเก็บในตัวแปร `int(int)^ twice`
4. เรียก `twice(5)` และ `hello()` เหมือนฟังก์ชันปกติ

**แบบฝึกหัด:** เขียน lambda ที่คืนค่าที่มากกว่าของสองเลขแล้วส่งให้ `apply`

## Read (อ่าน)

บางครั้งสิ่งที่ต้องการส่งคือพฤติกรรม: จะเทียบสองรายการอย่างไร จะทำอะไรเมื่อกดปุ่ม lambda ให้เขียนไว้ตรงที่ใช้ จำไว้ว่ามันคืออะไร: ฟังก์ชันธรรมดาที่ตั้งชื่อให้เอง จึง **ใช้ตัวแปรโลคอลรอบตัวไม่ได้** ใช้ได้เฉพาะพารามิเตอร์และตัวแปรโกลบอล ถ้าต้องการข้อมูลให้ส่งเป็นพารามิเตอร์หรือเก็บใน struct

## Show (ดู)

```jex
int apply(int(int, int)^ f, int x, int y) { return f(x, y); }

void main() {
    jout << apply(int(int a, int b) { return a + b; }, 3, 4) << "\n";
    int(int)^ twice = int(int x) { return x * 2; };
    jout << twice(5) << "\n";
    void()^ hello = void() { jout << "hi\n"; };
    hello();
}
```

รัน: `jexcmp 30-lambdas.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
7
10
hi
```

`apply` เรียก lambda ด้วย 3 และ 4: 7 `twice(5)` คือ 10 `hello()` พิมพ์ `hi`

(ฉบับภาษาอังกฤษ: [30-lambdas.md](30-lambdas.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
