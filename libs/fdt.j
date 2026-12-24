// fdt 0.1.0 -- reads a flattened device tree (the .dtb that a boot loader hands to a kernel: Devicetree Specification chapter 5): the nodes, their properties, the memory reservations; look up by path, read numbers, strings and reg ranges.   #import <fdt>   (license: MPL-2.0)
//   using Fdt;   // the short form: then write the calls without Fdt::   (the full form Fdt::name(...) always works)
//   FdtDoc d = Fdt::parse(bytes);                       // bytes: the whole blob as a String; d.ok false: d.error says why (magic, version, a table outside the blob, an unfinished node)
//   i64 uart = d.find("/soc/uart@10000");   i64 u2 = d.find("/soc/uart");      // a node number or -1; a name without @unit also finds the first node of that name
//   d.node_name(n)  d.path(n)  d.parent(n)  d.child_count(n)  d.child(n, i)  d.node_count()      // node 0 is the root
//   d.has(n, "status")  d.prop(n, "compatible") (the bytes)  d.u32(n, "clock-frequency", 0) (the cell number 0)  d.u64(n, "reg", 0)  d.text(n, "model")  d.string_count(n, "compatible")  d.string_at(n, "compatible", 1)
//   d.compatible(n, "ns16550a")                          // true when one of the strings of compatible is that
//   d.reg_addr(n, i, ac, sc)   d.reg_size(n, i, ac, sc)  // the i-th (address, size) of reg for #address-cells ac and #size-cells sc of the parent (1 or 2 cells each)
//   d.reserve_count()  d.reserve_addr(i)  d.reserve_size(i)   d.version  d.totalsize  d.boot_cpu
// Everything is read from the bytes you give (big endian numbers, as in the file); nothing is mapped. A number of 2^63 or more is the same bits as a negative i64. Every offset is checked against the size of the blob; a damaged blob
// gives ok false, never a read outside it. Versions 16 and 17 are read (the header of version 17 has the size of the structure block; version 16 is taken as the same layout without that field).
// Not here: phandle references followed for you (a `u32` of a property is the number; look the node up with `d.phandle(n)` which gives the value of the property "phandle"), the overlays, writing a tree.
#import <stdlib>

