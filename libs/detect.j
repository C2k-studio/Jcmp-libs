// detect 0.1.1 -- motion, a colour and edges in a picture of plain pixels (0xRRGGBB, row by row).   #import <detect>   (license: MPL-2.0)
//   using Detect;   // the short form: then write the calls without Detect::   (the full form Detect::name(...) always works)
//   needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
//   Found m = Detect::motion(a, b, w, h, 30);          // changed: a channel differs by MORE than threshold
//   Found c = Detect::blob(pix, w, h, 255, 0, 0, 40);  // near: every channel differs by at most tolerance
//   i64[] e = Detect::edges(pix, w, h);                // Sobel |gx| + |gy| of the grey, cut at 255; the border is 0
//   Found: found, count, the box x0 y0 x1 y1 (inclusive) and cx cy (the mean place, rounded down). Nothing found: all 0.
//   The picture must have w * h places; a shorter one finds nothing (edges gives zeros). Cost: motion and blob look once at each pixel, edges at 9 places for each pixel.
#import <stdlib>

struct Found {
    bool found;
    i64 count;
    i64 x0;
    i64 y0;
    i64 x1;
    i64 y1;
    i64 cx;
    i64 cy;
}

i64 detect_far(i64 a, i64 b, i64 shift) {
    i64 d = ((a >> shift) & 255) - ((b >> shift) & 255);
    if d < 0 { return 0 - d; }
    return d;
}

struct Detect {
    // mode 0: a against b (motion); mode 1: a against one colour (blob)
    static Found scan(i64[] a, i64[] b, i64 w, i64 h, i64 colour, i64 limit, i64 mode) {
        Found f;
        f.found = false;
        f.count = 0; f.x0 = 0; f.y0 = 0; f.x1 = 0; f.y1 = 0; f.cx = 0; f.cy = 0;
        if a.len < w * h || (mode == 0 && b.len < w * h) { return f; }
        i64 sx = 0;
        i64 sy = 0;
        for y = 0 < h; y++ {
            for x = 0 < w; x++ {
                i64 other = colour;
                if mode == 0 { other = b[y * w + x]; }
                i64 p = a[y * w + x];
                i64 most = detect_far(p, other, 16);
                i64 g = detect_far(p, other, 8);
                i64 bl = detect_far(p, other, 0);
                if g > most { most = g; }
                if bl > most { most = bl; }
                bool hit = most <= limit;
                if mode == 0 { hit = most > limit; }
                if !hit { continue; }
                if f.count == 0 { f.x0 = x; f.x1 = x; f.y0 = y; f.y1 = y; }
                if x < f.x0 { f.x0 = x; }
                if x > f.x1 { f.x1 = x; }
                f.y1 = y;
                f.count += 1;
                sx += x;
                sy += y;
            }
        }
        if f.count > 0 { f.found = true; f.cx = sx / f.count; f.cy = sy / f.count; }
        return f;
    }
    static Found motion(i64[] a, i64[] b, i64 w, i64 h, i64 threshold) {
        return Detect::scan(a, b, w, h, 0, threshold, 0);
    }
    static Found blob(i64[] pix, i64 w, i64 h, i64 r, i64 g, i64 b, i64 tolerance) {
        return Detect::scan(pix, pix, w, h, (r << 16) | (g << 8) | b, tolerance, 1);
    }
    static i64 grey(i64 p) { return (((p >> 16) & 255) + ((p >> 8) & 255) + (p & 255)) / 3; }
    static i64[] edges(i64[] pix, i64 w, i64 h) {
        i64[] out = arr(w * h + 1);
        for i = 0 < w * h; i++ { out.push(0); }
        if pix.len < w * h { return out; }
        for y = 1 < h - 1; y++ {
            for x = 1 < w - 1; x++ {
                i64 at = y * w + x;
                i64 nw = Detect::grey(pix[at - w - 1]);
                i64 n = Detect::grey(pix[at - w]);
                i64 ne = Detect::grey(pix[at - w + 1]);
                i64 west = Detect::grey(pix[at - 1]);
                i64 east = Detect::grey(pix[at + 1]);
                i64 sw = Detect::grey(pix[at + w - 1]);
                i64 s = Detect::grey(pix[at + w]);
                i64 se = Detect::grey(pix[at + w + 1]);
                i64 gx = ne + 2 * east + se - nw - 2 * west - sw;
                i64 gy = sw + 2 * s + se - nw - 2 * n - ne;
                if gx < 0 { gx = 0 - gx; }
                if gy < 0 { gy = 0 - gy; }
                i64 v = gx + gy;
                if v > 255 { v = 255; }
                out[at] = v;
            }
        }
        return out;
    }
}
