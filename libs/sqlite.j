// sqlite 0.1.0 -- a reader of SQLite 3 database files, written in Jex from the file format (not a binding: no libsqlite3 is needed). Stage 1 of the port: open a file, list the tables, read their rows.   #import <sqlite>   (license: MPL-2.0)
//   using Sqlite;   // the short form: then write the calls without Sqlite::   (the full form Sqlite::name(...) always works)
//   SqliteDb db = Sqlite::open(Fs::read_bytes("app.db").take());     // the bytes of the file; db.ok false: db.error says why (not a database, cut short, a page outside the file, a feature that is not read yet)
//   for i = 0 < db.tbl_name.len; i++ { db.tbl_name[i] db.tbl_root[i] db.tbl_type[i] ("table" "index" "view" "trigger") db.tbl_sql[i] }       // the schema (the table sqlite_master)
//   SqliteRows r = db.rows("people");                                  // every row of a table; r.ncols, r.count(), r.rowid[i], and for row i column j:  r.kind(i, j) 0 NULL, 1 integer, 2 real, 3 text, 4 blob;  r.int(i, j)  r.real(i, j)  r.text(i, j)  r.blob(i, j)
//   db.columns("people")                                                // the column names from the CREATE TABLE text, as a list; the column that is INTEGER PRIMARY KEY has the rowid in it
//   db.page_size  db.pages  db.encoding (1 UTF-8, 2 UTF-16le, 3 UTF-16be)  db.user_version  db.free_pages
// Texts are given as UTF-8 whatever the encoding of the file. A table that is WITHOUT ROWID is listed in the schema but its rows are not read yet (db.rows gives an error), nor are files in WAL mode with an unmerged -wal file.
// Safe by default: every page number, cell and size is checked against the size of the file; a damaged file gives ok false or an error, never a crash; a depth of the tree over 32 or a loop of pages is refused. The library reads only: nothing is written.
#import <stdlib>
#import <utf8>

struct SqliteRows {
    i64 ncols;
    i64[] rowid;
    i64[] k;                   // the kind of each value, row after row: 0 NULL, 1 integer, 2 real, 3 text, 4 blob
    i64[] iv;                  // the integer, or the bits of the real
    String[] sv;               // the text or the blob (as bytes)
    String error;
    bool made;

    void free(self) { if !self.made { return; } self.made = false; self.rowid.free(); self.k.free(); self.iv.free(); for i = 0 < self.sv.len; i++ { self.sv[i].free(); } self.sv.free(); self.error.free(); }
    i64 count(self) { return self.rowid.len; }
    i64 kind(self, i64 row, i64 col) { if row < 0 || row >= self.rowid.len || col < 0 || col >= self.ncols { return 0; } return self.k[row * self.ncols + col]; }
    i64 int(self, i64 row, i64 col) { if self.kind(row, col) != 1 { return 0; } return self.iv[row * self.ncols + col]; }
    double real(self, i64 row, i64 col) {
        i64 kd = self.kind(row, col);
        if kd == 2 { return Math::from_bits(self.iv[row * self.ncols + col]); }
        if kd == 1 { return (double)self.iv[row * self.ncols + col]; }
        return 0.0;
    }
    String text(self, i64 row, i64 col) { i64 kd = self.kind(row, col); if kd != 3 && kd != 4 { return ""; } return self.sv[row * self.ncols + col] + ""; }
    String blob(self, i64 row, i64 col) { return self.text(row, col); }
}

