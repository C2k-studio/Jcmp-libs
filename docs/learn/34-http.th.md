# 6.4 เว็บเซิร์ฟเวอร์และเว็บไคลเอนต์

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Networking ต้องมีมาก่อน: บทที่ 12 และ 18
ต่อไป: [35-sqlite](35-sqlite.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `http.jex` ต้องมี `<cpu>` (เธรด) `<net>` `<httpserver>` และ `<web>`
2. `Httpserver::listen(0)` เปิดพอร์ตที่ระบบเลือก `server.port()` บอกว่าพอร์ตไหน
3. เธรด `serve` รอคำขอด้วย `server.next(10)` และตอบด้วย `server.reply(สถานะ, ชนิด, เนื้อหา)`
4. โปรแกรมหลักถามด้วย `Web::get(url, "")` แล้วพิมพ์สถานะและเนื้อหา จากนั้นรอเธรดด้วย `t.join()`

**แบบฝึกหัด:** เพิ่มหน้าที่สาม `/time` ที่ตอบ `noon` แล้วถามหามัน (ลูปและเธรดต้องนับ 3)

## Read (อ่าน)

หน้าเว็บคือบทสนทนา: ไคลเอนต์ส่งคำขอ (เมธอด พาธ header) เซิร์ฟเวอร์ส่งสถานะ (200 คือปกติ 404 คือไม่พบ) และเนื้อหากลับมา ทั้งสองฝั่งเป็นไลบรารีในที่นี้ และในบทนี้คุยกันในโปรแกรมเดียวบนที่อยู่ `127.0.0.1` (เครื่องนี้เท่านั้น) จึงไม่มีอะไรออกจากเครื่อง เซิร์ฟเวอร์ตอบทีละคำขอ ต้องใช้เธรดของตัวเองเพราะไคลเอนต์รอคำตอบ สถานะ 400 ขึ้นไป **ไม่ใช่** ข้อผิดพลาดสำหรับไคลเอนต์ (`Web::get` ให้คุณใน `status`) มีแต่การเชื่อมต่อที่ล้มเหลวเท่านั้น เว็บจริงใช้ `https://` (TLS 1.3 พร้อมตรวจใบรับรอง) และอย่าใส่ความลับใน URL

## Show (ดู)

```jex
#import <stdlib>
#import <cpu>
#import <net>
#import <httpserver>
#import <web>

HttpListener server;

// the server: answers two requests, then stops
void serve(void^ arg) {
    for k in 0..2 {
        Result<HttpRequest, Error> qr = server.next(10);
        HttpRequest q = qr.take();
        if q.path == "/hello" {
            server.reply(200, "text/plain", "Hello, " + q.param("name") + "!");
        } else {
            server.reply(404, "text/plain", "no such page");
        }
    }
}

void main() {
    Result<HttpListener, Error> lr = Httpserver::listen(0);
    server = lr.take();
    String base = "http://127.0.0.1:" + stg(server.port());
    Thread t = Thread::create(serve, (void^)0);
    HttpResponse a = Web::get(base + "/hello?name=Ann", "").unwrap();
    HttpResponse b = Web::get(base + "/other", "").unwrap();
    t.join();
    jout << a.status << " " << a.body << "\n";
    jout << b.status << " " << b.body << "\n";
    server.close();
}
```

รัน: `jexcmp 34-http.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
200 Hello, Ann!
404 no such page
```

คำขอแรกคือ `/hello?name=Ann`: เซิร์ฟเวอร์อ่านพารามิเตอร์ `name` และตอบ 200 `Hello, Ann!` คำขอที่สองคือ `/other`: เซิร์ฟเวอร์ไม่มีหน้านี้และตอบ 404 ไคลเอนต์พิมพ์ทั้งสองตามลำดับที่ถาม

(ฉบับภาษาอังกฤษ: [34-http.md](34-http.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
