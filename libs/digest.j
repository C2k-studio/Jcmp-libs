// digest 0.1.0 -- MD5 and SHA-1 (old hashes: for file checks, ETags, git object names, the WebSocket handshake; NOT for passwords or secrets).   #import <digest>   (license: MPL-2.0)
//   String h = Md5::hex("abc");     // 900150983cd24fb0d6963f7d28e17f72
//   String s = Sha1::hex("abc");    // a9993e364706816aba3e25717850c26c9cd0d89d
//   Both take the bytes of a String (binary text works too). For new work use Sha256 (stdlib).
#import <stdlib>

struct Md5 {
    static i64 rotl(i64 x, i64 n) { return ((x << n) | (x >> (32 - n))) & 4294967295; }

    static String hex(String msg) {
        i64[] k = arr(64);
        i64[] r = arr(64);
        String rs = "7 12 17 22 7 12 17 22 7 12 17 22 7 12 17 22 5 9 14 20 5 9 14 20 5 9 14 20 5 9 14 20 4 11 16 23 4 11 16 23 4 11 16 23 4 11 16 23 6 10 15 21 6 10 15 21 6 10 15 21 6 10 15 21";
        String[] rp = rs.split(" ");
        for i = 0 < 64; i++ {
            r.push(rp[i].to_int());
            double v = Math::abs(Math::sin((double)(i + 1))) * 4294967296.0;
            k.push((i64)Math::floor(v));
        }
        i64 a0 = 1732584193;
        i64 b0 = 4023233417;
        i64 c0 = 2562383102;
        i64 d0 = 271733878;
        i64 len = msg.len;
        String m = msg + "";
        m.push((char)128);
        while m.len % 64 != 56 { m.push((char)0); }
        i64 bits = len * 8;
        for i = 0 < 8; i++ { m.push((char)((bits >> (8 * i)) & 255)); }
        for off = 0 < m.len / 64; off++ {
            i64[] w = arr(16);
            for i = 0 < 16; i++ {
                i64 p = off * 64 + i * 4;
                w.push(((i64)m[p] & 255) | (((i64)m[p + 1] & 255) << 8) | (((i64)m[p + 2] & 255) << 16) | (((i64)m[p + 3] & 255) << 24));
            }
            i64 a = a0; i64 b = b0; i64 c = c0; i64 d = d0;
            for i = 0 < 64; i++ {
                i64 f = 0;
                i64 g = 0;
                if i < 16 { f = (b & c) | ((b xor 4294967295) & d); g = i; }
                else if i < 32 { f = (d & b) | ((d xor 4294967295) & c); g = (5 * i + 1) % 16; }
                else if i < 48 { f = b xor c xor d; g = (3 * i + 5) % 16; }
                else { f = c xor (b | (d xor 4294967295)); g = (7 * i) % 16; }
                f = (f + a + k[i] + w[g]) & 4294967295;
                a = d; d = c; c = b;
                b = (b + Md5::rotl(f, r[i])) & 4294967295;
            }
            a0 = (a0 + a) & 4294967295; b0 = (b0 + b) & 4294967295; c0 = (c0 + c) & 4294967295; d0 = (d0 + d) & 4294967295;
        }
        String out = "";
        i64[] parts = arr(4);
        parts.push(a0); parts.push(b0); parts.push(c0); parts.push(d0);
        for q = 0 < 4; q++ { for i = 0 < 4; i++ { out = out + Fmt::pad_left(Fmt::hex((parts[q] >> (8 * i)) & 255), 2, '0'); } }
        return out;
    }
}

struct Sha1 {
    static i64 rotl(i64 x, i64 n) { return ((x << n) | (x >> (32 - n))) & 4294967295; }

    static String hex(String msg) {
        i64 h0 = 1732584193;
        i64 h1 = 4023233417;
        i64 h2 = 2562383102;
        i64 h3 = 271733878;
        i64 h4 = 3285377520;
        i64 len = msg.len;
        String m = msg + "";
        m.push((char)128);
        while m.len % 64 != 56 { m.push((char)0); }
        i64 bits = len * 8;
        for i = 0 < 8; i++ { m.push((char)((bits >> (8 * (7 - i))) & 255)); }
        for off = 0 < m.len / 64; off++ {
            i64[] w = arr(80);
            for i = 0 < 16; i++ {
                i64 p = off * 64 + i * 4;
                w.push((((i64)m[p] & 255) << 24) | (((i64)m[p + 1] & 255) << 16) | (((i64)m[p + 2] & 255) << 8) | ((i64)m[p + 3] & 255));
            }
            for i = 16 < 80; i++ { i64 x = w[i - 3] xor w[i - 8]; x = x xor w[i - 14]; x = x xor w[i - 16]; w.push(Sha1::rotl(x, 1)); }
            i64 a = h0; i64 b = h1; i64 c = h2; i64 d = h3; i64 e = h4;
            for i = 0 < 80; i++ {
                i64 f = 0;
                i64 k = 0;
                if i < 20 { f = (b & c) | ((b xor 4294967295) & d); k = 1518500249; }
                else if i < 40 { f = b xor c xor d; k = 1859775393; }
                else if i < 60 { f = (b & c) | (b & d) | (c & d); k = 2400959708; }
                else { f = b xor c xor d; k = 3395469782; }
                i64 t = (Sha1::rotl(a, 5) + f + e + k + w[i]) & 4294967295;
                e = d; d = c; c = Sha1::rotl(b, 30); b = a; a = t;
            }
            h0 = (h0 + a) & 4294967295; h1 = (h1 + b) & 4294967295; h2 = (h2 + c) & 4294967295; h3 = (h3 + d) & 4294967295; h4 = (h4 + e) & 4294967295;
        }
        String out = "";
        i64[] parts = arr(5);
        parts.push(h0); parts.push(h1); parts.push(h2); parts.push(h3); parts.push(h4);
        for q = 0 < 5; q++ { out = out + Fmt::pad_left(Fmt::hex(parts[q]), 8, '0'); }
        return out;
    }
}
