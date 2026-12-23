# `<elf>` — read ELF files: header, program headers, sections, symbols (ELF32 / ELF64, either byte order)

Version 0.1.0 · source: [`libs/elf.j`](../libs/elf.j) · license MPL-2.0

## Install and use

```
jex install elf        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove elf         # take it away
```

In your program:

```
#import <elf>
```

Build: `jexcmp program.jex -o program`

## What it is

A reader for ELF files, made for the author of a kernel or a loader: the header (class, byte order, type, machine, entry), the program headers (what to load where, with flags), the sections with their names, and the symbol table. It reads from bytes you give it and maps or runs nothing. Checked against an independent reader written from the specification on real files and on files made for the test (32 and 64 bits, big and little endian, kernel addresses above 2^63, bad files).

## The first minute

```
#import <elf>
Elf e = Elf::parse(Fs::read_bytes("kernel.elf").take());
if e.ok { jout << Elf::hex(e.entry) << "\n"; }
e.free();
```

## The calls you need

| call | gives |
|---|---|
| `Elf::parse(bytes)` | an `Elf`; `ok` false and `error` when the file is bad |
| `e.bits` `little` `etype` `machine` `entry` | the header |
| `e.ph_type[i]` `ph_flags` `ph_offset` `ph_vaddr` `ph_paddr` `ph_filesz` `ph_memsz` `ph_align` | the program headers (type 1 = load; flags: 1 execute, 2 write, 4 read) |
| `e.sh_name[i]` `sh_type` `sh_flags` `sh_addr` `sh_offset` `sh_size` | the sections (none in a file without a section table) |
| `e.sym_name[i]` `sym_value` `sym_size` `sym_info` `sym_shndx` | the symbols of `.symtab` (or `.dynsym`) |
| `Elf::hex(v)` `machine_name(m)` `load_end(@e)` | helpers |

## Mistakes that people make

* A 64-bit address above 2^63 is a negative `i64`: print it with `Elf::hex`, compare with the unsigned rule (`Elf::ugt`), do not use `<`.
* `ok` false means the tables were not trusted: nothing else in the struct is valid.
* A stripped or minimal file has no sections or symbols: the lists are empty, not an error.
* This reads; a loader still has to map the segments with the right rights and clear the memory after `filesz`.
* Call `free()`.

## Memory

About a dozen small arrays for the tables; the file bytes are not copied except for the names.

## Cost

One pass over the headers and the symbol table.

## See also

`<pe>` (the Windows format), `<checksum>`, `<host>`, `docs/BARE.md` (programs without an OS).

## About (the header of the library)

```
elf 0.1.0 -- reads ELF files (executables, objects, kernels): the header, the program headers (what to load where), the sections, the symbols; ELF32 and ELF64, little and big endian. For the author of a kernel or a loader.   #import <elf>   (license: MPL-2.0)
  using Elf;   // the short form: then write the calls without Elf::   (the full form Elf::name(...) always works)
  Elf e = Elf::parse(Fs::read_bytes("kernel.elf").take());          // e.ok false: the text e.error says why (not ELF, cut short, a table outside the file)
  e.bits (32 or 64)  e.little (true: little endian)  e.etype (2 executable, 3 shared / pie, 1 object)  e.machine (183 AArch64, 62 x86-64, 40 ARM, 243 RISC-V)  e.entry
  for i in 0..e.ph_type.len { ... e.ph_type[i] (1 = load)  e.ph_flags[i] (bit 0 execute, 1 write, 2 read)  e.ph_offset[i]  e.ph_vaddr[i]  e.ph_paddr[i]  e.ph_filesz[i]  e.ph_memsz[i]  e.ph_align[i] }
  for i in 0..e.sh_name.len { e.sh_name[i] (a text)  e.sh_type[i]  e.sh_flags[i]  e.sh_addr[i]  e.sh_offset[i]  e.sh_size[i] }     // a file with no section headers (a stripped or minimal one) has none
  for i in 0..e.sym_name.len { e.sym_name[i]  e.sym_value[i]  e.sym_size[i]  e.sym_info[i] (type = info & 15: 1 object, 2 function; binding = info >> 4)  e.sym_shndx[i] }       // the symbols of the table .symtab (or .dynsym when there is no .symtab)
  Elf::hex(v)  // an address as 0x... (a 64-bit address above 2^63 is a negative i64: this writes it as unsigned)    Elf::machine_name(183) "AArch64"    Elf::load_end(e)  // the highest address that a load segment takes (memsz)
Everything is read from the bytes you give: nothing is mapped or run. A number that does not fit in i64 (an unsigned 64-bit above 2^63) is the same bits as a negative i64. Every table is checked against the size of the file; a bad one gives ok false.
```

## Example

File `examples/elf.jex`; build and run it:

```
jexcmp examples/elf.jex -o elf && ./elf
```

```jex
// reads this program's own ELF file and lists what a loader would map
#import <stdlib>
#import <elf>

fnv main() {
    String[] a = Env::args();
    String data = "";
    Result<String, Error> r = Fs::read_bytes(a[0]);
    switch r { Result::Ok(v): { data = v; } Result::Err(e): { } }
    Elf e = Elf::parse(data);
    if !e.ok { jout << "not an ELF file: " << e.error << "\n"; e.free(); return; }
    jout << e.bits << "-bit, machine " << Elf::machine_name(e.machine) << ", entry " << Elf::hex(e.entry) << "\n";
    for i in 0..e.ph_type.len {
        if e.ph_type[i] != 1 { continue; }
        jout << "load " << Elf::hex(e.ph_vaddr[i]) << " size " << e.ph_memsz[i] << " (file " << e.ph_filesz[i] << ") flags " << e.ph_flags[i] << "\n";
    }
    jout << "ends at " << Elf::hex(Elf::load_end(@e)) << "\n";
    e.free();
}
```

Output:

```
64-bit, machine AArch64, entry 0x4000b0
load 0x400000 size 47924 (file 47924) flags 5
load 0x10000000 size 61440 (file 0) flags 6
ends at 0x1000f000
```
