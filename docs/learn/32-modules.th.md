# 2.17 แยกโปรแกรม: module

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 6
ต่อไป: [33-processes](33-processes.th.md)

## Teach (สอน)

1. สร้างโฟลเดอร์ที่มีสองไฟล์: `greeting.j` (ข้างล่าง) และ `modules.jex` (โปรแกรมในส่วน Show)
2. `#import "greeting"` (มีเครื่องหมายคำพูด) หมายถึงไฟล์ `greeting.j` ของคุณที่อยู่ข้างโปรแกรม ส่วน `#import <name>` คือไลบรารีที่หาจากชื่อ
3. คอมไพล์เฉพาะ `modules.jex`: คอมไพเลอร์หา `greeting.j` เอง
4. ตรวจด้วยมือ: `greet("Ann")` และ `twice(21)`

**แบบฝึกหัด:** เพิ่มฟังก์ชัน `shout(String s)` ใน `greeting.j` แล้วเรียกจากโปรแกรม

## Read (อ่าน)

โปรแกรมที่โตขึ้นต้องมีมากกว่าหนึ่งไฟล์ แยกฟังก์ชันที่เกี่ยวข้องกันไว้ในไฟล์ของตัวเองแล้ว import โปรแกรมที่ใช้ก็สั้นลง และโปรแกรมอื่นใช้ module ได้ด้วย คอมไพเลอร์หา `"name"` ข้างไฟล์ที่ import (แล้วจึงโฟลเดอร์ `-I`) และหา `<name>` ใน `-I` ใน `J2K_PATH` ใน `~/.j2k/lib` และในโฟลเดอร์ของคอมไพเลอร์ ไลบรารีของ repository นี้ก็คือ module ที่คนอื่นติดตั้งได้ด้วย `jex install` module ของบทนี้คือไฟล์ `examples/learn/greeting.j`:

```jex
String greet(String name) { return "Hello, " + name + "!"; }
int twice(int x) { return x * 2; }
```

## Show (ดู)

```jex
#import <stdlib>
#import "greeting"

void main() {
    jout << greet("Ann") << " " << twice(21) << "\n";
}
```

รัน: `jexcmp 32-modules.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
Hello, Ann! 42
```

`greet("Ann")` สร้าง `Hello, Ann!` และ `twice(21)` คือ 42 ทั้งสองฟังก์ชันอยู่ในอีกไฟล์

(ฉบับภาษาอังกฤษ: [32-modules.md](32-modules.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
