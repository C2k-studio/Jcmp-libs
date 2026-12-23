# 6.5 เครือข่าย: คุกกี้

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Networking ต้องมีมาก่อน: บทที่ 6
ต่อไป: [19-uploads](19-uploads.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** ถาม jar สำหรับ `www.example.org` แล้วบอกว่าคาดว่าจะได้คุกกี้ตัวไหนก่อนรัน

## Read (อ่าน)

เว็บเซิร์ฟเวอร์จำคุณด้วยคุกกี้: มันส่ง `Set-Cookie` และโปรแกรมของคุณต้องส่งตัวที่ถูกกลับไป `<cookie>` มี jar ที่ทำตาม RFC 6265 ที่นี่ `sid` เป็น host-only (ไม่มี Domain) เป็น Secure และอยู่ได้หนึ่งชั่วโมง `theme` มี `Domain=example.org` จึงไปทุกโฮสต์ของโดเมนนั้น ตรวจด้วยมือ: คำขอไป `example.org` ผ่าน https ส่งทั้งสองตัว ตัวเก่ากว่าก่อน: `sid=abc123; theme=dark` ผ่าน http ธรรมดาจะไม่ส่งคุกกี้ Secure: `theme=dark` ตัวสร้างเขียน header ที่เซิร์ฟเวอร์ส่ง: ลำดับคือ Path, Domain, Max-Age, Secure, HttpOnly, SameSite เวลาเป็นพารามิเตอร์ (มิลลิวินาทีตั้งแต่ 1970) jar ไม่อ่านนาฬิกาเอง เทสจึงกำหนดเวลาได้

## Show (ดู)

```jex
// a jar: store the cookies of a response, then see what a later request sends
#import <stdlib>
#import <cookie>

fnv main() {
    CookieJar j = Cookie::jar();
    i64 now = 1800000000000;
    j.store("example.org", "/login", true, "sid=abc123; Path=/; Max-Age=3600; Secure; HttpOnly", now);
    j.store("www.example.org", "/", true, "theme=dark; Domain=example.org", now);
    jout << j.header_for("example.org", "/inbox", true, now + 1000) << "\n";
    jout << "[" << j.header_for("example.org", "/inbox", false, now + 1000) << "]\n";
    jout << Cookie::set_header("lang", "th", "/", "", 86400, false, false, "Lax") << "\n";
    j.free();
}
```

รัน: `jexcmp 18-cookies.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
sid=abc123; theme=dark
[theme=dark]
lang=th; Path=/; Max-Age=86400; SameSite=Lax
```

(ฉบับภาษาอังกฤษ: [18-cookies.md](18-cookies.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
