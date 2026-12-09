// pe.j - read and write small 64-bit Windows programs (PE32+).  Version 0.1.0.  MPL-2.0
// Format: https://learn.microsoft.com/en-us/windows/win32/debug/pe-format
// Bytes are held in a String. Imports are given as lines "DLL:Func,Func" in a String[].
// Fixed layout: image base 0x400000, code at RVA 0x1000, then one data section (import tables, then your data).
// pe_write needs the code to fit in one page less than 16 MiB; pe_parse reads headers, sections and imports.
#import <stdlib>

fnv pe_put(String s, i64 v, i64 n) { for i = 0 < n; i++ { s.push((char)((v >> (8 * i)) & 255)); } }
fnv pe_zero(String s, i64 upto) { while s.len < upto { s.push((char)0); } }
fnv pe_bytes(String s, String b) { for i = 0 < b.len; i++ { s.push(b[i]); } }
i64 pe_up(i64 n, i64 a) { return (n + a - 1) / a * a; }
fnv pe_poke(String s, i64 at, i64 v, i64 n) { for i = 0 < n; i++ { s[at + i] = (char)((v >> (8 * i)) & 255); } }

// the number of functions of all lines
i64 pe_count(String[] imports) {
    i64 n = 0;
    for i = 0 < imports.len; i++ {
        i64 c = imports[i].find(":");
        n += 1;
        for k = c + 1 < imports[i].len; k++ { if imports[i][k] == ',' { n += 1; } }
    }
    return n;
}

i64 pe_text_rva() { return 4096; }
i64 pe_data_rva(i64 code_len) { return 4096 + pe_up(code_len, 4096); }

// where the address of imported function k (counted over all lines) will be, as an RVA
i64 pe_iat_rva(String[] imports, i64 code_len, i64 k) {
    i64 slots = pe_count(imports) + imports.len;
    i64 at = pe_data_rva(code_len) + (imports.len + 1) * 20 + 8 * slots;
    i64 seen = 0;
    for i = 0 < imports.len; i++ {
        i64 c = imports[i].find(":");
        i64 here = 1;
        for j = c + 1 < imports[i].len; j++ { if imports[i][j] == ',' { here += 1; } }
        if k < seen + here { return at + 8 * (k - seen); }
        seen += here;
        at += 8 * (here + 1);
    }
    return -1;
}

// the data section: the import tables. Your data follows it: its RVA is pe_data_rva + the length of this
String pe_imports(String[] imports, i64 code_len) {
    i64 rva = pe_data_rva(code_len);
    i64 nd = imports.len;
    i64 slots = pe_count(imports) + nd;
    i64 ilt = (nd + 1) * 20;
    i64 iat = ilt + 8 * slots;
    i64 names = iat + 8 * slots;
    String t = "";
    pe_zero(t, names);
    i64 slot = 0;
    for i = 0 < nd; i++ {
        i64 c = imports[i].find(":");
        i64 first = slot;
        i64 from = c + 1;
        for j = c + 1 < imports[i].len + 1; j++ {
            if j == imports[i].len || imports[i][j] == ',' {
                i64 here = rva + t.len;
                pe_put(t, 0, 2);
                for k = from < j; k++ { t.push(imports[i][k]); }
                t.push((char)0);
                if t.len % 2 != 0 { t.push((char)0); }
                pe_poke(t, ilt + 8 * slot, here, 8);
                pe_poke(t, iat + 8 * slot, here, 8);
                slot += 1;
                from = j + 1;
            }
        }
        slot += 1;
        i64 dll = rva + t.len;
        for k = 0 < c; k++ { t.push(imports[i][k]); }
        t.push((char)0);
        if t.len % 2 != 0 { t.push((char)0); }
        pe_poke(t, 20 * i, rva + ilt + 8 * first, 4);
        pe_poke(t, 20 * i + 12, dll, 4);
        pe_poke(t, 20 * i + 16, rva + iat + 8 * first, 4);
    }
    return t;
}

fnv pe_section(String h, char^ name, i64 vsize, i64 rva, i64 rsize, i64 raw, i64 flags) {
    i64 at = h.len;
    for i = 0 < 8; i++ { if name[i] == 0 { break; } h.push(name[i]); }
    pe_zero(h, at + 8);
    pe_put(h, vsize, 4); pe_put(h, rva, 4); pe_put(h, rsize, 4); pe_put(h, raw, 4);
    pe_put(h, 0, 4); pe_put(h, 0, 4); pe_put(h, 0, 2); pe_put(h, 0, 2); pe_put(h, flags, 4);
}

