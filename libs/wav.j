// wav 0.2.0 -- read and write WAV sound files.   #import <wav>   (license: MPL-2.0)
//   using Wav;   // the short form: then write the calls without Wav::   (the full form Wav::name(...) always works)
// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// A sound: rate (frames per second), ch (1 or 2 channels), n (frames), s (the samples one after the other: frame 0 channel 0, frame 0 channel 1, ...)
// as numbers from -1.0 to 1.0. Reads 8, 16, 24 and 32 bit whole numbers and 32 / 64 bit floating point, 1 or 2 channels (more are refused).
// Writes 16 bit whole numbers.
// 0.2.0: a Wav frees its samples at the end of its block, so it moves when passed by value: wav_encode and wav_peak take a Wav^ (wav_encode(@w)).

struct Wav {
    i64 rate;
    i64 ch;
    i64 n;
    double[] s;
    void free(self) { self.s.free(); }
}

i64 wav_u16(String d, i64 at) { return (d[at] & 255) | ((d[at + 1] & 255) << 8); }
i64 wav_u32(String d, i64 at) { return (d[at] & 255) | ((d[at + 1] & 255) << 8) | ((d[at + 2] & 255) << 16) | ((d[at + 3] & 255) << 24); }

// the sound in the bytes of a file; the error text is "" when it worked
String wav_decode(String d, Wav^ out) {
    if d.len < 44 || d[0] != 'R' || d[1] != 'I' || d[2] != 'F' || d[3] != 'F' || d[8] != 'W' || d[9] != 'A' || d[10] != 'V' || d[11] != 'E' { return "this is not a WAV file"; }
    i64 at = 12;
    i64 fmt = 0;
    i64 ch = 0;
    i64 rate = 0;
    i64 bits = 0;
    i64 data_at = 0 - 1;
    i64 data_len = 0;
    while at + 8 <= d.len {
        i64 len = wav_u32(d, at + 4);
        if d[at] == 'f' && d[at + 1] == 'm' && d[at + 2] == 't' && d[at + 3] == ' ' && at + 8 + 16 <= d.len {
            fmt = wav_u16(d, at + 8);
            ch = wav_u16(d, at + 10);
            rate = wav_u32(d, at + 12);
            bits = wav_u16(d, at + 22);
            if fmt == 65534 && len >= 26 { fmt = wav_u16(d, at + 32); }                    // WAVE_FORMAT_EXTENSIBLE: the real format is in the sub format
        } else if d[at] == 'd' && d[at + 1] == 'a' && d[at + 2] == 't' && d[at + 3] == 'a' {
            data_at = at + 8;
            data_len = len;
            if data_at + data_len > d.len { data_len = d.len - data_at; }                   // a file that was cut, or a stream with a wrong length
            break;
        }
        at = at + 8 + len + (len & 1);
    }
    if data_at < 0 { return "no sound data in this WAV file"; }
    if ch < 1 || ch > 2 { return "only mono and stereo WAV files are read (this one has " + stg(ch) + " channels)"; }
    if rate < 1000 || rate > 400000 { return "a strange sample rate " + stg(rate); }
    bool is_float = fmt == 3;
    if fmt != 1 && fmt != 3 { return "this WAV file is not plain PCM (format " + stg(fmt) + "): a compressed WAV is not read"; }
    if is_float && bits != 32 && bits != 64 { return "a float WAV needs 32 or 64 bits"; }
    if !is_float && bits != 8 && bits != 16 && bits != 24 && bits != 32 { return "unusual sample size: " + stg(bits) + " bits"; }
    i64 bytes = bits / 8;
    i64 count = data_len / bytes;
    count = count - count % ch;
    Wav w;
    w.rate = rate;
    w.ch = ch;
    w.n = count / ch;
    w.s = arr(count + 1);
    i64 p = data_at;
    for k = 0 < count; k++ {
        double v = 0.0;
        if is_float {
            if bits == 32 {
                i64 u = wav_u32(d, p);
                i64 sign = (u >> 31) & 1;
                i64 ex = (u >> 23) & 255;
                i64 man = u & 8388607;
                if ex == 0 { v = (double)man * Math::pow(2.0, 0.0 - 149.0); }
                else if ex < 255 { v = (1.0 + (double)man / 8388608.0) * Math::pow(2.0, (double)(ex - 127)); }
                if sign == 1 { v = 0.0 - v; }
            } else {
                i64 lo = wav_u32(d, p);
                i64 hi = wav_u32(d, p + 4);
                i64 ex = (hi >> 20) & 2047;
                i64 man = ((hi & 1048575) << 32) | lo;                              // the 52 bits of the fraction
                if ex == 0 { v = (double)man * Math::pow(2.0, 0.0 - 1074.0); }
                else if ex < 2047 { v = (1.0 + (double)man / 4503599627370496.0) * Math::pow(2.0, (double)(ex - 1023)); }
                if ((hi >> 31) & 1) == 1 { v = 0.0 - v; }
            }
        } else if bits == 8 { v = ((double)(d[p] & 255) - 128.0) / 128.0; }
        else if bits == 16 {
            i64 u = wav_u16(d, p);
            if u >= 32768 { u = u - 65536; }
            v = (double)u / 32768.0;
        } else if bits == 24 {
            i64 u = (d[p] & 255) | ((d[p + 1] & 255) << 8) | ((d[p + 2] & 255) << 16);
            if u >= 8388608 { u = u - 16777216; }
            v = (double)u / 8388608.0;
        } else {
            i64 u = wav_u32(d, p);
            if u >= 2147483648 { u = u - 4294967296; }
            v = (double)u / 2147483648.0;
        }
        w.s.push(v);
        p += bytes;
    }
    out[0] = w;
    return "";
}

