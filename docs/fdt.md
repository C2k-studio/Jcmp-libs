# `<fdt>` — read a device tree blob (.dtb): nodes, properties, reg ranges, compatible strings, memory reservations

Version 0.1.0 · source: [`libs/fdt.j`](../libs/fdt.j) · license MPL-2.0

## Install and use

```
jex install fdt        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove fdt         # take it away
```

In your program:

```
#import <fdt>
```

Build: `jexcmp program.jex -o program`

## What it is

The device tree that a boot loader gives to a kernel describes the machine: its memory, its CPUs, its devices and where they are. This library reads the flattened form (.dtb, Devicetree Specification chapter 5) from bytes: the nodes with their paths, the properties, the reservation list, and answers by path, by cell, by string and by `reg`. Nothing is mapped or run; every offset is checked against the blob. Checked against blobs written by an encoder made from the specification (150 random trees, a tree like the one of QEMU "virt", damaged blobs).

## The first minute

```
#import <fdt>
FdtDoc d = Fdt::parse(bytes);
if !d.ok { jerr << d.error << "\n"; return; }
i64 mem = d.find("/memory");
i64 base = d.reg_addr(mem, 0, 2, 2);     // 2 address cells, 2 size cells
i64 size = d.reg_size(mem, 0, 2, 2);
```

## The calls you need

| call | what it does |
|---|---|
| `Fdt::parse(bytes)` | `FdtDoc`: `ok` `error` `version` `totalsize` `boot_cpu` |
| `d.find(path)` | a node number or -1; a part without `@unit` matches the first node of that name |
| `d.node_name(n)` `path(n)` `parent(n)` `child_count(n)` `child(n, i)` `node_count()` | the tree; node 0 is the root |
| `d.has(n, name)` `prop(n, name)` `u32(n, name, i)` `u64(n, name, i)` `text(n, name)` | properties; -1 when missing |
| `d.string_count` `string_at` `compatible(n, word)` | lists of strings such as `compatible` |
| `d.reg_addr(n, i, ac, sc)` `reg_size(n, i, ac, sc)` | the i-th (address, size) of `reg` |
| `d.reserve_count()` `reserve_addr(i)` `reserve_size(i)` | the memory reservations |

## Mistakes that people make

* `#address-cells` and `#size-cells` come from the parent of the node: read them (`d.u32(parent, "#address-cells", 0)`) and pass them to `reg_addr`.
* A number of 2^63 or more has the same bits as a negative i64.
* Look at `d.ok` first; a damaged blob gives a reason, never a read outside the blob.
* Phandle references are numbers: find the node with the property `phandle` yourself (`d.phandle(n)` reads it).
* Free the document.

## Memory

A copy of the blob and a few strings for each node and property.

## Cost

One pass; `find` walks the children.

## See also

`<elf>`, `<bitmap>`, `<slab>`.

## About (the header of the library)

```
fdt 0.1.0 -- reads a flattened device tree (the .dtb that a boot loader hands to a kernel: Devicetree Specification chapter 5): the nodes, their properties, the memory reservations; look up by path, read numbers, strings and reg ranges.   #import <fdt>   (license: MPL-2.0)
  using Fdt;   // the short form: then write the calls without Fdt::   (the full form Fdt::name(...) always works)
  FdtDoc d = Fdt::parse(bytes);                       // bytes: the whole blob as a String; d.ok false: d.error says why (magic, version, a table outside the blob, an unfinished node)
  i64 uart = d.find("/soc/uart@10000");   i64 u2 = d.find("/soc/uart");      // a node number or -1; a name without @unit also finds the first node of that name
  d.node_name(n)  d.path(n)  d.parent(n)  d.child_count(n)  d.child(n, i)  d.node_count()      // node 0 is the root
  d.has(n, "status")  d.prop(n, "compatible") (the bytes)  d.u32(n, "clock-frequency", 0) (the cell number 0)  d.u64(n, "reg", 0)  d.text(n, "model")  d.string_count(n, "compatible")  d.string_at(n, "compatible", 1)
  d.compatible(n, "ns16550a")                          // true when one of the strings of compatible is that
  d.reg_addr(n, i, ac, sc)   d.reg_size(n, i, ac, sc)  // the i-th (address, size) of reg for #address-cells ac and #size-cells sc of the parent (1 or 2 cells each)
  d.reserve_count()  d.reserve_addr(i)  d.reserve_size(i)   d.version  d.totalsize  d.boot_cpu
Everything is read from the bytes you give (big endian numbers, as in the file); nothing is mapped. A number of 2^63 or more is the same bits as a negative i64. Every offset is checked against the size of the blob; a damaged blob
gives ok false, never a read outside it. Versions 16 and 17 are read (the header of version 17 has the size of the structure block; version 16 is taken as the same layout without that field).
Not here: phandle references followed for you (a `u32` of a property is the number; look the node up with `d.phandle(n)` which gives the value of the property "phandle"), the overlays, writing a tree.
```

## Example

File `examples/fdt.jex`; build and run it:

```
jexcmp examples/fdt.jex -o fdt && ./fdt
```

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

Output:

```
3 nodes, version 17
memory at 2147483648 size 134217728
uart at 268435456 size 256 ns16550a true
```