struct FdtDoc {
    bool ok;
    String error;
    i64 version;
    i64 totalsize;
    i64 boot_cpu;
    String blob;
    i64[] nparent;
    String[] nname;
    String[] npath;
    i64[] nfirst;              // the first property of the node in pnode / pname / pval
    i64[] ncount;
    i64[] pnode;
    String[] pname;
    String[] pval;
    i64[] rsv_addr;
    i64[] rsv_size;
    bool made;

    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.error.free(); self.blob.free();
        for i = 0 < self.nname.len; i++ { self.nname[i].free(); self.npath[i].free(); }
        for i = 0 < self.pname.len; i++ { self.pname[i].free(); self.pval[i].free(); }
        self.nparent.free(); self.nname.free(); self.npath.free(); self.nfirst.free(); self.ncount.free(); self.pnode.free(); self.pname.free(); self.pval.free(); self.rsv_addr.free(); self.rsv_size.free();
    }
    bool fail(self, String why) { if self.ok { self.ok = false; self.error = why + ""; } return false; }
    i64 be32(self, i64 at) {
        if at < 0 || at + 4 > self.blob.len { return 0 - 1; }
        return ((self.blob[at] & 255) << 24) | ((self.blob[at + 1] & 255) << 16) | ((self.blob[at + 2] & 255) << 8) | (self.blob[at + 3] & 255);
    }
    // ---- the tree
    i64 node_count(self) { return self.nname.len; }
    String node_name(self, i64 n) { return self.nname[n] + ""; }
    String path(self, i64 n) { return self.npath[n] + ""; }
    i64 parent(self, i64 n) { return self.nparent[n]; }
    i64 child_count(self, i64 n) { i64 k = 0; for i = 0 < self.nparent.len; i++ { if self.nparent[i] == n { k += 1; } } return k; }
    i64 child(self, i64 n, i64 i) { i64 k = 0; for c = 0 < self.nparent.len; c++ { if self.nparent[c] == n { if k == i { return c; } k += 1; } } return 0 - 1; }
    // a node by path: every part matches the name of a child exactly, or the name without its @unit when the part has no @
    i64 find(self, String path) {
        if path == "/" { return 0; }
        if path.len == 0 || path[0] != '/' { return 0 - 1; }
        String[] parts = path.slice(1, path.len).split("/");
        i64 cur = 0;
        for k = 0 < parts.len; k++ {
            i64 found = 0 - 1;
            for c = 0 < self.nparent.len; c++ {
                if self.nparent[c] != cur { continue; }
                String nm = self.nname[c] + "";
                if nm == parts[k] { found = c; break; }
                i64 at = nm.find("@");
                if at >= 0 && found < 0 && parts[k].find("@") < 0 {
                    String base = nm.slice(0, at);
                    if base == parts[k] { found = c; }
                }
            }
            if found < 0 { parts.free(); return 0 - 1; }
            cur = found;
        }
        parts.free();
        return cur;
    }
    i64 prop_index(self, i64 n, String name) { for i = 0 < self.ncount[n]; i++ { if self.pname[self.nfirst[n] + i] == name { return self.nfirst[n] + i; } } return 0 - 1; }
    bool has(self, i64 n, String name) { return self.prop_index(n, name) >= 0; }
    String prop(self, i64 n, String name) { i64 p = self.prop_index(n, name); if p < 0 { return ""; } return self.pval[p] + ""; }
    i64 prop_count(self, i64 n) { return self.ncount[n]; }
    String prop_name(self, i64 n, i64 i) { return self.pname[self.nfirst[n] + i] + ""; }
    // the cell number `i` (4 bytes, big endian) of a property, or -1 when it is not there
    i64 u32(self, i64 n, String name, i64 i) {
        i64 p = self.prop_index(n, name);
        if p < 0 { return 0 - 1; }
        String v = self.pval[p] + "";
        if i < 0 || i * 4 + 4 > v.len { return 0 - 1; }
        return ((v[i * 4] & 255) << 24) | ((v[i * 4 + 1] & 255) << 16) | ((v[i * 4 + 2] & 255) << 8) | (v[i * 4 + 3] & 255);
    }
    // two cells as one 64-bit number starting at cell `i`, -1 (all bits set) when missing
    i64 u64(self, i64 n, String name, i64 i) { i64 hi = self.u32(n, name, i); i64 lo = self.u32(n, name, i + 1); if hi < 0 || lo < 0 { return 0 - 1; } return (hi << 32) | lo; }
    String text(self, i64 n, String name) {
        String v = self.prop(n, name);
        for i = 0 < v.len; i++ { if v[i] == '\x00' { return v.slice(0, i); } }
        return v;
    }
    // the strings of a property made of 0-ended strings (compatible, clock-names ...)
    i64 string_count(self, i64 n, String name) { String v = self.prop(n, name); i64 c = 0; for i = 0 < v.len; i++ { if v[i] == '\x00' { c += 1; } } return c; }
    String string_at(self, i64 n, String name, i64 idx) {
        String v = self.prop(n, name);
        i64 k = 0;
        String cur = "";
        for i = 0 < v.len; i++ {
            if v[i] == '\x00' { if k == idx { return cur; } k += 1; cur = ""; } else { cur.push(v[i]); }
        }
        return "";
    }
    bool compatible(self, i64 n, String want) { i64 c = self.string_count(n, "compatible"); for i = 0 < c; i++ { if self.string_at(n, "compatible", i) == want { return true; } } return false; }
    i64 phandle(self, i64 n) { return self.u32(n, "phandle", 0); }
    // cells of a reg entry: i * (ac + sc) is its first cell
    i64 cell_value(self, i64 n, i64 first, i64 cells) {
        if cells == 1 { return self.u32(n, "reg", first); }
        return self.u64(n, "reg", first);
    }
    i64 reg_addr(self, i64 n, i64 i, i64 ac, i64 sc) { return self.cell_value(n, i * (ac + sc), ac); }
    i64 reg_size(self, i64 n, i64 i, i64 ac, i64 sc) { if sc == 0 { return 0; } return self.cell_value(n, i * (ac + sc) + ac, sc); }
    i64 reserve_count(self) { return self.rsv_addr.len; }
    i64 reserve_addr(self, i64 i) { return self.rsv_addr[i]; }
    i64 reserve_size(self, i64 i) { return self.rsv_size[i]; }

    // ---- the parser
    String cstr_at(self, i64 at, i64 limit) {
        String o = "";
        i64 i = at;
        while i < limit && i < self.blob.len && self.blob[i] != '\x00' { o.push(self.blob[i]); i += 1; }
        return o;
    }
    bool parse_struct(self, i64 off, i64 size, i64 stroff, i64 strsize) {
        i64 p = off;
        i64 end = off + size;
        i64 cur = 0 - 1;
        i64 depth = 0;
        while p + 4 <= end {
            i64 tok = self.be32(p);
            p += 4;
            if tok == 1 {
                String name = self.cstr_at(p, end);
                i64 nl = name.len + 1;
                if p + nl > end { return self.fail("a node name runs past the structure block"); }
                p += (nl + 3) / 4 * 4;
                String path = "/";
                if cur >= 0 {
                    String pp = self.npath[cur] + "";
                    if pp == "/" { path = "/" + name; } else { path = pp + "/" + name; }
                } else if name.len > 0 { return self.fail("the root node has a name"); }
                if cur < 0 && self.nname.len > 0 { return self.fail("a second root node"); }
                self.nparent.push(cur); self.nname.push(name + ""); self.npath.push(path + ""); self.nfirst.push(self.pname.len); self.ncount.push(0);
                cur = self.nname.len - 1;
                depth += 1;
                if depth > 64 { return self.fail("nesting deeper than 64"); }
            } else if tok == 2 {
                if cur < 0 { return self.fail("an end of node with no node"); }
                cur = self.nparent[cur];
                depth -= 1;
            } else if tok == 3 {
                if cur < 0 || p + 8 > end { return self.fail("a property outside a node, or cut short"); }
                if self.nname.len - 1 != cur { return self.fail("a property after a subnode"); }
                i64 len = self.be32(p);
                i64 noff = self.be32(p + 4);
                p += 8;
                if len < 0 || p + len > end { return self.fail("a property value runs past the structure block"); }
                if noff < 0 || noff >= strsize { return self.fail("a property name outside the strings block"); }
                String pn = self.cstr_at(stroff + noff, stroff + strsize);
                self.pnode.push(cur); self.pname.push(pn + ""); self.pval.push(self.blob.slice(p, p + len));
                self.ncount[cur] += 1;
                p += (len + 3) / 4 * 4;
            } else if tok == 4 {
            } else if tok == 9 {
                if depth != 0 { return self.fail("the tree ends inside a node"); }
                if self.nname.len == 0 { return self.fail("no root node"); }
                return true;
            } else { return self.fail("an unknown token " + stg(tok)); }
        }
        return self.fail("the structure block has no end token");
    }
    bool run(self) {
        if self.blob.len < 40 { return self.fail("the blob is shorter than the header"); }
        if self.be32(0) != 3490578157 { return self.fail("the magic number 0xd00dfeed is not there"); }
        self.totalsize = self.be32(4);
        i64 off_struct = self.be32(8);
        i64 off_str = self.be32(12);
        i64 off_rsv = self.be32(16);
        self.version = self.be32(20);
        i64 last_comp = self.be32(24);
        self.boot_cpu = self.be32(28);
        i64 size_str = self.be32(32);
        i64 size_struct = self.be32(36);
        if self.totalsize > self.blob.len || self.totalsize < 40 { return self.fail("the total size is larger than the blob"); }
        if self.version < 16 || last_comp > 17 { return self.fail("version " + stg(self.version) + " is not supported (16 and 17 are)"); }
        if self.version == 16 { size_struct = self.totalsize - off_struct; if off_str > off_struct { size_struct = off_str - off_struct; } }
        if off_struct < 0 || size_struct < 0 || off_struct + size_struct > self.totalsize || off_struct % 4 != 0 { return self.fail("the structure block is outside the blob"); }
        if off_str < 0 || size_str < 0 || off_str + size_str > self.totalsize { return self.fail("the strings block is outside the blob"); }
        if off_rsv < 0 || off_rsv % 8 != 0 || off_rsv + 16 > self.totalsize { return self.fail("the reservation block is outside the blob"); }
        i64 p = off_rsv;
        while true {
            if p + 16 > self.totalsize { return self.fail("the reservation list has no end"); }
            i64 a = (self.be32(p) << 32) | self.be32(p + 4);
            i64 s = (self.be32(p + 8) << 32) | self.be32(p + 12);
            p += 16;
            if a == 0 && s == 0 { break; }
            self.rsv_addr.push(a); self.rsv_size.push(s);
            if self.rsv_addr.len > 1024 { return self.fail("more than 1024 reservations"); }
        }
        return self.parse_struct(off_struct, size_struct, off_str, size_str);
    }
}

struct Fdt {
    static FdtDoc parse(String blob) {
        FdtDoc d;
        d.ok = true; d.error = ""; d.version = 0; d.totalsize = 0; d.boot_cpu = 0; d.blob = blob + ""; d.made = true;
        d.nparent = arr(16); d.nname = arr(16); d.npath = arr(16); d.nfirst = arr(16); d.ncount = arr(16); d.pnode = arr(16); d.pname = arr(16); d.pval = arr(16); d.rsv_addr = arr(4); d.rsv_size = arr(4);
        d.run();
        return d;
    }
}
