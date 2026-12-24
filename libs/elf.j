// elf 0.1.0 -- reads ELF files (executables, objects, kernels): the header, the program headers (what to load where), the sections, the symbols; ELF32 and ELF64, little and big endian. For the author of a kernel or a loader.   #import <elf>   (license: MPL-2.0)
//   using Elf;   // the short form: then write the calls without Elf::   (the full form Elf::name(...) always works)
//   Elf e = Elf::parse(Fs::read_bytes("kernel.elf").take());          // e.ok false: the text e.error says why (not ELF, cut short, a table outside the file)
//   e.bits (32 or 64)  e.little (true: little endian)  e.etype (2 executable, 3 shared / pie, 1 object)  e.machine (183 AArch64, 62 x86-64, 40 ARM, 243 RISC-V)  e.entry
//   for i = 0 < e.ph_type.len; i++ { ... e.ph_type[i] (1 = load)  e.ph_flags[i] (bit 0 execute, 1 write, 2 read)  e.ph_offset[i]  e.ph_vaddr[i]  e.ph_paddr[i]  e.ph_filesz[i]  e.ph_memsz[i]  e.ph_align[i] }
//   for i = 0 < e.sh_name.len; i++ { e.sh_name[i] (a text)  e.sh_type[i]  e.sh_flags[i]  e.sh_addr[i]  e.sh_offset[i]  e.sh_size[i] }     // a file with no section headers (a stripped or minimal one) has none
//   for i = 0 < e.sym_name.len; i++ { e.sym_name[i]  e.sym_value[i]  e.sym_size[i]  e.sym_info[i] (type = info & 15: 1 object, 2 function; binding = info >> 4)  e.sym_shndx[i] }       // the symbols of the table .symtab (or .dynsym when there is no .symtab)
//   Elf::hex(v)  // an address as 0x... (a 64-bit address above 2^63 is a negative i64: this writes it as unsigned)    Elf::machine_name(183) "AArch64"    Elf::load_end(e)  // the highest address that a load segment takes (memsz)
// Everything is read from the bytes you give: nothing is mapped or run. A number that does not fit in i64 (an unsigned 64-bit above 2^63) is the same bits as a negative i64. Every table is checked against the size of the file; a bad one gives ok false.
#import <stdlib>