struct SqliteDb {
    bool ok;
    String error;
    String data;
    i64 page_size;
    i64 usable;                // page size minus the reserved bytes at the end of each page
    i64 pages;
    i64 encoding;
    i64 user_version;
    i64 free_pages;
    String[] tbl_type;
    String[] tbl_name;
    String[] tbl_tbl;
    i64[] tbl_root;
    String[] tbl_sql;
    bool made;

    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.error.free(); self.data.free();
        for i = 0 < self.tbl_name.len; i++ { self.tbl_type[i].free(); self.tbl_name[i].free(); self.tbl_tbl[i].free(); self.tbl_sql[i].free(); }
        self.tbl_type.free(); self.tbl_name.free(); self.tbl_tbl.free(); self.tbl_root.free(); self.tbl_sql.free();
    }
    bool fail(self, String why) { self.ok = false; self.error = why + ""; return false; }

    i64 u8(self, i64 at) { return self.data[at] & 255; }
    i64 u16(self, i64 at) { return ((self.data[at] & 255) << 8) | (self.data[at + 1] & 255); }
    i64 u32(self, i64 at) { return ((self.data[at] & 255) << 24) | ((self.data[at + 1] & 255) << 16) | ((self.data[at + 2] & 255) << 8) | (self.data[at + 3] & 255); }
    // a varint at `at`: the value; len[0] gets its length (1 to 9). 9 bytes use all 8 bits of the last byte.
    i64 varint(self, i64 at, i64^ len) {
        i64 v = 0;
        for i = 0 < 8; i++ {
            if at + i >= self.data.len { len[0] = 0; return 0; }
            i64 b = self.data[at + i] & 255;
            v = (v << 7) | (b & 127);
            if b < 128 { len[0] = i + 1; return v; }
        }
        if at + 8 >= self.data.len { len[0] = 0; return 0; }
        v = (v << 8) | (self.data[at + 8] & 255);
        len[0] = 9;
        return v;
    }
    i64 page_at(self, i64 n) { return (n - 1) * self.page_size; }

    // the texts of the file as UTF-8
    String to_text(self, String raw) {
        if self.encoding == 1 { return raw + ""; }
        String o = "";
        i64 i = 0;
        while i + 1 < raw.len {
            i64 u = 0;
            if self.encoding == 2 { u = (raw[i] & 255) | ((raw[i + 1] & 255) << 8); } else { u = ((raw[i] & 255) << 8) | (raw[i + 1] & 255); }
            i += 2;
            if u >= 55296 && u < 56320 && i + 1 < raw.len {
                i64 lo = 0;
                if self.encoding == 2 { lo = (raw[i] & 255) | ((raw[i + 1] & 255) << 8); } else { lo = ((raw[i] & 255) << 8) | (raw[i + 1] & 255); }
                i += 2;
                u = 65536 + ((u - 55296) << 10) + (lo - 56320);
            }
            o.append(Utf8::encode(u));
        }
        return o;
    }

    // the whole payload of a cell (local part and overflow pages) of a table leaf or an index page: `local` bytes are at `at`, `total` is the payload size
    String payload(self, i64 at, i64 total, i64 local) {
        if at + local > self.data.len || local < 0 { return ""; }
        String p = self.data.slice(at, at + local);
        if local >= total { return p; }
        i64 next = self.u32(at + local);
        i64 left = total - local;
        i64 guard = 0;
        while left > 0 && next > 0 && guard < 1000000 {
            if next > self.pages || at < 0 { return ""; }
            i64 po = self.page_at(next);
            if po + self.page_size > self.data.len { return ""; }
            i64 take = self.usable - 4;
            if take > left { take = left; }
            p.append(self.data.slice(po + 4, po + 4 + take));
            left -= take;
            next = self.u32(po);
            guard += 1;
        }
        if left > 0 { return ""; }
        return p;
    }

    // one record into the row arrays: `ncols` values (missing ones are NULL, extra ones are dropped)
    bool add_record(self, SqliteRows^ r, i64 rowid, String rec, i64 alias) {
        i64 hl = 0;
        i64 hsize = 0;
        {
            // header size
            i64 v = 0;
            i64 i = 0;
            bool got = false;
            while i < rec.len && i < 9 { i64 b = rec[i] & 255; v = (v << 7) | (b & 127); i += 1; if b < 128 { got = true; break; } }
            if !got { return false; }
            hsize = v;
            hl = i;
        }
        if hsize > rec.len || hsize < hl { return false; }
        i64 pos = hl;
        i64 vpos = hsize;
        i64 col = 0;
        i64 base = r^.k.len;
        for c = 0 < r^.ncols; c++ { r^.k.push(0); r^.iv.push(0); r^.sv.push(""); }
        while pos < hsize {
            i64 st = 0;
            i64 n = 0;
            while pos < hsize && n < 9 { i64 b = rec[pos] & 255; pos += 1; n += 1; st = (st << 7) | (b & 127); if b < 128 { break; } }
            i64 size = 0;
            if st == 1 { size = 1; } else if st == 2 { size = 2; } else if st == 3 { size = 3; } else if st == 4 { size = 4; } else if st == 5 { size = 6; } else if st == 6 || st == 7 { size = 8; }
            else if st >= 12 && st % 2 == 0 { size = (st - 12) / 2; } else if st >= 13 { size = (st - 13) / 2; }
            if vpos + size > rec.len { return false; }
            if col < r^.ncols {
                i64 at = base + col;
                if st == 0 { }
                else if st >= 1 && st <= 6 {
                    i64 v = 0;
                    if (rec[vpos] & 128) != 0 { v = 0 - 1; }
                    for q = 0 < size; q++ { v = (v << 8) | (rec[vpos + q] & 255); }
                    r^.k[at] = 1; r^.iv[at] = v;
                }
                else if st == 7 { i64 v = 0; for q = 0 < 8; q++ { v = (v << 8) | (rec[vpos + q] & 255); } r^.k[at] = 2; r^.iv[at] = v; }
                else if st == 8 { r^.k[at] = 1; r^.iv[at] = 0; }
                else if st == 9 { r^.k[at] = 1; r^.iv[at] = 1; }
                else if st >= 12 && st % 2 == 0 { r^.k[at] = 4; r^.sv[at] = rec.slice(vpos, vpos + size); }
                else if st >= 13 { r^.k[at] = 3; r^.sv[at] = self.to_text(rec.slice(vpos, vpos + size)); }
                else { return false; }
            }
            vpos += size;
            col += 1;
        }
        if alias >= 0 && alias < r^.ncols && r^.k[base + alias] == 0 { r^.k[base + alias] = 1; r^.iv[base + alias] = rowid; }
        r^.rowid.push(rowid);
        return true;
    }

    // walks a table B-tree from `page`, adding the rows in the order of the rowid
    bool walk(self, i64 page, SqliteRows^ r, i64 alias, i64 depth) {
        if depth > 32 { r^.error = "the tree is deeper than 32 levels"; return false; }
        if page < 1 || page > self.pages { r^.error = "a page number outside the file"; return false; }
        i64 po = self.page_at(page);
        if po + self.page_size > self.data.len { r^.error = "a page is cut short"; return false; }
        i64 hb = po;
        if page == 1 { hb = po + 100; }
        i64 kind = self.u8(hb);
        i64 ncell = self.u16(hb + 3);
        if kind == 5 {
            i64 cp = hb + 12;
            if cp + ncell * 2 > po + self.page_size { r^.error = "a cell pointer array outside its page"; return false; }
            for i = 0 < ncell; i++ {
                i64 cell = po + self.u16(cp + i * 2);
                if cell < po || cell + 4 > po + self.page_size { r^.error = "a cell outside its page"; return false; }
                if !self.walk(self.u32(cell), r, alias, depth + 1) { return false; }
            }
            return self.walk(self.u32(hb + 8), r, alias, depth + 1);
        }
        if kind != 13 { r^.error = "a page of the kind " + stg(kind) + " in a table tree"; return false; }
        i64 cp = hb + 8;
        if cp + ncell * 2 > po + self.page_size { r^.error = "a cell pointer array outside its page"; return false; }
        i64 maxlocal = self.usable - 35;
        i64 minlocal = ((self.usable - 12) * 32 / 255) - 23;
        for i = 0 < ncell; i++ {
            i64 cell = po + self.u16(cp + i * 2);
            if cell < po || cell + 2 > po + self.page_size { r^.error = "a cell outside its page"; return false; }
            i64 l1 = 0;
            i64 total = self.varint(cell, @l1);
            i64 l2 = 0;
            i64 rowid = self.varint(cell + l1, @l2);
            if l1 == 0 || l2 == 0 || total < 0 || total > 1073741824 { r^.error = "a damaged cell"; return false; }
            i64 at = cell + l1 + l2;
            i64 local = total;
            if total > maxlocal {
                local = minlocal + ((total - minlocal) % (self.usable - 4));
                if local > maxlocal { local = minlocal; }
            }
            if at + local > po + self.page_size { r^.error = "a cell runs out of its page"; return false; }
            String rec = self.payload(at, total, local);
            if rec.len != total { r^.error = "an overflow chain is damaged"; return false; }
            if !self.add_record(r, rowid, rec, alias) { r^.error = "a damaged record"; return false; }
        }
        return true;
    }

    // the column names of a table from its CREATE TABLE text; alias[0] gets the place of the INTEGER PRIMARY KEY column (-1 none); without_rowid[0] 1 for WITHOUT ROWID
    String[] columns_of(self, String sql, i64^ alias, i64^ without_rowid) { String[] aff = arr(1); String[] out = self.columns_aff(sql, alias, without_rowid, aff); aff.free(); return out; }
    // the same, and in `aff` the declared type of each column (the words after the name up to a constraint), upper case
    String[] columns_aff(self, String sql, i64^ alias, i64^ without_rowid, String[] aff) {
        String[] out = arr(8);
        alias[0] = 0 - 1;
        without_rowid[0] = 0;
        String up = sql.upper();
        if up.find("WITHOUT ROWID") >= 0 { without_rowid[0] = 1; }
        i64 open = sql.find("(");
        if open < 0 { return out; }
        i64 depth = 0;
        i64 start = open + 1;
        bool q1 = false;
        bool q2 = false;
        bool q3 = false;
        i64 i = open + 1;
        String[] items = arr(8);
        while i < sql.len {
            char c = sql[i];
            if q1 { if c == '\'' { q1 = false; } }
            else if q2 { if c == '"' { q2 = false; } }
            else if q3 { if c == ']' { q3 = false; } }
            else if c == '\'' { q1 = true; }
            else if c == '"' { q2 = true; }
            else if c == '[' { q3 = true; }
            else if c == '(' { depth += 1; }
            else if c == ')' { if depth == 0 { items.push(sql.slice(start, i) + ""); break; } depth -= 1; }
            else if c == ',' && depth == 0 { items.push(sql.slice(start, i) + ""); start = i + 1; }
            i += 1;
        }
        for k = 0 < items.len; k++ {
            String it = items[k].trim();
            String iu = it.upper();
            if iu.starts_with("PRIMARY ") || iu.starts_with("UNIQUE") || iu.starts_with("CHECK") || iu.starts_with("FOREIGN ") || iu.starts_with("CONSTRAINT ") { continue; }
            String name = "";
            if it.len > 0 && (it[0] == '"' || it[0] == '`' || it[0] == '[') {
                char endc = it[0];
                if endc == '[' { endc = ']'; }
                i64 e = 1;
                while e < it.len && it[e] != endc { e += 1; }
                name = it.slice(1, e);
            } else {
                i64 e = 0;
                while e < it.len && it[e] != ' ' && it[e] != '\t' && it[e] != '\n' && it[e] != '(' { e += 1; }
                name = it.slice(0, e);
            }
            if name.len == 0 { continue; }
            String after = "";
            i64 skip = name.len;
            if it[0] == '"' || it[0] == '`' || it[0] == '[' { skip += 2; }
            if skip < it.len { after = " " + it.slice(skip, it.len).trim().upper(); }
            i64 cut = after.len;
            String[] stops = arr(10);
            stops.push(" PRIMARY"); stops.push(" NOT "); stops.push(" NULL"); stops.push(" UNIQUE"); stops.push(" DEFAULT"); stops.push(" CHECK"); stops.push(" REFERENCES"); stops.push(" COLLATE"); stops.push(" GENERATED"); stops.push(" CONSTRAINT");
            for q = 0 < stops.len; q++ { i64 f = after.find(stops[q]); if f >= 0 && f < cut { cut = f; } }
            stops.free();
            String ty = after.slice(0, cut).trim();
            aff.push(ty + "");
            if (iu.find("INTEGER PRIMARY KEY") >= 0 && iu.find("PRIMARY KEY DESC") < 0) || (iu.find(" INTEGER") >= 0 && iu.find("PRIMARY KEY") >= 0 && iu.find("DESC") < 0 && iu.find("AUTOINCREMENT") >= 0) { if alias[0] < 0 { alias[0] = out.len; } }
            out.push(name + "");
        }
        // PRIMARY KEY(x) as a table constraint on a column declared exactly INTEGER is the rowid alias too
        for k = 0 < items.len; k++ {
            String it = items[k].trim();
            String iu = it.upper();
            if !iu.starts_with("PRIMARY KEY") { continue; }
            i64 o = it.find("(");
            i64 cl = it.find(")");
            if o < 0 || cl < o { continue; }
            String inner = it.slice(o + 1, cl).trim();
            if inner.find(",") >= 0 { continue; }
            if inner.len > 0 && (inner[0] == '"' || inner[0] == '`' || inner[0] == '[') { inner = inner.slice(1, inner.len - 1); }
            String want = inner.lower();
            for c = 0 < out.len; c++ { String cn = out[c].lower(); if cn == want && c < aff.len && aff[c] == "INTEGER" && alias[0] < 0 { alias[0] = c; } }
        }
        items.free();
        return out;
    }
    // true for a column whose declared type gives the REAL affinity (the rules of SQLite 3.1: INT first, then CHAR / CLOB / TEXT, then BLOB or nothing, then REAL / FLOA / DOUB)
    static bool is_real_affinity(String ty) {
        if ty.find("INT") >= 0 || ty.find("CHAR") >= 0 || ty.find("CLOB") >= 0 || ty.find("TEXT") >= 0 || ty.find("BLOB") >= 0 || ty.len == 0 { return false; }
        return ty.find("REAL") >= 0 || ty.find("FLOA") >= 0 || ty.find("DOUB") >= 0;
    }
    i64 find_table(self, String name) {
        String want = name.lower();
        for i = 0 < self.tbl_name.len; i++ { String n = self.tbl_name[i].lower(); if self.tbl_type[i] == "table" && n == want { return i; } }
        return 0 - 1;
    }
    String[] columns(self, String table) {
        String[] none = arr(1);
        i64 t = self.find_table(table);
        if t < 0 { return none; }
        i64 al = 0;
        i64 wr = 0;
        none.free();
        return self.columns_of(self.tbl_sql[t] + "", @al, @wr);
    }
    // every row of a table
    SqliteRows rows(self, String table) {
        SqliteRows r;
        r.rowid = arr(16); r.k = arr(16); r.iv = arr(16); r.sv = arr(16); r.error = ""; r.ncols = 0; r.made = true;
        if !self.ok { r.error = self.error + ""; return r; }
        i64 t = self.find_table(table);
        if t < 0 { r.error = "there is no table " + table; return r; }
        i64 al = 0;
        i64 wr = 0;
        String[] aff = arr(8);
        String[] cols = self.columns_aff(self.tbl_sql[t] + "", @al, @wr, aff);
        r.ncols = cols.len;
        cols.free();
        if wr == 1 { r.error = "a WITHOUT ROWID table is not read yet"; aff.free(); return r; }
        self.walk(self.tbl_root[t], @r, al, 0);
        // a REAL column keeps a whole number as an integer in the file (to save room) and gives it back as a real
        for c = 0 < r.ncols; c++ {
            bool isreal = false;
            if c < aff.len { String ty = aff[c] + ""; isreal = SqliteDb::is_real_affinity(ty); }
            if isreal {
                for row = 0 < r.rowid.len; row++ {
                    i64 at = row * r.ncols + c;
                    if r.k[at] == 1 { double d = (double)r.iv[at]; r.iv[at] = Math::to_bits(d); r.k[at] = 2; }
                }
            }
        }
        for i = 0 < aff.len; i++ { aff[i].free(); }
        aff.free();
        return r;
    }
}

