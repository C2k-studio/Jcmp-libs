// kvstore 0.1.0 -- a small key-value store in one file (an append-only log).   #import <kvstore>   (license: MPL-2.0)
//   needs: the jexcmp of jex-x86.tgz (2026-12-08) or newer
//   Kv kv = Kv::open("data.kv");                 // made if it does not exist; check kv.ok
//   kv.put("name", "jex");                       // false if refused or not written
//   Option<String> v = kv.get("name");           // v.is_some(), v.or("")
//   kv.remove("name");                           // true if the key was there and the removal was written
//   String[] k = kv.keys();                      // sorted
//   kv.compact();                                // keeps only the live records
//   kv.close();                                  // also done at the end of the block
//   Limits: a key is 1..1024 bytes without a zero byte; a value is 0..1048576 bytes (any byte); at most 100000 keys;
//   the file is at most 64 MiB and is held whole in memory. One Kv per file at a time (there is no lock).
//   compact and the repair at open write path + ".tmp" and rename it over path. There is no fsync: safe when the
//   program dies, not promised when the power fails.
//   File: "JKVSTOR1", then records: key length, value length (0xFFFFFFFF = removed), CRC of these 8 bytes,
//   CRC of key and value (4 bytes each, low byte first), the key, the value.
#import <stdlib>

#define KVSTORE_MAX_KEY 1024
#define KVSTORE_MAX_VALUE 1048576
#define KVSTORE_MAX_KEYS 100000
#define KVSTORE_MAX_FILE 67108864
#define KVSTORE_REMOVED 4294967295

i64 kvstore_table[256];
bool kvstore_table_ready = false;

// CRC-32 (the one of zip) of the bytes from .. to-1
i64 kvstore_crc(String s, i64 from, i64 to) {
    if !kvstore_table_ready {
        for n = 0 < 256; n++ {
            i64 c = n;
            for k = 0 < 8; k++ {
                if (c & 1) != 0 { c = 3988292384 xor (c >> 1); }
                else { c = c >> 1; }
            }
            kvstore_table[n] = c;
        }
        kvstore_table_ready = true;
    }
    i64 crc = 4294967295;
    for i = from < to; i++ {
        i64 b = s[i] & 255;
        crc = kvstore_table[(crc xor b) & 255] xor (crc >> 8);
    }
    return crc xor 4294967295;
}
void kvstore_put32(String s, i64 v) {
    for i = 0 < 4; i++ { s.push((char)((v >> (i * 8)) & 255)); }
}
i64 kvstore_get32(String s, i64 at) {
    i64 v = 0;
    for i = 0 < 4; i++ { v = v | ((s[at + i] & 255) << (i * 8)); }
    return v;
}
bool kvstore_key_good(String key) {
    if key.len == 0 || key.len > KVSTORE_MAX_KEY { return false; }
    for i = 0 < key.len; i++ { if key[i] == 0 { return false; } }
    return true;
}
String kvstore_magic() { return "JKVSTOR1"; }

struct Kv {
    bool ok;                      // false: not opened (or closed)
    String path;
    String data;                  // the good bytes of the file
    Map<String, i64> index;       // key -> where its newest record begins
    i64 damaged;                  // records skipped at open: bad checksum
    i64 dropped;                  // bytes of a half-written end cut off at open
    bool dirty;                   // the file may differ from data: rewrite before the next append

