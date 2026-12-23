# หน้าต่าง: การจัดวางและเหตุการณ์

สำหรับ: ผู้เริ่มต้นกับภาษานี้ ต้องมีมาก่อน: บทที่ 5
ต่อไป: [18-cookies](18-cookies.th.md)

`<jexui>` เก็บวิดเจ็ตเป็นข้อมูล: คุณเพิ่มเข้าไปในต้นไม้ (แถวที่มีปุ่ม ป้ายข้อความ ช่องว่าง และกล่องเช็ก) เรียก `layout(กว้าง, สูง)` แล้ววิดเจ็ตทุกตัวมีตำแหน่ง (`x`, `y`, `w`, `h`) กฎอยู่ในหัวไฟล์และง่ายพอจะคำนวณด้วยมือ: root มี padding 4 แถวจึงอยู่ที่ 4,4 กว้าง 312 ตัวอักษรกว้าง 8 ปุ่ม `OK` จึงกว้าง 2 * 8 + 16 = 32 สูง 8 + 16 = 24 ป้ายเริ่มหลังปุ่มและช่องว่าง 8: 4 + 32 + 8 = 44 ช่องว่างรับที่เหลือ (น้ำหนัก 1): 312 - 32 - 40 - 56 - 3 * 8 = 160 กล่องเช็กเริ่มที่ 44 + 40 + 8 + 160 + 8 = 260 เมาส์ถูกส่งไปที่วิดเจ็ต: กดและปล่อยบนปุ่มให้เหตุการณ์ `click:ok` บนกล่องเช็กให้ `check:dark:1` ไม่ต้องมีจอ: `draw` วาดลงแคนวาสใดก็ได้ (หน้าต่างจริงทีหลัง)

```jex
#import <stdlib>
#import <jexui>

void main() {
    Jexui u = Jexui::make();
    u.pad[0] = 4;
    u.gap[0] = 6;
    i64 bar = u.row(0, "bar", 0, 8);
    i64 ok = u.button(bar, "ok", "OK");
    i64 msg = u.label(bar, "msg", "ready");
    i64 sp = u.spacer(bar, 1);
    i64 dark = u.check(bar, "dark", "dark", false);
    u.layout(320, 100);
    jout << "button " << u.x(ok) << "," << u.y(ok) << " " << u.w(ok) << "x" << u.h(ok) << "\n";
    jout << "label at " << u.x(msg) << ", spacer " << u.w(sp) << " wide, check at " << u.x(dark) << "\n";
    String down = u.mouse(1, 10, 10);
    String up = u.mouse(3, 10, 10);
    jout << "click gives [" << down << "] then [" << up << "]\n";
    u.mouse(1, 270, 10);
    jout << u.mouse(3, 270, 10) << " " << u.checked("dark") << "\n";
    u.free();
}
```

รัน: `jexcmp 17-gui-layout.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
button 4,4 32x24
label at 44, spacer 160 wide, check at 260
click gives [] then [click:ok]
check:dark:1 true
```

**ลองดู:** เพิ่มปุ่มที่สองหลังป้ายแล้วหาว่ามันอยู่ที่ไหน

(ฉบับภาษาอังกฤษ: [17-gui-layout.md](17-gui-layout.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
