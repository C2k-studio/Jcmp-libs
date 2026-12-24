// kdf 0.1.1 -- passwords to keys: PBKDF2 (RFC 8018) with HMAC-SHA-256 / 384 / 512.   #import <kdf>   (license: MPL-2.0)
//   needs: a jexcmp of 2026-12-21 or newer (the library `crypto` of the compiler gives HMAC)
//   using Kdf;                                              // the short form: pbkdf2_hex(256, "password", "salt", 1, 16)
//   Kdf::pbkdf2_hex(256, "password", "salt", 1, 16)         // "120fb6cffcf8b32c43e7225256c4f837"  (HMAC-SHA-256, 1 round, 16 bytes)
//   String key = Kdf::pbkdf2(256, "password", "salt", 100000, 32);   // 32 bytes of key (a String that holds bytes)
//   Kdf::pbkdf2_hex(100, "a", "b", 1, 16)                    // ""  (a wrong argument gives an empty String)
//   alg is 256, 384 or 512 (the hash of the HMAC). More iterations make a guess slower: 600000 with SHA-256 is the figure of OWASP (2023) for a password.
//   A wrong argument (iterations < 1, a length < 1 or more than 1,000,000 bytes, an alg that is not 256, 384 or 512) gives an empty String.
//   HKDF (RFC 5869) is in the library `crypto` of the compiler (Crypto::hkdf_extract, Crypto::hkdf_expand); scrypt and Argon2 are not here yet.
#import <stdlib>

struct Kdf {
    // PBKDF2: the key of dklen bytes
    static String pbkdf2(i64 alg, String password, String salt, i64 iterations, i64 dklen) {
        String empty = "";
        if alg != 256 && alg != 384 && alg != 512 { return empty; }
        if iterations < 1 || dklen < 1 || dklen > 1000000 { return empty; }
        i64 hs = Crypto::hash_size(alg);
        i64 blocks = (dklen + hs - 1) / hs;
        char^ pw = password.c();
        i64 pl = password.len;
        char^ msg = (char^)Mem::alloc(salt.len + 4 + 1);
        char^ sp = salt.c();
        for i = 0 < salt.len; i++ { msg[i] = sp[i]; }
        String r = "";
        char u[64];
        char t[64];
        char v[64];
        for b = 1 < blocks + 1; b++ {
            msg[salt.len] = (char)((b >> 24) & 255);
            msg[salt.len + 1] = (char)((b >> 16) & 255);
            msg[salt.len + 2] = (char)((b >> 8) & 255);
            msg[salt.len + 3] = (char)(b & 255);
            Crypto::hmac(alg, pw, pl, msg, salt.len + 4, (char^)@u);            // U1
            for i = 0 < hs; i++ { t[i] = u[i]; }
            for it = 1 < iterations; it++ {
                Crypto::hmac(alg, pw, pl, (char^)@u, hs, (char^)@v);            // Uj = HMAC(password, Uj-1)
                for i = 0 < hs; i++ { u[i] = v[i]; t[i] = (char)(t[i] xor v[i]); }
            }
            i64 take = hs;
            if r.len + take > dklen { take = dklen - r.len; }
            for i = 0 < take; i++ { r.push(t[i]); }
        }
        Mem::free((void^)msg);
        return r;
    }
    // the same, as hex text
    static String pbkdf2_hex(i64 alg, String password, String salt, i64 iterations, i64 dklen) {
        String k = Kdf::pbkdf2(alg, password, salt, iterations, dklen);
        return Crypto::hex(k.c(), k.len);
    }
}
