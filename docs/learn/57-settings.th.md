# 6.16 การตั้งค่า: ค่าเริ่มต้น ไฟล์ และบรรทัดคำสั่ง

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Libraries ต้องมีมาก่อน: บทที่ 6
ต่อไป: หน้าของแต่ละไลบรารี (`docs/NAME.md`) หัวไฟล์ของไลบรารี และ `docs/LIBRARY-STYLE.md`

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `settings.jex` ต้องมี `<config>` และ `<ini>`
2. `default_value` บอกชื่อที่โปรแกรมรู้จักและค่าเมื่อไม่มีใครบอกอะไร
3. `load_ini` อ่านไฟล์ตั้งค่า (ที่นี่เป็นข้อความ) `load_args` อ่านบรรทัดคำสั่ง: ที่มาทีหลังชนะ
4. บอกว่าแต่ละค่ามาจากที่ไหนก่อนรัน: `screen.width`, `colour`, `scale`

**แบบฝึกหัด:** เพิ่มสภาพแวดล้อม: `DEMO_SCALE=2` จะเปลี่ยนอะไร และที่มาจะเป็นอะไร

## Read (อ่าน)

โปรแกรมมีการตั้งค่า: กว้างเท่าไร สีอะไร เก็บที่ไหน การตั้งค่าเดียวกันมาจากสี่ที่ได้ และกฎที่คนคาดหวังคือ: ที่มาทีหลังชนะ ลำดับคือค่าเริ่มต้น แล้วไฟล์ตั้งค่า (`[screen]` กับ `width = 100` คือชื่อ `screen.width`) แล้วสภาพแวดล้อม (`DEMO_SCREEN_WIDTH`) แล้วบรรทัดคำสั่ง (`--screen.width=140`, `--no-colour`) `<config>` ทำทั้งกองและจำว่าแต่ละค่ามาจากไหน (`default`, `file`, `env`, `arg`) ซึ่งต้องใช้เมื่อมีคนถามว่า "ทำไมเป็น 140" คำในบรรทัดคำสั่งที่ไม่ใช่ตัวเลือกเก็บใน `rest` `<ini>` คือเครื่องมือเล็กข้างใต้: อ่านและเขียนไฟล์แบบ `[section]` และ `name = value` (บรรทัดที่ขึ้นต้นด้วย `#` หรือ `;` เป็นหมายเหตุ และไม่ถูกเก็บเมื่อเขียนไฟล์กลับ) ฟอร์แมตอื่นดู `Toml` ในไลบรารีมาตรฐาน yaml ยังไม่ได้เขียน

## Show (ดู)

```jex
#import <stdlib>
#import <config>
#import <ini>

void main() {
    Config c = Config::make("DEMO");
    c.default_value("screen.width", "80");
    c.default_value("colour", "on");
    c.default_value("scale", "1.5");
    c.load_ini("# a note\n[screen]\nwidth = 100\n");
    String[] args = arr(4);
    args.push("prog");
    args.push("--screen.width=140");
    args.push("--no-colour");
    args.push("extra");
    c.load_args(args);
    jout << c.get_int("screen.width", 0) << " " << c.get_bool("colour", true) << " " << c.source("screen.width") << " " << c.source("scale") << " " << c.rest[0] << "\n";
    jout << c.dump();
    Ini f = Ini::parse("[screen]\nwidth = 80\n");
    f.set("screen", "width", "100");
    f.set("audio", "volume", "7");
    jout << f.text();
    args.free();
}
```

รัน: `jexcmp 57-settings.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
140 false arg default extra
screen.width = 140  (arg)
colour = false  (arg)
scale = 1.5  (default)
[screen]
width = 100
[audio]
volume = 7
```

ไฟล์บอก `screen.width = 100` แล้วบรรทัดคำสั่งบอก 140: ความกว้างคือ 140 และที่มาคือ `arg` `--no-colour` ปิด `colour`: `false` `scale` ไม่เคยถูกเปลี่ยน: ที่มา `default` คำ `extra` ไม่ใช่ตัวเลือก: อยู่ใน `rest` dump แสดงแต่ละชื่อตามลำดับที่ให้ค่าเริ่มต้น พร้อมค่าและที่มา จากนั้น `<ini>`: ไฟล์ `[screen]` / `width = 80` เปลี่ยน `width` เป็น 100 และเพิ่มส่วนใหม่ `[audio]` กับ `volume = 7`

(ฉบับภาษาอังกฤษ: [57-settings.md](57-settings.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