    static Kv open(String path) {
        Kv kv;
        kv.ok = false;
        kv.path = path + "";
        kv.data = "";
        kv.damaged = 0;
        kv.dropped = 0;
        kv.dirty = false;
        kv.ok = kv.load();
        return kv;
    }
    // used by open
    bool load(self) {
        String magic = kvstore_magic();
        if !Fs::exists(self.path) {
            self.data.append(magic);
            return self.rewrite();
        }
        Result<i64, Error> size = Fs::size(self.path);
        if size.is_err() || size.or(0) > KVSTORE_MAX_FILE { return false; }
        Result<String, Error> read = Fs::read_bytes(self.path);
        switch read {
            Result::Ok(bytes): { self.data.append(bytes); }
            Result::Err(e): { return false; }
        }
        // a file that is not ours is left as it is
        for i = 0 < magic.len; i++ {
            if i < self.data.len && self.data[i] != magic[i] { return false; }
        }
        if self.data.len < magic.len {
            self.data.clear();
            self.data.append(magic);
            return self.rewrite();
        }
        i64 at = magic.len;
        while at < self.data.len {
            i64 left = self.data.len - at;
            if left < 16 { break; }
            i64 klen = kvstore_get32(self.data, at);
            i64 vlen = kvstore_get32(self.data, at + 4);
            if kvstore_crc(self.data, at, at + 8) != kvstore_get32(self.data, at + 8) {
                // zeros to the end: a torn write. Anything else: refuse, and keep the file for a person to look at
                for i = at < self.data.len; i++ { if self.data[i] != 0 { return false; } }
                break;
            }
            i64 body = klen;
            if vlen != KVSTORE_REMOVED { body += vlen; }
            if klen < 1 || klen > KVSTORE_MAX_KEY || body > KVSTORE_MAX_KEY + KVSTORE_MAX_VALUE { return false; }
            if left < 16 + body { break; }
            i64 end = at + 16 + body;
            if kvstore_crc(self.data, at + 16, end) != kvstore_get32(self.data, at + 12) {
                // the last record: half written. An earlier one: skip only this one
                if end == self.data.len { break; }
                self.damaged += 1;
            } else {
                String key = self.data.slice(at + 16, at + 16 + klen);
                if vlen == KVSTORE_REMOVED { self.index.remove(key); }
                else { self.index.put(key, at); }
            }
            at = end;
        }
        if at < self.data.len {
            self.dropped = self.data.len - at;
            while self.data.len > at { self.data.pop(); }
            return self.rewrite();
        }
        return true;
    }
    // write data to path + ".tmp", then rename it over path
    bool rewrite(self) {
        String tmp = self.path + ".tmp";
        Result<i64, Error> w = Fs::write_bytes(tmp, self.data);
        if w.is_err() { return false; }
        Result<i64, Error> r = Fs::rename(tmp, self.path);
        if r.is_err() { return false; }
        self.dirty = false;
        return true;
    }
    // add one record to the file and to data
    bool add(self, String key, String value, bool removed) {
        i64 vlen = value.len;
        i64 vfield = vlen;
        if removed {
            vlen = 0;
            vfield = KVSTORE_REMOVED;
        }
        if self.data.len + 16 + key.len + vlen > KVSTORE_MAX_FILE { return false; }
        if self.dirty {
            if !self.rewrite() { return false; }
        }
        String body = "";
        for i = 0 < key.len; i++ { body.push(key[i]); }
        for i = 0 < vlen; i++ { body.push(value[i]); }
        String rec = "";
        kvstore_put32(rec, key.len);
        kvstore_put32(rec, vfield);
        kvstore_put32(rec, kvstore_crc(rec, 0, 8));
        kvstore_put32(rec, kvstore_crc(body, 0, body.len));
        for i = 0 < body.len; i++ { rec.push(body[i]); }
        Result<i64, Error> w = Fs::append_text(self.path, rec);
        if w.is_err() {
            self.dirty = true;
            return false;
        }
        for i = 0 < rec.len; i++ { self.data.push(rec[i]); }
        return true;
    }
    bool put(self, String key, String value) {
        if !self.ok || !kvstore_key_good(key) || value.len > KVSTORE_MAX_VALUE { return false; }
        if !self.index.has(key) && self.index.len >= KVSTORE_MAX_KEYS { return false; }
        i64 at = self.data.len;
        if !self.add(key, value, false) { return false; }
        self.index.put(key, at);
        return true;
    }
    Option<String> get(self, String key) {
        if !self.ok || !self.index.has(key) { return Option<String>::None; }
        i64 at = self.index.get(key);
        i64 klen = kvstore_get32(self.data, at);
        i64 vlen = kvstore_get32(self.data, at + 4);
        String value = self.data.slice(at + 16 + klen, at + 16 + klen + vlen);
        return Option<String>::Some(value);
    }
    bool has(self, String key) {
        return self.ok && self.index.has(key);
    }
    bool remove(self, String key) {
        if !self.ok || !self.index.has(key) { return false; }
        if !self.add(key, "", true) { return false; }
        self.index.remove(key);
        return true;
    }
    i64 count(self) { return self.index.len; }
    // the size of the log in bytes
    i64 size(self) { return self.data.len; }
    String[] keys(self) {
        String[] k = self.index.keys_list();
        k.sort();
        return k;
    }
    bool compact(self) {
        if !self.ok { return false; }
        String[] k = self.keys();
        String fresh = kvstore_magic();
        i64[] place = arr(k.len + 1);
        for i = 0 < k.len; i++ {
            i64 at = self.index.get(k[i]);
            i64 n = 16 + kvstore_get32(self.data, at) + kvstore_get32(self.data, at + 4);
            place.push(fresh.len);
            for j = at < at + n; j++ { fresh.push(self.data[j]); }
        }
        String tmp = self.path + ".tmp";
        Result<i64, Error> w = Fs::write_bytes(tmp, fresh);
        if w.is_err() { return false; }
        Result<i64, Error> r = Fs::rename(tmp, self.path);
        if r.is_err() { return false; }
        self.data.clear();
        for i = 0 < fresh.len; i++ { self.data.push(fresh[i]); }
        for i = 0 < k.len; i++ { self.index.put(k[i], place[i]); }
        self.dirty = false;
        return true;
    }
    void close(self) {
        self.ok = false;
        self.path.free();
        self.data.free();
        self.index.free();
    }
    void free(self) { self.close(); }
}
