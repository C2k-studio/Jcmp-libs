# Lesson: where is the hardware?

1. `FdtDoc d = Fdt::parse(blob);` and check `d.ok`.
2. `i64 n = d.find("/memory");`
3. `d.reg_addr(n, 0, 2, 2)` and `d.reg_size(n, 0, 2, 2)` give where the memory is and how big.
4. `d.compatible(node, "ns16550a")` tells which driver to use.
