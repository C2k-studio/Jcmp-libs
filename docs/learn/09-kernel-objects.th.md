# 6.16 kernel: วัตถุขนาดเท่ากัน

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: OS kernel ต้องมีมาก่อน: บทที่ 8
ต่อไป: [10-kernel-image](10-kernel-image.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** สร้าง slab ที่มี 1 บล็อกแล้ว `take` สองครั้ง ครั้งที่สองได้อะไร

## Read (อ่าน)

kernel สร้างและทำลายวัตถุเล็ก ๆ ขนาดเท่ากันจำนวนมาก (task ไฟล์ ตัวจับเวลา) `<slab>` สร้างหน่วยความจำทั้งหมดครั้งเดียว แล้วแจกบล็อกด้วย `take()` และรับคืนด้วย `give()` ไม่มีการค้นหา ไม่มีช่องว่าง และบล็อกที่คืนซ้ำสองครั้งจะถูกจับได้ (`give` ตอบ `false`) บล็อกที่คืนล่าสุดถูกหยิบก่อน และบล็อกที่หยิบจะถูกล้างเป็นศูนย์ (`q[0]` จึงเป็น 0 ทั้งที่ `p[0]` เคยเป็น 11)

## Show (ดู)

```jex
#import <stdlib>
#import <slab>

void main() {
    Slab tasks = Slab::make(2, 3);
    i64 t1 = tasks.take();
    i64 t2 = tasks.take();
    i64^ p = tasks.ptr(t1);
    p[0] = 11;
    p[1] = 22;
    tasks.give(t1);
    i64 t3 = tasks.take();
    i64^ q = tasks.ptr(t3);
    jout << t1 << " " << t2 << " " << t3 << " " << q[0] << " " << tasks.used() << " " << tasks.left() << "\n";
    bool once = tasks.give(t3);
    bool twice = tasks.give(t3);
    jout << once << " " << twice << "\n";
    tasks.free();
}
```

รัน: `jexcmp 09-kernel-objects.jex -o prog && ./prog` (บทที่ใช้ไลบรารีต้องมีไลบรารีนั้นด้วย: `jex install NAME` หรือ `J2K_PATH=<clone>/libs`) ผลลัพธ์คือ:

```text
0 1 0 0 2 1
true false
```

(ฉบับภาษาอังกฤษ: [09-kernel-objects.md](09-kernel-objects.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