struct Sqlite {
    static SqliteDb blank() {
        SqliteDb d;
        d.ok = false; d.error = ""; d.data = ""; d.page_size = 0; d.usable = 0; d.pages = 0; d.encoding = 1; d.user_version = 0; d.free_pages = 0;
        d.tbl_type = arr(8); d.tbl_name = arr(8); d.tbl_tbl = arr(8); d.tbl_root = arr(8); d.tbl_sql = arr(8); d.made = true;
        return d;
    }
    static SqliteDb open(String bytes) {
        SqliteDb d = Sqlite::blank();
        if bytes.len < 100 || !bytes.starts_with("SQLite format 3") || bytes[15] != 0 { d.error = "not an SQLite 3 database"; return d; }
        d.data = bytes + "";
        i64 ps = d.u16(16);
        if ps == 1 { ps = 65536; }
        if ps < 512 || ps > 65536 || (ps & (ps - 1)) != 0 { d.error = "a page size that is not allowed: " + stg(ps); return d; }
        d.page_size = ps;
        d.usable = ps - d.u8(20);
        if d.usable < 480 { d.error = "too many reserved bytes in a page"; return d; }
        if d.u8(18) == 2 || d.u8(19) == 2 { d.error = "the file is in WAL mode: merge its -wal file first (PRAGMA wal_checkpoint) before it is read"; }
        d.pages = d.u32(28);
        if d.pages == 0 || d.u32(24) != d.u32(92) { d.pages = bytes.len / ps; }
        if d.pages * ps > bytes.len { d.pages = bytes.len / ps; }
        d.encoding = d.u32(56);
        if d.encoding < 1 || d.encoding > 3 { if d.encoding == 0 { d.encoding = 1; } else { d.error = "the text encoding is not known"; return d; } }
        d.free_pages = d.u32(36);
        d.user_version = d.u32(60);
        if d.user_version >= 2147483648 { d.user_version -= 4294967296; }
        d.ok = true;
        SqliteRows r;
        r.rowid = arr(16); r.k = arr(16); r.iv = arr(16); r.sv = arr(16); r.error = ""; r.ncols = 5; r.made = true;
        if !d.walk(1, @r, 0 - 1, 0) { d.ok = false; d.error = "the schema cannot be read: " + r.error; r.free(); return d; }
        for i = 0 < r.count(); i++ {
            d.tbl_type.push(r.text(i, 0));
            d.tbl_name.push(r.text(i, 1));
            d.tbl_tbl.push(r.text(i, 2));
            d.tbl_root.push(r.int(i, 3));
            d.tbl_sql.push(r.text(i, 4));
        }
        r.free();
        return d;
    }
}
