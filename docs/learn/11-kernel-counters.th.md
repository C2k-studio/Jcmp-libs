# 6.18 kernel: ตัวนับที่สอง CPU ใช้ร่วมกัน

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: OS kernel ต้องมีมาก่อน: บทที่ 10 ที่นี่เธรดคือ CPU
ต่อไป: [12-kernel-locks](12-kernel-locks.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** แทน `Atomicx::inc(total)` ด้วย `total[0] = total[0] + 1` แล้วรันหลายครั้ง คุณเห็นอะไร

## Read (อ่าน)

เมื่อมีสอง CPU (ที่นี่คือสองเธรด) การเขียน `count += 1` ธรรมดาทำให้การเพิ่มบางครั้งหายไป เพราะทั้งสองอ่านค่าเดียวกันแล้วเขียนผลเดียวกัน ตัวนับของ kernel (จำนวนการอ้างอิง จำนวน tick จำนวนเฟรมว่าง) ต้องเปลี่ยนในขั้นตอนเดียว และ `<atomicx>` ทำให้ได้: `Atomicx::inc(p)` บวก 1 ให้เลขที่ `p` ชี้อยู่แบบแบ่งแยกไม่ได้ `max` เก็บค่าที่ใหญ่ที่สุดที่ CPU ใดเสนอมา `cas(p, old, new)` เขียน `new` ก็ต่อเมื่อเลขยังเป็น `old` (ฐานของล็อกทุกชนิด) แต่ละเธรดบวก 1000 ผลรวมจึงเป็น 2000 ไม่ว่าลำดับใด ค่าที่เสนอสูงสุดคือ 20 (เธรดที่ 2 เสนอ 2 * 10) และ `cas` เจอ 2000 จึงเขียน 0 และตอบ true

## Show (ดู)

```jex
#import <stdlib>
#import <cpu>
#import <atomicx>

i64 cells[2];
i64^ total;

void work(void^ arg) {
    for i in 0..1000 { Atomicx::inc(total); }
    Atomicx::max(@total[1], (i64)arg * 10);
}

void main() {
    total = @cells[0];
    total[0] = 0;
    total[1] = 0;
    Thread a = Thread::create(work, (void^)1);
    Thread b = Thread::create(work, (void^)2);
    a.join();
    b.join();
    jout << "count " << Atomicx::load(total) << ", biggest offered " << Atomicx::load(@total[1]) << "\n";
    jout << "cas 2000 -> 0: " << Atomicx::cas(total, 2000, 0) << ", now " << Atomicx::load(total) << "\n";
}
```

รัน: `jexcmp 11-kernel-counters.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
count 2000, biggest offered 20
cas 2000 -> 0: true, now 0
```

(ฉบับภาษาอังกฤษ: [11-kernel-counters.md](11-kernel-counters.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
