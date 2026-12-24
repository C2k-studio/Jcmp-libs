// bigint 0.2.0 -- whole numbers of any length (0 and up): add, subtract, multiply, divide by a small number.   #import <bigint>   (license: MPL-2.0)
//   using Bigint;   // the short form: then write the calls without Bigint::   (the full form Bigint::name(...) always works)
//   using BigInt;   // the short form: then write the calls without BigInt::   (the full form BigInt::name(...) always works)
//   BigInt a = BigInt::parse("123456789012345678901234567890");
//   BigInt b = BigInt::from(42);
//   BigInt c = a.add(@b);   BigInt d = a.mul(@b);   BigInt e = a.sub(@b);          // sub: b must not be larger than a (then the answer is 0)
//   i64 rest = 0;  BigInt q = a.div_small(7, @rest);                            // divide by 1 .. 1000000000
//   a.compare(@b)  (-1, 0, 1)    a.text()    a.digits()    a.is_zero()
// Kept as groups of 9 digits, lowest first. 0.2.0: a BigInt frees itself at the end of its block (it moves when passed by value: the calls that only read take a pointer, so write a.add(@b)).
#import <stdlib>

struct BigInt {
    i64[] part;

    void free(self) { self.part.free(); }

    static BigInt zero() {
        BigInt n;
        n.part = arr(4);
        return n;
    }
    static BigInt from(i64 v) {
        BigInt n = BigInt::zero();
        i64 x = v;
        if x < 0 { x = 0; }
        while x > 0 { n.part.push(x % 1000000000); x = x / 1000000000; }
        return n;
    }
    // digits only; other characters are passed over (so "1,000,000" is fine)
    static BigInt parse(String s) {
        BigInt n = BigInt::zero();
        i64 cur = 0;
        i64 mul = 1;
        i64 i = s.len - 1;
        while i >= 0 {
            char c = s[i];
            if c >= '0' && c <= '9' {
                cur += (c - '0') * mul;
                mul = mul * 10;
                if mul == 1000000000 { n.part.push(cur); cur = 0; mul = 1; }
            }
            i -= 1;
        }
        if cur > 0 { n.part.push(cur); }
        n.trim();
        return n;
    }
    void trim(self) { while self.part.len > 0 && self.part[self.part.len - 1] == 0 { self.part.pop(); } }
    bool is_zero(self) { return self.part.len == 0; }
    i64 compare(self, BigInt^ o) {
        if self.part.len != o^.part.len { if self.part.len < o^.part.len { return 0 - 1; } return 1; }
        i64 i = self.part.len - 1;
        while i >= 0 {
            if self.part[i] != o^.part[i] { if self.part[i] < o^.part[i] { return 0 - 1; } return 1; }
            i -= 1;
        }
        return 0;
    }
    BigInt add(self, BigInt^ o) {
        BigInt r = BigInt::zero();
        i64 carry = 0;
        i64 n = self.part.len;
        if o^.part.len > n { n = o^.part.len; }
        for i = 0 < n; i++ {
            i64 s = carry;
            if i < self.part.len { s += self.part[i]; }
            if i < o^.part.len { s += o^.part[i]; }
            r.part.push(s % 1000000000);
            carry = s / 1000000000;
        }
        if carry > 0 { r.part.push(carry); }
        return r;
    }
    BigInt sub(self, BigInt^ o) {
        BigInt r = BigInt::zero();
        if self.compare(o) < 0 { return r; }
        i64 borrow = 0;
        for i = 0 < self.part.len; i++ {
            i64 s = self.part[i] - borrow;
            if i < o^.part.len { s -= o^.part[i]; }
            borrow = 0;
            if s < 0 { s += 1000000000; borrow = 1; }
            r.part.push(s);
        }
        r.trim();
        return r;
    }
    BigInt mul(self, BigInt^ o) {
        BigInt r = BigInt::zero();
        if self.is_zero() || o^.is_zero() { return r; }
        for i = 0 < self.part.len + o^.part.len; i++ { r.part.push(0); }
        for i = 0 < self.part.len; i++ {
            i64 carry = 0;
            i64 a = self.part[i];
            for j = 0 < o^.part.len; j++ {
                i64 s = r.part[i + j] + a * o^.part[j] + carry;
                r.part[i + j] = s % 1000000000;
                carry = s / 1000000000;
            }
            i64 k = i + o^.part.len;
            while carry > 0 {
                i64 s = r.part[k] + carry;
                r.part[k] = s % 1000000000;
                carry = s / 1000000000;
                k += 1;
            }
        }
        r.trim();
        return r;
    }
    BigInt div_small(self, i64 d, i64^ rest) {
        BigInt r = BigInt::zero();
        rest[0] = 0;
        if d < 1 || d > 1000000000 { return r; }
        for i = 0 < self.part.len; i++ { r.part.push(0); }
        i64 i = self.part.len - 1;
        i64 rem = 0;
        while i >= 0 {
            i64 cur = rem * 1000000000 + self.part[i];
            r.part[i] = cur / d;
            rem = cur % d;
            i -= 1;
        }
        r.trim();
        rest[0] = rem;
        return r;
    }
    String text(self) {
        if self.part.len == 0 { return "0"; }
        String out = stg(self.part[self.part.len - 1]);
        i64 i = self.part.len - 2;
        while i >= 0 {
            String g = stg(self.part[i]);
            out += "0".repeat(9 - g.len) + g;
            i -= 1;
        }
        return out;
    }
    i64 digits(self) { String t = self.text(); return t.len; }
}
