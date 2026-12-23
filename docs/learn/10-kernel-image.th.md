# 6.20 kernel: อ่านอิมเมจที่จะโหลด

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: OS kernel ต้องมีมาก่อน: บทที่ 9
ต่อไป: [11-kernel-counters](11-kernel-counters.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** เปลี่ยน flags เป็น 6 (อ่าน + เขียน) และจุดเริ่ม บรรทัดไหนเปลี่ยน

## Read (อ่าน)

ตัวโหลดต้องอ่านอิมเมจ ELF เพื่อเริ่มโปรแกรม (หรือเริ่มตัวเอง): ส่วนหัวบอกชนิดเครื่องและจุดเริ่ม ส่วน program header บอกว่าต้องคัดลอกอะไรไปไว้ที่ไหน (`ph_vaddr` คัดลอก `ph_filesz` ไบต์จากไฟล์ แล้ว `ph_memsz` ในหน่วยความจำ ส่วนที่เหลือของ memsz ถูกล้างเป็นศูนย์) โปรแกรมสร้างอิมเมจเล็ก ๆ ด้วยมือ (64 + 56 ไบต์ little endian เขียนด้วยฟังก์ชันช่วย `le`) แล้วอ่านด้วย `<elf>`

ตรวจด้วยมือ: เครื่อง 183 คือ AArch64 `0x90` คือ 144 ไบต์ในไฟล์ และ `0x2000` คือ 8192 ในหน่วยความจำ การโหลดจบที่ `0x400000 + 0x2000 = 0x402000` flags 5 คืออ่าน (4) + รัน (1)

## Show (ดู)

```jex
#import <stdlib>
#import <elf>

String le(i64 v, i64 n) {
    String o = "";
    for i in 0..n { o.push((char)((v >> (8 * i)) & 255)); }
    return o;
}

void main() {
    // a 64-byte ELF header and one 56-byte program header, written by hand
    String img = le(127, 1) + "ELF";
    img = img + le(2, 1) + le(1, 1) + le(1, 1) + le(0, 9);     // 64-bit, little endian, version 1, padding
    img = img + le(2, 2) + le(183, 2) + le(1, 4) + le(0x400080, 8) + le(64, 8) + le(0, 8) + le(0, 4);
    img = img + le(64, 2) + le(56, 2) + le(1, 2) + le(64, 2) + le(0, 2) + le(0, 2);
    img = img + le(1, 4) + le(5, 4) + le(0, 8) + le(0x400000, 8) + le(0x400000, 8) + le(0x90, 8) + le(0x2000, 8) + le(0x1000, 8);
    Elf e = Elf::parse(img);
    if !e.ok { jout << "bad image: " << e.error << "\n"; return; }
    jout << Elf::machine_name(e.machine) << " " << e.bits << "-bit entry " << Elf::hex(e.entry) << "\n";
    jout << "load " << Elf::hex(e.ph_vaddr[0]) << " filesz " << e.ph_filesz[0] << " memsz " << e.ph_memsz[0] << " flags " << e.ph_flags[0] << "\n";
    jout << "ends at " << Elf::hex(Elf::load_end(@e)) << "\n";
}
```

รัน: `jexcmp 10-kernel-image.jex -o prog && ./prog` (บทที่ใช้ไลบรารีต้องมีไลบรารีนั้นด้วย: `jex install NAME` หรือ `J2K_PATH=<clone>/libs`) ผลลัพธ์คือ:

```text
AArch64 64-bit entry 0x400080
load 0x400000 filesz 144 memsz 8192 flags 5
ends at 0x402000
```

(ฉบับภาษาอังกฤษ: [10-kernel-image.md](10-kernel-image.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
