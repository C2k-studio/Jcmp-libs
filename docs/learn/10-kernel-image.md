# 6.17 A kernel: reading the image to load

For: someone new to the language. Subject: OS kernel. Assumes: lesson 9.
Next: [11-kernel-counters](11-kernel-counters.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Change the flags to 6 (read + write) and the entry point; which line changes?

## Read

To start a program (or itself) a loader reads an ELF image: the header says the machine and the entry point, the program headers say what to copy where (`ph_vaddr`, `ph_filesz` bytes from the file, `ph_memsz` in memory; the rest of memsz is zeroed). The program builds a tiny image by hand (64 + 56 bytes, little endian, written with a helper `le`) and reads it with `<elf>`.

Check by hand: machine 183 is AArch64; `0x90` is 144 bytes in the file and `0x2000` is 8192 in memory; the load ends at `0x400000 + 0x2000 = 0x402000`; flags 5 means read (4) + execute (1).

## Show

```jex
#import <stdlib>
#import <elf>

String le(i64 v, i64 n) {
    String o = "";
    for i in 0..n { o.push((char)((v >> (8 * i)) & 255)); }
    return o;
}

void main() {
    // a 64-byte ELF header and one 56-byte program header, written by hand
    String img = le(127, 1) + "ELF";
    img = img + le(2, 1) + le(1, 1) + le(1, 1) + le(0, 9);     // 64-bit, little endian, version 1, padding
    img = img + le(2, 2) + le(183, 2) + le(1, 4) + le(0x400080, 8) + le(64, 8) + le(0, 8) + le(0, 4);
    img = img + le(64, 2) + le(56, 2) + le(1, 2) + le(64, 2) + le(0, 2) + le(0, 2);
    img = img + le(1, 4) + le(5, 4) + le(0, 8) + le(0x400000, 8) + le(0x400000, 8) + le(0x90, 8) + le(0x2000, 8) + le(0x1000, 8);
    Elf e = Elf::parse(img);
    if !e.ok { jout << "bad image: " << e.error << "\n"; return; }
    jout << Elf::machine_name(e.machine) << " " << e.bits << "-bit entry " << Elf::hex(e.entry) << "\n";
    jout << "load " << Elf::hex(e.ph_vaddr[0]) << " filesz " << e.ph_filesz[0] << " memsz " << e.ph_memsz[0] << " flags " << e.ph_flags[0] << "\n";
    jout << "ends at " << Elf::hex(Elf::load_end(@e)) << "\n";
}
```

Run it: `jexcmp 10-kernel-image.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
AArch64 64-bit entry 0x400080
load 0x400000 filesz 144 memsz 8192 flags 5
ends at 0x402000
```