// a whole program: code (entry at its first byte) and data (after the import tables)
String pe_write(String code, String data, String[] imports) {
    String idata = pe_imports(imports, code.len);
    pe_bytes(idata, data);
    i64 drva = pe_data_rva(code.len);
    i64 text_raw = pe_up(code.len, 512);
    i64 data_raw = pe_up(idata.len, 512);
    i64 slots = pe_count(imports) + imports.len;
    String h = "MZ";
    pe_zero(h, 60);
    pe_put(h, 128, 4);
    pe_zero(h, 128);
    pe_put(h, 17744, 4);                                   // "PE"
    pe_put(h, 34404, 2); pe_put(h, 2, 2); pe_put(h, 0, 4); pe_put(h, 0, 4); pe_put(h, 0, 4); pe_put(h, 240, 2); pe_put(h, 34, 2);
    pe_put(h, 523, 2); pe_put(h, 14, 1); pe_put(h, 0, 1);
    pe_put(h, text_raw, 4); pe_put(h, data_raw, 4); pe_put(h, 0, 4); pe_put(h, 4096, 4); pe_put(h, 4096, 4);
    pe_put(h, 4194304, 8); pe_put(h, 4096, 4); pe_put(h, 512, 4);
    pe_put(h, 6, 2); pe_put(h, 0, 2); pe_put(h, 0, 4); pe_put(h, 6, 2); pe_put(h, 0, 2); pe_put(h, 0, 4);
    pe_put(h, drva + pe_up(idata.len, 4096), 4); pe_put(h, 512, 4); pe_put(h, 0, 4); pe_put(h, 3, 2); pe_put(h, 0, 2);
    pe_put(h, 1048576, 8); pe_put(h, 4096, 8); pe_put(h, 1048576, 8); pe_put(h, 4096, 8);
    pe_put(h, 0, 4); pe_put(h, 16, 4);
    i64 dirs = h.len;
    pe_zero(h, dirs + 128);
    pe_poke(h, dirs + 8, drva, 4); pe_poke(h, dirs + 12, (imports.len + 1) * 20, 4);
    pe_poke(h, dirs + 96, drva + (imports.len + 1) * 20 + 8 * slots, 4); pe_poke(h, dirs + 100, 8 * slots, 4);
    pe_section(h, ".text", code.len, 4096, text_raw, 512, 1610612768);
    pe_section(h, ".idata", idata.len, drva, data_raw, 512 + text_raw, 3221225536);
    pe_zero(h, 512);
    pe_bytes(h, code);
    pe_zero(h, 512 + text_raw);
    pe_bytes(h, idata);
    pe_zero(h, 512 + text_raw + data_raw);
    return h;
}

struct PeFile {
    bool ok;
    i64 entry;            // RVA
    i64 base;
    String[] sections;    // "name rva vsize"
    String[] imports;     // "DLL:Func,Func"
    fnv free(self) { self.sections.free(); self.imports.free(); }
}

i64 pe_get(String s, i64 at, i64 n) {
    if at < 0 || at + n > s.len { return 0; }
    i64 v = 0;
    for i = 0 < n; i++ { v = v | (((i64)s[at + i] & 255) << (8 * i)); }
    return v;
}

// the file offset of an RVA, -1 if no section holds it
i64 pe_offset(String f, i64 rva) {
    i64 nt = pe_get(f, 60, 4);
    i64 sec = nt + 24 + pe_get(f, nt + 20, 2);
    for i = 0 < pe_get(f, nt + 6, 2); i++ {
        i64 s = sec + 40 * i;
        i64 va = pe_get(f, s + 12, 4);
        if rva >= va && rva < va + pe_get(f, s + 16, 4) { return pe_get(f, s + 20, 4) + rva - va; }
    }
    return -1;
}

fnv pe_cstr(String f, i64 at, String out) {
    while at >= 0 && at < f.len && f[at] != 0 { out.push(f[at]); at += 1; }
}

fnv pe_parse(String f, PeFile^ p) {
    p^.ok = false;
    p^.sections.free(); p^.sections = arr(4);
    p^.imports.free(); p^.imports = arr(4);
    i64 nt = pe_get(f, 60, 4);
    if pe_get(f, 0, 2) != 23117 || pe_get(f, nt, 4) != 17744 || pe_get(f, nt + 24, 2) != 523 { return; }
    p^.entry = pe_get(f, nt + 40, 4);
    p^.base = pe_get(f, nt + 48, 8);
    i64 sec = nt + 24 + pe_get(f, nt + 20, 2);
    for i = 0 < pe_get(f, nt + 6, 2); i++ {
        i64 s = sec + 40 * i;
        String line = "";
        for k = 0 < 8; k++ { if pe_get(f, s + k, 1) == 0 { break; } line.push(f[s + k]); }
        String rva = stg(pe_get(f, s + 12, 4));
        String vs = stg(pe_get(f, s + 8, 4));
        line.push(' '); pe_bytes(line, rva); line.push(' '); pe_bytes(line, vs);
        p^.sections.push(line);
    }
    i64 d = pe_offset(f, pe_get(f, nt + 24 + 120, 4));
    while d >= 0 && pe_get(f, d + 12, 4) != 0 {
        String line = "";
        pe_cstr(f, pe_offset(f, pe_get(f, d + 12, 4)), line);
        line.push(':');
        i64 t = pe_offset(f, pe_get(f, d, 4));
        i64 n = 0;
        while t >= 0 && pe_get(f, t, 8) != 0 {
            if n > 0 { line.push(','); }
            pe_cstr(f, pe_offset(f, pe_get(f, t, 4)) + 2, line);
            t += 8; n += 1;
        }
        p^.imports.push(line);
        d += 20;
    }
    p^.ok = true;
}

// the whole file, zero bytes included (Fs::read_text stops at the first zero byte); empty on failure
String pe_load(char^ path) {
    String out = "";
    i64 fd = Sys::open_read(path);
    if fd < 0 { return out; }
    char buf[4096];
    while true {
        i64 n = Sys::read(fd, @buf, 4096);
        if n <= 0 { break; }
        for i = 0 < n; i++ { out.push(buf[i]); }
    }
    Sys::close(fd);
    return out;
}
