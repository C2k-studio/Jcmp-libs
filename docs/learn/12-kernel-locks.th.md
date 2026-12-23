# kernel: ล็อกและการตั้งค่าครั้งเดียว

สำหรับ: ผู้เริ่มต้นกับภาษานี้ ต้องมีมาก่อน: บทที่ 11
ต่อไป: หน้าของแต่ละไลบรารี (`docs/NAME.md`) หัวไฟล์ของไลบรารี และ `docs/LIBRARY-STYLE.md`

เมื่อการเปลี่ยนแปลงใหญ่กว่าเลขตัวเดียว (รายการ ตาราง) ตัวนับไม่พอ ล็อกให้ CPU เข้าไปทีละตัว `<syncx>` สร้างล็อกจากเลขหนึ่งตัวที่เป็น 0 เมื่อว่าง: `Syncx::lock(@lock)` รอจนหยิบได้ `Syncx::unlock(@lock)` คืนล็อก ที่นี่สองเธรดบวก 1000 ครั้งให้เลข `shared` ธรรมดาภายในล็อก ผลรวมจึงเป็น 2000 พอดี `Once` ทำการตั้งค่าหนึ่งครั้งทั้งโปรแกรม: `once.first()` เป็น true เฉพาะผู้เรียกคนแรก การตั้งค่าจึงทำ 1 ครั้งทั้งที่สองเธรดเรียก (โค้ด kernel จริงใช้แนวคิดเดียวกันด้วยคำสั่งของเครื่อง ไลบรารีนี้ให้ทดสอบตรรกะใน user space ก่อน)

```jex
#import <stdlib>
#import <cpu>
#import <syncx>

i64 lock;
i64 shared;
i64 setups;
Once once;

void work(void^ arg) {
    if once.first() { setups += 1; }
    for i in 0..1000 {
        Syncx::lock(@lock);
        shared += 1;
        Syncx::unlock(@lock);
    }
}

void main() {
    once = Once::make();
    Thread a = Thread::create(work, (void^)1);
    Thread b = Thread::create(work, (void^)2);
    a.join();
    b.join();
    jout << "total " << shared << ", setup ran " << setups << " time\n";
}
```

รัน: `jexcmp 12-kernel-locks.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
total 2000, setup ran 1 time
```

**ลองดู:** เอาล็อกออกจาก `work` แล้วรันหลายครั้ง ผลรวมเป็นเท่าไร

(ฉบับภาษาอังกฤษ: [12-kernel-locks.md](12-kernel-locks.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
