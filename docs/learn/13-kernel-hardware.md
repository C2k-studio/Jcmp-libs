# 6.22 A kernel: where is the hardware?

For: someone new to the language. Subject: OS kernel. Assumes: lesson 12.
Next: [14-data-formats](14-data-formats.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Add a second `reg` entry (another 16 bytes) to the uart and read it with `d.reg_addr(uart_node, 1, 2, 2)`.

## Read

A boot loader hands the kernel a device tree: a blob of bytes that says where the memory is and which devices there are. `<fdt>` reads it. This program builds a tiny blob by hand (the header, an empty reservation list, a structure block of nodes and properties, and a strings block, all in big endian as the specification says), then asks: where is the memory, and where is the serial port and which driver does it need? `reg` holds an address and a size in as many 4-byte cells as the parent says (`#address-cells` and `#size-cells`, here 2 and 2).

Check by hand: the root has two children, so 3 nodes. The memory `reg` is the cells `0, 0x80000000, 0, 0x8000000`: address `0x80000000` = 2147483648, size `0x8000000` = 134217728 (128 MB). The uart is at `0x10000000` = 268435456 with size `0x100` = 256, and its `compatible` is `ns16550a`.

## Show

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

Run it: `jexcmp 13-kernel-hardware.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
3 nodes, version 17
memory at 2147483648 size 134217728
uart at 268435456 size 256 ns16550a true
```
