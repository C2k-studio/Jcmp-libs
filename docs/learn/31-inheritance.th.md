# 2.8 การสืบทอดและเมธอด virtual

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 24
ต่อไป: [32-modules](32-modules.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `animals.jex`
2. `struct Dog : Animal` บอกว่าสุนัขเป็นสัตว์: มีฟิลด์ของฐานก่อน
3. `virtual` ในฐานและ `override` ใน struct ที่สืบทอดทำให้การเรียกเลือกเมธอดที่ถูกตอนโปรแกรมรัน
4. struct ที่มีเมธอด virtual ต้องเรียก `init(self)` หนึ่งครั้งกับทุกวัตถุ

**แบบฝึกหัด:** เพิ่ม `struct Bird : Animal` ที่มี 2 ขาและ `Tweet` แล้วส่งให้ `talk`

## Read (อ่าน)

การสืบทอดบอกว่า "Dog คือ Animal และมีเพิ่ม": โค้ดที่ต้องการ `Animal^` รับ pointer ไปยัง `Dog` ได้ ด้วย `virtual` เมธอดถูกค้นตอนโปรแกรมรันจากตารางที่ `init` เติม `talk` จึงพูด `Woof` กับสุนัขทั้งที่เขียนไว้สำหรับสัตว์ ใช้การสืบทอดเมื่อสิ่งต่าง ๆ มีข้อมูลและฐานร่วมกัน ใช้ interface (บทที่ 24) เมื่อมีแค่สิ่งที่ทำได้ร่วมกัน

## Show (ดู)

```jex
struct Animal {
    int legs;
    fnv init(self) { self.legs = 4; }
    virtual void speak(self) { jout << "..."; }
}

struct Dog : Animal {
    fnv init(self) { self.legs = 4; }
    override void speak(self) { jout << "Woof"; }
}

void talk(Animal^ a) {
    a^.speak();
    jout << "\n";
}

void main() {
    Animal a;
    a.init();
    Dog d;
    d.init();
    talk(@a);
    talk(@d);
    jout << d.legs << "\n";
}
```

รัน: `jexcmp 31-inheritance.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
...
Woof
4
```

`talk(@a)` เรียกเมธอดของฐาน: `...` `talk(@d)` เรียกของ `Dog`: `Woof` ทั้งที่ `talk` รู้จักแค่ `Animal^` สุนัขมี 4 ขาที่ `init` ให้

(ฉบับภาษาอังกฤษ: [31-inheritance.md](31-inheritance.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
