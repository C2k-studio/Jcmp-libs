# 6.13 อ่านฐานข้อมูล: SQLite

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Data formats ต้องมีมาก่อน: บทที่ 29
ต่อไป: หน้าของแต่ละไลบรารี (`docs/NAME.md`) หัวไฟล์ของไลบรารี และ `docs/LIBRARY-STYLE.md`

## Teach (สอน)

1. ดูไฟล์ `examples/learn/people.db`: สร้างโดย SQLite เอง (ตาราง `people` 3 คอลัมน์ 2 แถว)
2. บันทึกโปรแกรมเป็น `db.jex` แล้วรันพร้อมชื่อไฟล์: `./prog people.db`
3. `Sqlite::open(bytes)` อ่านไบต์ของไฟล์ `db.rows("people")` ให้แถว `r.kind(i, c)` บอกชนิดของค่า (1 จำนวนเต็ม 2 ทศนิยม 3 ข้อความ)
4. ตรวจด้วยมือว่าทำไม `score` ของแถวที่สองพิมพ์ `7` ไม่ใช่ `7.0`

**แบบฝึกหัด:** สร้างไฟล์ `.db` ของคุณเองด้วย `sqlite3` ของ Python (หรือเครื่องมือ `sqlite3`) แล้วพิมพ์แถว

## Read (อ่าน)

ฐานข้อมูล SQLite คือไฟล์เดียวที่แบ่งเป็นหน้า (ที่นี่ 512 ไบต์ ไฟล์ยาว 1024 จึงมี 2 หน้า) หน้าแรกบอกว่ามีตารางอะไร แต่ละตารางเป็นต้นไม้ของหน้าที่เก็บแถว `<sqlite>` อ่านรูปแบบนั้นจากไบต์โดยไม่ใช้ไลบรารี C และอ่านสิ่งที่ SQLite จริงเขียนได้ (เทสเทียบกับ `sqlite3` ของ Python) แต่ยังเขียนไม่ได้ รายละเอียดหนึ่งของ SQLite ปรากฏที่นี่: คอลัมน์ชนิด REAL ที่ได้ตัวเลขไม่มีเศษ (7.0) จะเก็บเป็นจำนวนเต็ม 7 เพราะใช้ที่น้อยกว่า SQLite แปลงกลับเป็น 7.0 ตอนส่งให้ ไลบรารีนี้ให้ชนิดที่เก็บจริง คุณจึงเห็น `7` และ `kind` 1 ข้อความเป็น UTF-8 ชื่อภาษาไทยจึงกลับมาตามที่เขียน

## Show (ดู)

```jex
#import <stdlib>
#import <sqlite>

String read_file(String path) {
    String data = "";
    i64 fd = Sys::open_read(path.c());
    char buf[4096];
    i64 got = Sys::read(fd, @buf, 4096);
    while got > 0 {
        for i in 0..got { data.push(buf[i]); }
        got = Sys::read(fd, @buf, 4096);
    }
    Sys::close(fd);
    return data;
}

void main() {
    String[] args = Env::args();
    SqliteDb db = Sqlite::open(read_file(args[1]));
    if !db.ok { jout << "not a database\n"; return; }
    jout << "page size " << db.page_size << ", " << db.pages << " pages, table " << db.tbl_name[0] << "\n";
    String[] cols = db.columns("people");
    SqliteRows r = db.rows("people");
    for i in 0..r.count() {
        String line = "row " + stg(r.rowid[i]);
        for c in 0..r.ncols {
            line = line + "  " + cols[c] + "=";
            i64 k = r.kind(i, c);
            if k == 1 { line = line + stg(r.int(i, c)); }
            if k == 2 { line = line + stg(r.real(i, c)); }
            if k == 3 { line = line + r.text(i, c); }
        }
        jout << line << "\n";
    }
    r.free();
    cols.free();
    db.free();
}
```

รัน: `jexcmp 35-sqlite.jex -o prog && ./prog people.db` ผลลัพธ์คือ:

```text
page size 512, 2 pages, table people
row 1  id=1  name=Ann  score=9.5
row 2  id=2  name=สมชาย  score=7
```

ขนาดหน้าคือ 512 และไฟล์มี 2 หน้า ตารางเดียวคือ `people` แถวที่ 1 คือ `Ann` กับ 9.5 (ทศนิยม) แถวที่ 2 คือชื่อไทย `สมชาย` กับจำนวนเต็ม 7 (เก็บจาก 7.0)

(ฉบับภาษาอังกฤษ: [35-sqlite.md](35-sqlite.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
