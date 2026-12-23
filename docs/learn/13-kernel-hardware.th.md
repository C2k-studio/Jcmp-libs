# 6.23 kernel: ฮาร์ดแวร์อยู่ที่ไหน

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: OS kernel ต้องมีมาก่อน: บทที่ 12
ต่อไป: [14-data-formats](14-data-formats.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมในส่วน Show เป็นไฟล์ `.jex` แล้วคอมไพล์ด้วย `jexcmp`
2. อ่านบรรทัดต่อบรรทัดในส่วน Read แล้วจับคู่กับโค้ด
3. คำนวณผลลัพธ์ด้วยมือก่อนรัน แล้วเทียบกับผลที่แสดง
4. ทำแบบฝึกหัดข้างล่าง

**แบบฝึกหัด:** เพิ่มรายการ `reg` ตัวที่สอง (อีก 16 ไบต์) ให้ uart แล้วอ่านด้วย `d.reg_addr(uart_node, 1, 2, 2)`

## Read (อ่าน)

boot loader ส่ง device tree ให้ kernel เป็นก้อนไบต์ที่บอกว่าหน่วยความจำอยู่ที่ไหนและมีอุปกรณ์อะไรบ้าง `<fdt>` อ่านมัน โปรแกรมนี้สร้างก้อนเล็ก ๆ ด้วยมือ (ส่วนหัว รายการจองหน่วยความจำที่ว่าง บล็อกโครงสร้างของ node และ property และบล็อกสตริง ทั้งหมดเป็น big endian ตามสเปก) แล้วถามว่าหน่วยความจำอยู่ที่ไหน และพอร์ตอนุกรมอยู่ที่ไหนและต้องใช้ไดรเวอร์ตัวไหน `reg` เก็บที่อยู่และขนาดเป็นจำนวน cell ขนาด 4 ไบต์ตามที่ node แม่บอก (`#address-cells` และ `#size-cells` ที่นี่คือ 2 และ 2)

ตรวจด้วยมือ: root มีลูกสองตัว จึงมี 3 node `reg` ของหน่วยความจำคือ cell `0, 0x80000000, 0, 0x8000000` ที่อยู่ `0x80000000` = 2147483648 ขนาด `0x8000000` = 134217728 (128 MB) uart อยู่ที่ `0x10000000` = 268435456 ขนาด `0x100` = 256 และ `compatible` คือ `ns16550a`

## Show (ดู)

```jex
#import <stdlib>
#import <fdt>

String be(i64 v, i64 n) {
    String o = "";
    for i in 0..n { o.push((char)((v >> (8 * (n - 1 - i))) & 255)); }
    return o;
}

// a node name or a value, padded with zeros to a multiple of 4
String pad4(String s) {
    String o = s + "";
    while o.len % 4 != 0 { o.push((char)0); }
    return o;
}

void main() {
    // the strings block: "#address-cells" at 0, "#size-cells" at 15, "reg" at 27, "compatible" at 31
    String strs = "#address-cells";
    strs.push((char)0);
    strs.append("#size-cells");
    strs.push((char)0);
    strs.append("reg");
    strs.push((char)0);
    strs.append("compatible");
    strs.push((char)0);
    String compat = "ns16550a";
    compat.push((char)0);
    String st = be(1, 4) + be(0, 4);                                              // the root node: an empty name
    st = st + be(3, 4) + be(4, 4) + be(0, 4) + be(2, 4);                          // #address-cells = 2
    st = st + be(3, 4) + be(4, 4) + be(15, 4) + be(2, 4);                         // #size-cells = 2
    String mem = "memory@80000000";
    mem.push((char)0);
    st = st + be(1, 4) + pad4(mem);
    st = st + be(3, 4) + be(16, 4) + be(27, 4) + be(0, 4) + be(0x80000000, 4) + be(0, 4) + be(0x8000000, 4);
    st = st + be(2, 4);
    String uart = "uart@10000000";
    uart.push((char)0);
    st = st + be(1, 4) + pad4(uart);
    st = st + be(3, 4) + be(9, 4) + be(31, 4) + pad4(compat);
    st = st + be(3, 4) + be(16, 4) + be(27, 4) + be(0, 4) + be(0x10000000, 4) + be(0, 4) + be(0x100, 4);
    st = st + be(2, 4) + be(2, 4) + be(9, 4);
    i64 off_struct = 56;
    i64 off_strs = off_struct + st.len;
    String blob = be(0xd00dfeed, 4) + be(off_strs + strs.len, 4) + be(off_struct, 4) + be(off_strs, 4) + be(40, 4) + be(17, 4) + be(16, 4) + be(0, 4) + be(strs.len, 4) + be(st.len, 4);
    blob = blob + be(0, 8) + be(0, 8) + st + strs;                                // no memory reservations
    FdtDoc d = Fdt::parse(blob);
    if !d.ok { jout << "bad tree: " << d.error << "\n"; return; }
    i64 mem_node = d.find("/memory");
    i64 uart_node = d.find("/uart");
    jout << d.node_count() << " nodes, version " << d.version << "\n";
    jout << "memory at " << d.reg_addr(mem_node, 0, 2, 2) << " size " << d.reg_size(mem_node, 0, 2, 2) << "\n";
    jout << "uart at " << d.reg_addr(uart_node, 0, 2, 2) << " size " << d.reg_size(uart_node, 0, 2, 2) << " ns16550a " << d.compatible(uart_node, "ns16550a") << "\n";
    d.free();
}
```

รัน: `jexcmp 13-kernel-hardware.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
3 nodes, version 17
memory at 2147483648 size 134217728
uart at 268435456 size 256 ns16550a true
```

(ฉบับภาษาอังกฤษ: [13-kernel-hardware.md](13-kernel-hardware.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
