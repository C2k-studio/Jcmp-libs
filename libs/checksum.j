// checksum 0.1.0 -- the checksums that files and protocols use: CRC-32, CRC-32C, CRC-16 (CCITT-FALSE and MODBUS), Adler-32, Fletcher-16.   #import <checksum>   (license: MPL-2.0)
//   using Checksum;   // the short form: then write the calls without Checksum::   (the full form Checksum::name(...) always works)
//   i64 c = Checksum::crc32("123456789");              // 3421780262 (0xCBF43926, the check value of the standard; the same as zlib.crc32 and the crc of a PNG / ZIP / gzip file)
//   i64 part = Checksum::crc32_update(0, "1234");   part = Checksum::crc32_update(part, "56789");     // in pieces: start with 0, the result of each piece goes into the next
//   Checksum::crc32c(s)   Checksum::crc16(s) (CCITT-FALSE, start 0xFFFF)   Checksum::crc16_modbus(s)   Checksum::adler32(s)   Checksum::fletcher16(s)
//   String h = Checksum::hex(c, 8);                    // "cbf43926": a number as lower-case hex, padded with zeros to 8 digits
// Every result is a whole number that is not negative (CRC-32: 0 .. 4294967295). The text is read as bytes (a Thai letter is 3 bytes). An empty text gives the start value: crc32 0, adler32 1, crc16 65535.
// Bit by bit, no table: about 8 steps for each byte (fine for config files and packets; for gigabytes use a table version).
#import <stdlib>

struct Checksum {
    // the reflected CRC-32 of a polynomial (3988292384 is 0xEDB88320, the one of zlib / PNG / ZIP; 2197175160 is 0x82F63B78, CRC-32C of iSCSI / ext4)
    static i64 crc32_poly(i64 start, String s, i64 poly) {
        i64 c = start xor 4294967295;
        for i = 0 < s.len; i++ {
            c = c xor (s[i] & 255);
            for k = 0 < 8; k++ {
                if (c & 1) == 1 { c = (c >> 1) xor poly; } else { c = c >> 1; }
            }
        }
        return c xor 4294967295;
    }
    // continue a CRC-32 over the next piece (start with 0)
    static i64 crc32_update(i64 crc, String s) { return Checksum::crc32_poly(crc, s, 3988292384); }
    static i64 crc32(String s) { return Checksum::crc32_poly(0, s, 3988292384); }
    static i64 crc32c(String s) { return Checksum::crc32_poly(0, s, 2197175160); }

    // CRC-16/CCITT-FALSE: polynomial 0x1021, start 0xFFFF, not reflected
    static i64 crc16(String s) {
        i64 c = 65535;
        for i = 0 < s.len; i++ {
            c = c xor ((s[i] & 255) << 8);
            for k = 0 < 8; k++ {
                if (c & 32768) != 0 { c = ((c << 1) xor 4129) & 65535; } else { c = (c << 1) & 65535; }
            }
        }
        return c;
    }
    // CRC-16/MODBUS: reflected polynomial 0xA001, start 0xFFFF
    static i64 crc16_modbus(String s) {
        i64 c = 65535;
        for i = 0 < s.len; i++ {
            c = c xor (s[i] & 255);
            for k = 0 < 8; k++ {
                if (c & 1) == 1 { c = (c >> 1) xor 40961; } else { c = c >> 1; }
            }
        }
        return c;
    }
    static i64 adler32(String s) {
        i64 a = 1;
        i64 b = 0;
        for i = 0 < s.len; i++ {
            a = (a + (s[i] & 255)) % 65521;
            b = (b + a) % 65521;
        }
        return b * 65536 + a;
    }
    static i64 fletcher16(String s) {
        i64 a = 0;
        i64 b = 0;
        for i = 0 < s.len; i++ {
            a = (a + (s[i] & 255)) % 255;
            b = (b + a) % 255;
        }
        return b * 256 + a;
    }
    // lower-case hex of a number that is not negative, at least `width` digits
    static String hex(i64 n, i64 width) {
        String o = "";
        i64 v = n;
        if v < 0 { v = 0; }
        while v > 0 {
            i64 d = v & 15;
            String l = "";
            if d < 10 { l.push((char)(48 + d)); } else { l.push((char)(87 + d)); }
            o = l + o;
            v = v >> 4;
        }
        while o.len < width { o = "0" + o; }
        if o.len == 0 { o = "0"; }
        return o;
    }
}