struct Elf {
    bool ok;
    String error;
    i64 bits;
    bool little;
    i64 etype;
    i64 machine;
    i64 entry;
    i64[] ph_type;
    i64[] ph_flags;
    i64[] ph_offset;
    i64[] ph_vaddr;
    i64[] ph_paddr;
    i64[] ph_filesz;
    i64[] ph_memsz;
    i64[] ph_align;
    String[] sh_name;
    i64[] sh_type;
    i64[] sh_flags;
    i64[] sh_addr;
    i64[] sh_offset;
    i64[] sh_size;
    i64[] sh_link;
    String[] sym_name;
    i64[] sym_value;
    i64[] sym_size;
    i64[] sym_info;
    i64[] sym_shndx;
    bool made;

    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.error.free();
        self.ph_type.free(); self.ph_flags.free(); self.ph_offset.free(); self.ph_vaddr.free(); self.ph_paddr.free(); self.ph_filesz.free(); self.ph_memsz.free(); self.ph_align.free();
        for i = 0 < self.sh_name.len; i++ { self.sh_name[i].free(); }
        self.sh_name.free(); self.sh_type.free(); self.sh_flags.free(); self.sh_addr.free(); self.sh_offset.free(); self.sh_size.free(); self.sh_link.free();
        for i = 0 < self.sym_name.len; i++ { self.sym_name[i].free(); }
        self.sym_name.free(); self.sym_value.free(); self.sym_size.free(); self.sym_info.free(); self.sym_shndx.free();
    }
    static Elf blank() {
        Elf e;
        e.ok = false;
        e.error = "";
        e.bits = 0;
        e.little = true;
        e.etype = 0; e.machine = 0; e.entry = 0;
        e.ph_type = arr(4); e.ph_flags = arr(4); e.ph_offset = arr(4); e.ph_vaddr = arr(4); e.ph_paddr = arr(4); e.ph_filesz = arr(4); e.ph_memsz = arr(4); e.ph_align = arr(4);
        e.sh_name = arr(8); e.sh_type = arr(8); e.sh_flags = arr(8); e.sh_addr = arr(8); e.sh_offset = arr(8); e.sh_size = arr(8); e.sh_link = arr(8);
        e.sym_name = arr(8); e.sym_value = arr(8); e.sym_size = arr(8); e.sym_info = arr(8); e.sym_shndx = arr(8);
        e.made = true;
        return e;
    }
    // `n` bytes at `at` as a number (little or big endian); the top bit of 8 bytes goes into the sign
    static i64 num(String d, i64 at, i64 n, bool little) {
        i64 v = 0;
        for i = 0 < n; i++ {
            i64 b = 0;
            if little { b = d[at + n - 1 - i] & 255; } else { b = d[at + i] & 255; }
            v = (v << 8) | b;
        }
        return v;
    }
    static String cstr(String d, i64 at, i64 limit) {
        String s = "";
        i64 k = at;
        while k < limit && k < d.len && d[k] != 0 { s.push(d[k]); k += 1; }
        return s;
    }
    static Elf fail(Elf e, String why) { e.error = why + ""; return e; }

    static Elf parse(String d) {
        Elf e = Elf::blank();
        if d.len < 16 || d[0] != 127 || d[1] != 'E' || d[2] != 'L' || d[3] != 'F' { e.error = "not an ELF file"; return e; }
        i64 cl = d[4] & 255;
        if cl != 1 && cl != 2 { e.error = "the class is neither ELF32 nor ELF64"; return e; }
        i64 enc = d[5] & 255;
        if enc != 1 && enc != 2 { e.error = "the data encoding is neither little nor big endian"; return e; }
        e.bits = 32;
        if cl == 2 { e.bits = 64; }
        e.little = enc == 1;
        i64 w = 4;
        if cl == 2 { w = 8; }
        i64 hsize = 52;
        if cl == 2 { hsize = 64; }
        if d.len < hsize { e.error = "the file is shorter than its header"; return e; }
        bool le = e.little;
        e.etype = Elf::num(d, 16, 2, le);
        e.machine = Elf::num(d, 18, 2, le);
        e.entry = Elf::num(d, 24, w, le);
        i64 phoff = 0; i64 shoff = 0; i64 phentsize = 0; i64 phnum = 0; i64 shentsize = 0; i64 shnum = 0; i64 shstrndx = 0;
        if cl == 2 {
            phoff = Elf::num(d, 32, 8, le); shoff = Elf::num(d, 40, 8, le);
            phentsize = Elf::num(d, 54, 2, le); phnum = Elf::num(d, 56, 2, le); shentsize = Elf::num(d, 58, 2, le); shnum = Elf::num(d, 60, 2, le); shstrndx = Elf::num(d, 62, 2, le);
        } else {
            phoff = Elf::num(d, 28, 4, le); shoff = Elf::num(d, 32, 4, le);
            phentsize = Elf::num(d, 42, 2, le); phnum = Elf::num(d, 44, 2, le); shentsize = Elf::num(d, 46, 2, le); shnum = Elf::num(d, 48, 2, le); shstrndx = Elf::num(d, 50, 2, le);
        }
        i64 phmin = 32;
        if cl == 2 { phmin = 56; }
        if phnum > 0 {
            if phentsize < phmin { return Elf::fail(e, "the size of a program header is too small"); }
            if phoff < 0 || phoff + phnum * phentsize > d.len { return Elf::fail(e, "the program headers are outside the file"); }
            for i = 0 < phnum; i++ {
                i64 p = phoff + i * phentsize;
                e.ph_type.push(Elf::num(d, p, 4, le));
                if cl == 2 {
                    e.ph_flags.push(Elf::num(d, p + 4, 4, le)); e.ph_offset.push(Elf::num(d, p + 8, 8, le)); e.ph_vaddr.push(Elf::num(d, p + 16, 8, le)); e.ph_paddr.push(Elf::num(d, p + 24, 8, le));
                    e.ph_filesz.push(Elf::num(d, p + 32, 8, le)); e.ph_memsz.push(Elf::num(d, p + 40, 8, le)); e.ph_align.push(Elf::num(d, p + 48, 8, le));
                } else {
                    e.ph_offset.push(Elf::num(d, p + 4, 4, le)); e.ph_vaddr.push(Elf::num(d, p + 8, 4, le)); e.ph_paddr.push(Elf::num(d, p + 12, 4, le));
                    e.ph_filesz.push(Elf::num(d, p + 16, 4, le)); e.ph_memsz.push(Elf::num(d, p + 20, 4, le)); e.ph_flags.push(Elf::num(d, p + 24, 4, le)); e.ph_align.push(Elf::num(d, p + 28, 4, le));
                }
            }
        }
        i64 shmin = 40;
        if cl == 2 { shmin = 64; }
        i64[] names_at = arr(8);
        if shoff > 0 && shnum > 0 {
            if shentsize < shmin { return Elf::fail(e, "the size of a section header is too small"); }
            if shoff + shnum * shentsize > d.len { return Elf::fail(e, "the section headers are outside the file"); }
            for i = 0 < shnum; i++ {
                i64 p = shoff + i * shentsize;
                names_at.push(Elf::num(d, p, 4, le));
                e.sh_type.push(Elf::num(d, p + 4, 4, le));
                if cl == 2 {
                    e.sh_flags.push(Elf::num(d, p + 8, 8, le)); e.sh_addr.push(Elf::num(d, p + 16, 8, le)); e.sh_offset.push(Elf::num(d, p + 24, 8, le)); e.sh_size.push(Elf::num(d, p + 32, 8, le)); e.sh_link.push(Elf::num(d, p + 40, 4, le));
                } else {
                    e.sh_flags.push(Elf::num(d, p + 8, 4, le)); e.sh_addr.push(Elf::num(d, p + 12, 4, le)); e.sh_offset.push(Elf::num(d, p + 16, 4, le)); e.sh_size.push(Elf::num(d, p + 20, 4, le)); e.sh_link.push(Elf::num(d, p + 24, 4, le));
                }
            }
            i64 stro = 0;
            i64 strs = 0;
            if shstrndx < shnum && e.sh_type[shstrndx] != 8 { stro = e.sh_offset[shstrndx]; strs = e.sh_size[shstrndx]; }
            for i = 0 < shnum; i++ {
                String nm = "";
                if strs > 0 && stro + strs <= d.len { nm = Elf::cstr(d, stro + names_at[i], stro + strs); }
                e.sh_name.push(nm);
            }
            // the symbols: .symtab (type 2), else .dynsym (type 11); their names are in the section named by sh_link
            i64 st = 0 - 1;
            for i = 0 < shnum; i++ { if e.sh_type[i] == 2 { st = i; break; } }
            if st < 0 { for i = 0 < shnum; i++ { if e.sh_type[i] == 11 { st = i; break; } } }
            if st >= 0 {
                i64 esz = 16;
                if cl == 2 { esz = 24; }
                i64 so = e.sh_offset[st];
                i64 sn = e.sh_size[st] / esz;
                i64 link = e.sh_link[st];
                i64 no = 0;
                i64 ns = 0;
                if link >= 0 && link < shnum { no = e.sh_offset[link]; ns = e.sh_size[link]; }
                if so < 0 || so + sn * esz > d.len || no < 0 || no + ns > d.len { return Elf::fail(e, "the symbol table is outside the file"); }
                for i = 0 < sn; i++ {
                    i64 p = so + i * esz;
                    i64 nameoff = Elf::num(d, p, 4, le);
                    if cl == 2 {
                        e.sym_info.push(d[p + 4] & 255); e.sym_shndx.push(Elf::num(d, p + 6, 2, le)); e.sym_value.push(Elf::num(d, p + 8, 8, le)); e.sym_size.push(Elf::num(d, p + 16, 8, le));
                    } else {
                        e.sym_value.push(Elf::num(d, p + 4, 4, le)); e.sym_size.push(Elf::num(d, p + 8, 4, le)); e.sym_info.push(d[p + 12] & 255); e.sym_shndx.push(Elf::num(d, p + 14, 2, le));
                    }
                    e.sym_name.push(Elf::cstr(d, no + nameoff, no + ns));
                }
            }
        }
        names_at.free();
        e.ok = true;
        return e;
    }
    static String hex(i64 v) {
        String h = "0123456789abcdef";
        String o = "";
        bool started = false;
        i64 k = 15;
        while k >= 0 {
            i64 nib = (v >> (4 * k)) & 15;
            if nib != 0 || started || k == 0 { o.push(h[nib]); started = true; }
            k -= 1;
        }
        return "0x" + o;
    }
    static String machine_name(i64 m) {
        if m == 183 { return "AArch64"; }
        if m == 62 { return "x86-64"; }
        if m == 3 { return "x86"; }
        if m == 40 { return "ARM"; }
        if m == 243 { return "RISC-V"; }
        if m == 8 { return "MIPS"; }
        if m == 21 { return "PowerPC64"; }
        return "unknown";
    }
    // a > b when both are read as unsigned 64-bit numbers
    static bool ugt(i64 a, i64 b) { i64 flip = 1 << 63; return (a xor flip) > (b xor flip); }
    // the first address after the highest load segment (virtual address + memory size), or 0 when there is none
    static i64 load_end(Elf^ e) {
        i64 top = 0;
        for i = 0 < e^.ph_type.len; i++ { if e^.ph_type[i] == 1 { i64 t = e^.ph_vaddr[i] + e^.ph_memsz[i]; if Elf::ugt(t, top) { top = t; } } }
        return top;
    }
}
