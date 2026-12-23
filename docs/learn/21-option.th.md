# 4.6 ค่าที่อาจไม่มี: Option

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: Language ต้องมีมาก่อน: บทที่ 20
ต่อไป: [22-data-enums](22-data-enums.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `option.jex`
2. `index_of` คืน `Some(ตำแหน่ง)` เมื่อเจอเลข และ `None` เมื่อไม่เจอ
3. ถามด้วย `is_some()` หรือ `is_none()` ดึงค่าด้วย `unwrap()` หรือดึงค่าหรือใช้ `x` ด้วย `or(x)`
4. รันแล้วบอกว่า `unwrap()` กับ `missing` จะเกิดอะไร (มัน throw: อย่าเรียกก่อนถาม)

**แบบฝึกหัด:** เขียน `last_even(int[] a)` ที่คืน `Option<int>` แล้วทดสอบกับอาร์เรย์ว่าง

## Read (อ่าน)

หลายภาษาใช้ค่าพิเศษ (-1, null) แทน "ไม่มี" แล้วโปรแกรมลืมตรวจ `Option<T>` ทำให้ "อาจไม่มี" เป็นคนละชนิดกับ `T` คุณจึงต้องเปิดมันก่อนใช้ค่า `None` ไม่มีข้อผิดพลาดติดไปด้วย: บอกแค่ว่าไม่มีค่า (ใช้ `Result` เมื่ออยากบอกเหตุผล) `or(ค่าสำรอง)` คือทางลัดสำหรับค่าเริ่มต้น

## Show (ดู)

```jex
#import <stdlib>

Option<int> index_of(int[] a, int want) {
    for i in 0..a.len {
        if a[i] == want { return Option<int>::Some(i); }
    }
    return Option<int>::None;
}

void main() {
    int[] a = arr(4);
    a.push(5);
    a.push(8);
    a.push(13);
    Option<int> found = index_of(a, 8);
    Option<int> missing = index_of(a, 99);
    jout << found.is_some() << " " << found.unwrap() << "\n";
    jout << missing.is_none() << " " << missing.or(0 - 1) << "\n";
    a.free();
}
```

รัน: `jexcmp 21-option.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
true 1
true -1
```

เลข 8 อยู่ตำแหน่ง 1 `is_some()` จึงเป็นจริงและ `unwrap()` ได้ 1 เลข 99 ไม่อยู่ `is_none()` จึงเป็นจริงและ `or(0 - 1)` ได้ -1

(ฉบับภาษาอังกฤษ: [21-option.md](21-option.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
