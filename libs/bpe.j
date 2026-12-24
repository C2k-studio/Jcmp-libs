// bpe 0.1.0 -- a tokenizer that learns its words from a text: byte pair encoding (bytes 0..255, then each merge makes a new number), to feed a language model.   #import <bpe>   (license: MPL-2.0)
//   using Bpe;   // the short form: then write the calls without Bpe::   (the full form Bpe::name(...) always works)
//   Bpe t = Bpe::train(text, 300);                   // learn at most 300 merges from a text: the numbers 0..255 are the bytes, 256.. the merged pieces (fewer when no pair is left that occurs twice)
//   i64[] ids = t.encode("hello world");              // the text as numbers (the merges are applied in the order they were learned)
//   String back = t.decode(ids);                      // the text again: decode(encode(s)) is s, for any bytes
//   t.vocab_size();   t.piece(300);                   // 256 + the merges / the bytes of a number
//   String saved = t.save();   Bpe u = Bpe::load(saved, @ok);      // the merges as text, one pair of numbers on each line
// Each round counts every pair of neighbours in the whole text (overlaps counted: "aaa" has the pair aa twice), takes the pair that occurs most (the smallest pair on a tie: the same text always gives the
// same merges), and writes it as a new number everywhere, left to right. The text is not cut into words first, so a piece may span a space. Cost: rounds * length of the text.
#import <stdlib>

struct Bpe {
    i64[] left;                      // merge i makes the number 256 + i from left[i] and right[i]
    i64[] right;

    void free(self) { self.left.free(); self.right.free(); }

    static Bpe empty() {
        Bpe t;
        t.left = arr(8);
        t.right = arr(8);
        return t;
    }

    // the numbers of a text before any merge: its bytes
    static i64[] bytes_of(String text) {
        i64[] s = arr(text.len + 1);
        for i = 0 < text.len; i++ { s.push(text[i] & 255); }
        return s;
    }

    // learns at most `merges` merges from the text
    static Bpe train(String text, i64 merges) {
        Bpe t = Bpe::empty();
        i64[] seq = Bpe::bytes_of(text);
        i64 round = 0;
        while round < merges && seq.len >= 2 {
            Map<i64, i64> at;                        // pair -> its place in pk / pc
            i64[] pk = arr(64);
            i64[] pc = arr(64);
            for i = 0 < seq.len - 1; i++ {
                i64 key = seq[i] * 1048576 + seq[i + 1];
                if at.has(key) { pc[at.get(key)] += 1; }
                else { at.put(key, pk.len); pk.push(key); pc.push(1); }
            }
            i64 best = 0 - 1;
            for q = 0 < pk.len; q++ {
                if best < 0 || pc[q] > pc[best] || (pc[q] == pc[best] && pk[q] < pk[best]) { best = q; }
            }
            if best < 0 || pc[best] < 2 { pk.free(); pc.free(); at.free(); break; }
            i64 a = pk[best] / 1048576;
            i64 b = pk[best] % 1048576;
            t.left.push(a);
            t.right.push(b);
            i64[] next = Bpe::merge_pair(seq, a, b, 256 + round);
            seq.free();
            seq = next;
            pk.free();
            pc.free();
            at.free();
            round += 1;
        }
        seq.free();
        return t;
    }

    // every a b (left to right, not overlapping) written as `to`
    static i64[] merge_pair(i64[] seq, i64 a, i64 b, i64 to) {
        i64[] out = arr(seq.len + 1);
        i64 i = 0;
        while i < seq.len {
            if i + 1 < seq.len && seq[i] == a && seq[i + 1] == b { out.push(to); i += 2; }
            else { out.push(seq[i]); i += 1; }
        }
        return out;
    }

    i64 vocab_size(self) { return 256 + self.left.len; }

    i64[] encode(self, String text) {
        i64[] seq = Bpe::bytes_of(text);
        for m = 0 < self.left.len; m++ {
            i64[] next = Bpe::merge_pair(seq, self.left[m], self.right[m], 256 + m);
            seq.free();
            seq = next;
        }
        return seq;
    }

    // the bytes of a number: a byte for 0..255, the two halves for a merge; "" for a number that does not exist
    String piece(self, i64 id) {
        if id < 0 || id >= self.vocab_size() { return ""; }
        if id < 256 { String one = ""; one.push((char)id); return one; }
        return self.piece(self.left[id - 256]) + self.piece(self.right[id - 256]);
    }

    String decode(self, i64[] ids) {
        String out = "";
        for i = 0 < ids.len; i++ { out = out + self.piece(ids[i]); }
        return out;
    }

    // the merges as text: one "left right" line each
    String save(self) {
        String s = "";
        for m = 0 < self.left.len; m++ { s = s + stg(self.left[m]) + " " + stg(self.right[m]) + "\n"; }
        return s;
    }

    // ok is false when a line is not two numbers or a number is not a byte or an earlier merge
    static Bpe load(String text, bool^ ok) {
        Bpe t = Bpe::empty();
        ok[0] = true;
        String[] lines = text.split("\n");
        for i = 0 < lines.len; i++ {
            String line = lines[i].trim();
            if line.len == 0 { continue; }
            String[] f = line.split(" ");
            if f.len != 2 { ok[0] = false; return t; }
            if !Bpe::digits(f[0]) || !Bpe::digits(f[1]) || f[0].len > 7 || f[1].len > 7 { ok[0] = false; return t; }
            i64 a = f[0].to_int();
            i64 b = f[1].to_int();
            i64 known = 256 + t.left.len;
            if a >= known || b >= known { ok[0] = false; return t; }
            t.left.push(a);
            t.right.push(b);
        }
        return t;
    }

    static bool digits(String s) {
        if s.len == 0 { return false; }
        for i = 0 < s.len; i++ { if s[i] < '0' || s[i] > '9' { return false; } }
        return true;
    }
}