String wav_load(String path, Wav^ out) {
    Result<String, Error> r = Fs::read_bytes(path);
    if r.is_err() { return "cannot read " + path; }
    String d = r.take();
    return wav_decode(d, out);
}

void wav_put16(String o, i64 v) { o.push((char)(v & 255)); o.push((char)((v >> 8) & 255)); }
void wav_put32(String o, i64 v) { wav_put16(o, v & 65535); wav_put16(o, (v >> 16) & 65535); }

// the bytes of a 16 bit WAV file (a sample outside -1..1 is cut)
String wav_encode(Wav^ w) {
    i64 count = w^.n * w^.ch;
    String o = "";
    o.append("RIFF");
    wav_put32(o, 36 + count * 2);
    o.append("WAVEfmt ");
    wav_put32(o, 16);
    wav_put16(o, 1);
    wav_put16(o, w^.ch);
    wav_put32(o, w^.rate);
    wav_put32(o, w^.rate * w^.ch * 2);
    wav_put16(o, w^.ch * 2);
    wav_put16(o, 16);
    o.append("data");
    wav_put32(o, count * 2);
    for k = 0 < count; k++ {
        double v = w^.s[k];
        if v > 1.0 { v = 1.0; }
        if v < 0.0 - 1.0 { v = 0.0 - 1.0; }
        i64 q = (i64)Math::floor(v * 32767.0 + 0.5);
        wav_put16(o, q & 65535);
    }
    return o;
}

// the largest sample, 0.0 to 1.0 or more
double wav_peak(Wav^ w) {
    double m = 0.0;
    for k = 0 < (w^.n * w^.ch); k++ {
        double v = w^.s[k];
        if v < 0.0 { v = 0.0 - v; }
        if v > m { m = v; }
    }
    return m;
}

// "1.5" as a double; -1.0 when it is not a number of this kind (digits, one dot)
double wav_number(String t) {
    if t.len == 0 || t.len > 12 { return 0.0 - 1.0; }
    double whole = 0.0;
    double scale = 1.0;
    bool dot = false;
    for k = 0 < t.len; k++ {
        char c = t[k];
        if c == '.' && !dot { dot = true; continue; }
        if c < '0' || c > '9' { return 0.0 - 1.0; }
        if !dot { whole = whole * 10.0 + (double)(c - '0'); }
        else { scale = scale / 10.0; whole = whole + (double)(c - '0') * scale; }
    }
    return whole;
}
