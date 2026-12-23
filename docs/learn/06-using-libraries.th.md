# การใช้ไลบรารี

สำหรับ: ผู้เริ่มต้นกับภาษานี้ ต้องมีมาก่อน: บทที่ 5 และเครื่องมือ `jex` สำหรับ `jex install`
ต่อไป: [07-a-small-tool](07-a-small-tool.th.md)

ไลบรารีคือไฟล์ที่รวมเครื่องมือเสริมไว้ให้ `#import <semver>` เรียกเข้ามา แล้วเรียกใช้เป็น `Semver::parse(...)` (ชื่อไลบรารีขึ้นต้นตัวใหญ่ ตามด้วย `::` และชื่อฟังก์ชัน) `using Semver;` ทำให้ไม่ต้องเขียน `Semver::` ติดตั้งด้วย `jex install semver` ถ้าจะลองจาก clone ให้ตั้ง `J2K_PATH` ไปที่โฟลเดอร์ `libs` ของมัน ทุกไลบรารีมีหน้า `docs/NAME.md` ที่บอกคำสั่งทั้งหมด และมีหัวไฟล์ที่เขียนคำสั่งเดียวกัน

```jex
#import <stdlib>
#import <semver>

void main() {
    Semver v = Semver::parse("v1.2.3-beta.1");
    jout << Semver::text(v) << " " << Semver::compare(Semver::parse("1.2.3"), Semver::parse("1.10.0")) << "\n";
    jout << Semver::satisfies(Semver::parse("1.4.0"), "^1.2.3") << "\n";
}
```

รัน: `jexcmp 06-using-libraries.jex -o prog && ./prog` (บทที่ใช้ไลบรารีต้องมีไลบรารีนั้นด้วย: `jex install NAME` หรือ `J2K_PATH=<clone>/libs`) ผลลัพธ์คือ:

```text
1.2.3-beta.1 -1
true
```

**ลองดู:** พิมพ์ `Semver::satisfies(Semver::parse("2.0.0"), "^1.2.3")` (คุณคาดว่าจะได้อะไร)

(ฉบับภาษาอังกฤษ: [06-using-libraries.md](06-using-libraries.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
