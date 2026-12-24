// vision 0.1.0 -- pictures for a program that looks: grey, resize, blur, edges, Otsu, integral image, a Haar cascade detector.   #import <vision>   (license: MPL-2.0)
//   using Vision;   // the short form: then write  grey(px, w, h)  without  Vision::   (the full form Vision::name(...) always works)
//   (a Gray owns its numbers: its operations are methods, g.blur(2), so that g is not moved away by a call; give a Gray to detect() with @g)
//   Image im = Png::decode(bytes, @ok);                       // <png> or <jpeg>: w, h, px (4 bytes a dot: red green blue alpha)
//   Gray g = Gray::from_rgba(im.px, im.w, im.h);              // one number 0..255 for each dot: g.w, g.h, g.d[y * g.w + x]
//   Gray s = g.resize(160, 120);   Gray b = g.blur(2);   Gray e = g.edges();   Gray t = g.threshold(g.otsu());
//   Integral ii = g.integral();   i64 sum = ii.sum(x, y, w, h);          // the sum of a box in 4 reads
//   Cascade c = Cascade::parse(text);                         // a trained cascade (the text format below; tools/cv_cascade_to_text.py makes it from the XML of OpenCV)
//   Rects faces = c.detect(@g, 1.2, 3, 24);                    // scale step, how many neighbours, the smallest window: the boxes found
//   for i = 0 < faces.n; i++ { jout << faces.x[i] << " " << faces.y[i] << " " << faces.w[i] << " " << faces.h[i] << "\n"; }
// The grey of a dot is (19595 r + 38470 g + 7471 b + 32768) >> 16 (ITU-R BT.601, the number that Pillow gives for convert("L")). The edges are |Sobel x| + |Sobel y| cut to 255. The border of
// a picture repeats its last row and column (the same as OpenCV BORDER_REPLICATE). resize: bilinear with the centre of a dot at +0.5 (OpenCV INTER_LINEAR); it does not average when the picture
// gets smaller (use blur first for a big reduction).
// The cascade text format (one value or one record on each line, numbers parted by blanks; # starts a comment):
//   cascade W H                          the size of the window the cascade was trained on (24 24 for a face)
//   stage THRESHOLD N                    a stage of N weak classifiers; the stage passes when the sum of their answers is >= THRESHOLD
//   weak FEATURE_THRESHOLD LEFT RIGHT R  a weak classifier: R rectangles follow, each as   x y w h weight   on one line; the value of the feature is the sum of weight * (sum of the box)
//                                        divided by the area of the window and by the standard deviation of the window; the answer is LEFT when value < FEATURE_THRESHOLD, else RIGHT
// A window is a face when it passes every stage. The detector looks at every window of every size (the size grows by `scale` from the size of the cascade up to the picture), with a step
// of 1 dot for the smallest windows and a bigger step for the large ones (step = max(1, size / 12)), and keeps the boxes that have at least `neighbours` other boxes that overlap them (merged).
#import <stdlib>

struct Integral {
    i64 w;                            // the width of the picture (the table is (w + 1) x (h + 1))
    i64 h;
    i64[] s;
    // the sum of the box (x, y, bw, bh); a box that goes out of the picture is cut to it
    i64 sum(self, i64 x, i64 y, i64 bw, i64 bh) {
        i64 x1 = x + bw;
        i64 y1 = y + bh;
        if x < 0 { x = 0; }
        if y < 0 { y = 0; }
        if x1 > self.w { x1 = self.w; }
        if y1 > self.h { y1 = self.h; }
        if x1 <= x || y1 <= y { return 0; }
        i64 st = self.w + 1;
        return self.s[y1 * st + x1] - self.s[y * st + x1] - self.s[y1 * st + x] + self.s[y * st + x];
    }
    void free(self) { self.s.free(); }
}

struct Gray {
    i64 w;
    i64 h;
    i64[] d;                          // w * h numbers 0..255, row by row from the top

    static Gray make(i64 w, i64 h) {
        Gray g;
        g.w = w;
        g.h = h;
        g.d = arr(w * h + 1);
        for i = 0 < w * h; i++ { g.d.push(0); }
        return g;
    }
    i64 at(self, i64 x, i64 y) {
        if x < 0 { x = 0; }
        if y < 0 { y = 0; }
        if x >= self.w { x = self.w - 1; }
        if y >= self.h { y = self.h - 1; }
        return self.d[y * self.w + x];
    }
    // the grey picture of RGBA dots (4 bytes a dot); the alpha is not used
    static Gray from_rgba(String px, i64 w, i64 h) {
        Gray o = Gray::make(w, h);
        for i = 0 < w * h; i++ {
            if i * 4 + 2 >= px.len { break; }
            i64 r = px[i * 4] & 255;
            i64 gr = px[i * 4 + 1] & 255;
            i64 b = px[i * 4 + 2] & 255;
            o.d[i] = (19595 * r + 38470 * gr + 7471 * b + 32768) >> 16;
        }
        return o;
    }


    // a new size (bilinear; the centre of a dot is at +0.5); a size under 1 gives a picture of 1 x 1
    Gray resize(self, i64 nw, i64 nh) {
        if nw < 1 { nw = 1; }
        if nh < 1 { nh = 1; }
        Gray r = Gray::make(nw, nh);
        double sx = (double)self.w / (double)nw;
        double sy = (double)self.h / (double)nh;
        for y = 0 < nh; y++ {
            double fy = ((double)y + 0.5) * sy - 0.5;
            if fy < 0.0 { fy = 0.0; }
            i64 y0 = (i64)fy;
            double ty = fy - (double)y0;
            for x = 0 < nw; x++ {
                double fx = ((double)x + 0.5) * sx - 0.5;
                if fx < 0.0 { fx = 0.0; }
                i64 x0 = (i64)fx;
                double tx = fx - (double)x0;
                double a = (double)self.at(x0, y0);
                double b = (double)self.at(x0 + 1, y0);
                double c = (double)self.at(x0, y0 + 1);
                double d = (double)self.at(x0 + 1, y0 + 1);
                double v = (a * (1.0 - tx) + b * tx) * (1.0 - ty) + (c * (1.0 - tx) + d * tx) * ty;
                r.d[y * nw + x] = (i64)(v + 0.5);
            }
        }
        return r;
    }

    // a mean over a box of (2 r + 1) x (2 r + 1) dots (the border repeats)
    Gray blur(self, i64 r) {
        if r < 1 { return self.copy(); }
        i64 n = 2 * r + 1;
        Gray tmp = Gray::make(self.w, self.h);
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 s = 0;
                for k = -r < r + 1; k++ { s += self.at(x + k, y); }
                tmp.d[y * self.w + x] = s;
            }
        }
        Gray o = Gray::make(self.w, self.h);
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 s = 0;
                for k = -r < r + 1; k++ { s += tmp.at(x, y + k); }
                o.d[y * self.w + x] = (s + n * n / 2) / (n * n);
            }
        }
        return o;
    }

    Gray copy(self) {
        Gray o = Gray::make(self.w, self.h);
        for i = 0 < self.w * self.h; i++ { o.d[i] = self.d[i]; }
        return o;
    }

    // the correlation with a 3 x 3 kernel k (9 whole numbers, row by row), then floor(sum / div) + bias, cut to 0..255 (div 0 is taken as 1)
    Gray convolve3(self, i64[] k, i64 div, i64 bias) {
        if div == 0 { div = 1; }
        Gray o = Gray::make(self.w, self.h);
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 s = 0;
                for j = 0 < 3; j++ {
                    for i = 0 < 3; i++ { s += k[j * 3 + i] * self.at(x + i - 1, y + j - 1); }
                }
                i64 d = div;
                i64 n = s;
                if d < 0 { d = 0 - d; n = 0 - n; }
                i64 q = n / d;                                   // the division cuts towards 0: make it floor
                if n % d != 0 && n < 0 { q -= 1; }
                i64 v = q + bias;
                if v < 0 { v = 0; }
                if v > 255 { v = 255; }
                o.d[y * self.w + x] = v;
            }
        }
        return o;
    }

    // |Sobel x| + |Sobel y|, cut to 255
    Gray edges(self) {
        Gray o = Gray::make(self.w, self.h);
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 gx = (self.at(x + 1, y - 1) + 2 * self.at(x + 1, y) + self.at(x + 1, y + 1)) - (self.at(x - 1, y - 1) + 2 * self.at(x - 1, y) + self.at(x - 1, y + 1));
                i64 gy = (self.at(x - 1, y + 1) + 2 * self.at(x, y + 1) + self.at(x + 1, y + 1)) - (self.at(x - 1, y - 1) + 2 * self.at(x, y - 1) + self.at(x + 1, y - 1));
                if gx < 0 { gx = 0 - gx; }
                if gy < 0 { gy = 0 - gy; }
                i64 v = gx + gy;
                if v > 255 { v = 255; }
                o.d[y * self.w + x] = v;
            }
        }
        return o;
    }

    // 255 where the dot is above t, else 0
    Gray threshold(self, i64 t) {
        Gray o = Gray::make(self.w, self.h);
        for i = 0 < self.w * self.h; i++ { if self.d[i] > t { o.d[i] = 255; } }
        return o;
    }

    // the 256 counts of the grey values
    i64[] histogram(self) {
        i64[] h = arr(257);
        for i = 0 < 256; i++ { h.push(0); }
        for i = 0 < self.w * self.h; i++ { h[self.d[i]] += 1; }
        return h;
    }

    // the threshold of Otsu (the one that makes the variance between the two classes biggest; the smallest on a tie): dots <= it are one class
    i64 otsu(self) {
        i64[] h = self.histogram();
        i64 total = self.w * self.h;
        if total == 0 { return 0; }
        i64 sum_all = 0;
        for i = 0 < 256; i++ { sum_all += i * h[i]; }
        i64 w0 = 0;
        i64 sum0 = 0;
        double best = -1.0;
        i64 bt = 0;
        for t = 0 < 256; t++ {
            w0 += h[t];
            sum0 += t * h[t];
            i64 w1 = total - w0;
            if w0 == 0 || w1 == 0 { continue; }
            double m0 = (double)sum0 / (double)w0;
            double m1 = (double)(sum_all - sum0) / (double)w1;
            double var = (double)w0 * (double)w1 * (m0 - m1) * (m0 - m1);
            if var > best { best = var; bt = t; }
        }
        return bt;
    }

    // the table of sums: s[(y + 1) * (w + 1) + (x + 1)] = the sum of all the dots above and left of (x, y), both included
    Integral integral(self) {
        Integral ii;
        ii.w = self.w;
        ii.h = self.h;
        i64 st = self.w + 1;
        ii.s = arr(st * (self.h + 1) + 1);
        for i = 0 < st * (self.h + 1); i++ { ii.s.push(0); }
        for y = 0 < self.h; y++ {
            i64 row = 0;
            for x = 0 < self.w; x++ {
                row += self.d[y * self.w + x];
                ii.s[(y + 1) * st + x + 1] = ii.s[y * st + x + 1] + row;
            }
        }
        return ii;
    }

    // the sum of the squares (for the standard deviation of a window)
    Integral integral_sq(self) {
        Gray q = Gray::make(self.w, self.h);
        for i = 0 < self.w * self.h; i++ { q.d[i] = self.d[i] * self.d[i]; }
        return q.integral();
    }

    // the mean grey value (a whole number, rounded)
    i64 mean(self) {
        if self.w * self.h == 0 { return 0; }
        i64 s = 0;
        for i = 0 < self.w * self.h; i++ { s += self.d[i]; }
        return (s + self.w * self.h / 2) / (self.w * self.h);
    }

    // the box (x, y, w, h) of a picture as a new picture (cut to the picture)
    Gray crop(self, i64 x, i64 y, i64 w, i64 h) {
        if x < 0 { w += x; x = 0; }
        if y < 0 { h += y; y = 0; }
        if x + w > self.w { w = self.w - x; }
        if y + h > self.h { h = self.h - y; }
        if w < 1 || h < 1 { return Gray::make(1, 1); }
        Gray o = Gray::make(w, h);
        for j = 0 < h; j++ { for i = 0 < w; i++ { o.d[j * w + i] = self.d[(y + j) * self.w + x + i]; } }
        return o;
    }

    // a box drawn into a grey picture (its border, 1 dot wide) with the value v: to see what was found
    void draw_box(self, i64 x, i64 y, i64 w, i64 h, i64 v) {
        for i = 0 < w; i++ {
            if x + i >= 0 && x + i < self.w {
                if y >= 0 && y < self.h { self.d[y * self.w + x + i] = v; }
                if y + h - 1 >= 0 && y + h - 1 < self.h { self.d[(y + h - 1) * self.w + x + i] = v; }
            }
        }
        for j = 0 < h; j++ {
            if y + j >= 0 && y + j < self.h {
                if x >= 0 && x < self.w { self.d[(y + j) * self.w + x] = v; }
                if x + w - 1 >= 0 && x + w - 1 < self.w { self.d[(y + j) * self.w + x + w - 1] = v; }
            }
        }
    }

    // the grey picture as RGBA bytes (grey in red green blue, alpha 255): to save with <png> writers or show
    String to_rgba(self) {
        String o = "";
        for i = 0 < self.w * self.h; i++ {
            char c = (char)self.d[i];
            o.push(c); o.push(c); o.push(c); o.push((char)255);
        }
        return o;
    }
    void free(self) { self.d.free(); }
}

struct Rects {
    i64 n;
    i64[] x;
    i64[] y;
    i64[] w;
    i64[] h;
    static Rects make() {
        Rects r;
        r.n = 0;
        r.x = arr(8);
        r.y = arr(8);
        r.w = arr(8);
        r.h = arr(8);
        return r;
    }
    void add(self, i64 bx, i64 by, i64 bw, i64 bh) {
        self.x.push(bx);
        self.y.push(by);
        self.w.push(bw);
        self.h.push(bh);
        self.n += 1;
    }
    void free(self) { self.x.free(); self.y.free(); self.w.free(); self.h.free(); }
}

// the calls that need no picture first: the same numbers as the methods of Gray, in the style of the other libraries (Name::function)
struct Vision {
    // the grey picture of RGBA dots (4 bytes a dot): the same as Gray::from_rgba
    static Gray grey(String px, i64 w, i64 h) { return Gray::from_rgba(px, w, h); }
    // do two boxes overlap by more than half of the smaller one? (the rule that detect() groups by)
    static bool overlaps(i64 ax, i64 ay, i64 aw, i64 ah, i64 bx, i64 by, i64 bw, i64 bh) {
        i64 x0 = ax;
        if bx > x0 { x0 = bx; }
        i64 y0 = ay;
        if by > y0 { y0 = by; }
        i64 x1 = ax + aw;
        if bx + bw < x1 { x1 = bx + bw; }
        i64 y1 = ay + ah;
        if by + bh < y1 { y1 = by + bh; }
        if x1 <= x0 || y1 <= y0 { return false; }
        i64 small = aw * ah;
        if bw * bh < small { small = bw * bh; }
        return (x1 - x0) * (y1 - y0) * 2 > small;
    }
    // the grey value of an RGB dot: (19595 r + 38470 g + 7471 b + 32768) >> 16
    static i64 luma(i64 r, i64 g, i64 b) { return (19595 * (r & 255) + 38470 * (g & 255) + 7471 * (b & 255) + 32768) >> 16; }
}

struct Cascade {
    i64 w;                            // the window of the training
    i64 h;
    i64 nstages;
    double[] stage_thr;
    i64[] stage_first;                // the number of the first weak classifier of a stage; the last entry is the total
    double[] wthr;                    // the weak classifiers, one number in each list: the threshold of the feature,
    double[] wleft;                   // the answer under the threshold,
    double[] wright;                  // the answer at or over it,
    i64[] wfirst;                     // the number of its first rectangle in the lists below,
    i64[] wnr;                        // how many rectangles it has
    i64[] rx;                         // the rectangles of all the features, x y w h and the weight
    i64[] ry;
    i64[] rw;
    i64[] rh;
    double[] rwt;
    String error;

    void free(self) {
        self.stage_thr.free(); self.stage_first.free(); self.error.free();
        self.wthr.free(); self.wleft.free(); self.wright.free(); self.wfirst.free(); self.wnr.free();
        self.rx.free(); self.ry.free(); self.rw.free(); self.rh.free(); self.rwt.free();
    }

    // reads the text format (see the head of the file); error is "" when it worked
    static Cascade parse(String text) {
        Cascade c;
        c.w = 0;
        c.h = 0;
        c.nstages = 0;
        c.stage_thr = arr(8);
        c.stage_first = arr(8);
        c.wthr = arr(8); c.wleft = arr(8); c.wright = arr(8); c.wfirst = arr(8); c.wnr = arr(8);
        c.rx = arr(8); c.ry = arr(8); c.rw = arr(8); c.rh = arr(8); c.rwt = arr(8);
        c.error = "";
        String[] lines = text.split("\n");
        i64 li = 0;
        i64 need_weak = 0;           // weak classifiers still to read in the stage
        while li < lines.len {
            String line = lines[li].trim();
            li += 1;
            if line.len == 0 || line.starts_with("#") { continue; }
            String[] f = line.split(" ");
            String[] w = arr(8);
            for i = 0 < f.len; i++ { if f[i].len > 0 { w.push(f[i] + ""); } }
            if w.len == 0 { continue; }
            if w[0] == "cascade" {
                if w.len < 3 { c.error = "line " + stg(li) + ": cascade needs W and H"; return c; }
                c.w = w[1].to_int();
                c.h = w[2].to_int();
            } else if w[0] == "stage" {
                if w.len < 3 { c.error = "line " + stg(li) + ": stage needs THRESHOLD and N"; return c; }
                if need_weak != 0 { c.error = "line " + stg(li) + ": the stage before has fewer weak classifiers than it said"; return c; }
                c.stage_thr.push(w[1].to_double());
                c.stage_first.push(c.wthr.len);
                need_weak = w[2].to_int();
                c.nstages += 1;
            } else if w[0] == "weak" {
                if c.nstages == 0 || need_weak <= 0 { c.error = "line " + stg(li) + ": a weak classifier outside a stage"; return c; }
                if w.len < 5 { c.error = "line " + stg(li) + ": weak needs THRESHOLD LEFT RIGHT R"; return c; }
                i64 nr = w[4].to_int();
                c.wthr.push(w[1].to_double());
                c.wleft.push(w[2].to_double());
                c.wright.push(w[3].to_double());
                c.wfirst.push(c.rx.len);
                c.wnr.push(nr);
                for r = 0 < nr; r++ {
                    if li >= lines.len { c.error = "the text ends inside a feature"; return c; }
                    String rl = lines[li].trim();
                    String[] rf = rl.split(" ");
                    li += 1;
                    if rf.len < 5 { c.error = "line " + stg(li) + ": a rectangle is x y w h weight"; return c; }
                    c.rx.push(rf[0].to_int()); c.ry.push(rf[1].to_int()); c.rw.push(rf[2].to_int()); c.rh.push(rf[3].to_int()); c.rwt.push(rf[4].to_double());
                }
                need_weak -= 1;
            } else { c.error = "line " + stg(li) + ": I do not know " + w[0]; return c; }
        }
        if need_weak != 0 { c.error = "the last stage has fewer weak classifiers than it said"; return c; }
        if c.w < 1 || c.h < 1 { c.error = "no cascade line with the size of the window"; return c; }
        if c.nstages == 0 { c.error = "no stage"; return c; }
        c.stage_first.push(c.wthr.len);
        return c;
    }

    // does the window of size (c.w, c.h) at (x, y) of a picture, seen at the scale `sc` (the window is c.w * sc wide), pass every stage?
    bool window_ok(self, Integral^ ii, Integral^ sq, i64 x, i64 y, double sc) {
        i64 ww = (i64)((double)self.w * sc + 0.5);
        i64 wh = (i64)((double)self.h * sc + 0.5);
        double area = (double)(ww * wh);
        double mean = (double)ii^.sum(x, y, ww, wh) / area;
        double var = (double)sq^.sum(x, y, ww, wh) / area - mean * mean;
        double sd = 1.0;
        if var > 0.0 { sd = Math::sqrt(var); }
        if var <= 1.0 { return false; }                              // a flat window is nothing (OpenCV does the same)
        for s = 0 < self.nstages; s++ {
            double total = 0.0;
            for k = self.stage_first[s] < self.stage_first[s + 1]; k++ {
                double v = 0.0;
                for r = self.wfirst[k] < self.wfirst[k] + self.wnr[k]; r++ {
                    i64 rx = x + (i64)((double)self.rx[r] * sc + 0.5);
                    i64 ry = y + (i64)((double)self.ry[r] * sc + 0.5);
                    i64 rw = (i64)((double)self.rw[r] * sc + 0.5);
                    i64 rh = (i64)((double)self.rh[r] * sc + 0.5);
                    v += self.rwt[r] * (double)ii^.sum(rx, ry, rw, rh);
                }
                v = v / (area * sd);
                if v < self.wthr[k] { total += self.wleft[k]; } else { total += self.wright[k]; }
            }
            if total < self.stage_thr[s] { return false; }
        }
        return true;
    }

    // the boxes found: windows of every size from `min_size` (and the window of the cascade) up to the picture, the size growing by `scale` (> 1); a box is kept when `neighbours`
    // other windows overlap it by more than half of the smaller one (neighbours 0: every window that passes); overlapping ones are merged into their mean box
    Rects detect(self, Gray^ g, double scale, i64 neighbours, i64 min_size) {
        Rects found = Rects::make();
        if scale <= 1.0 { scale = 1.1; }
        Integral ii = g^.integral();
        Integral sq = g^.integral_sq();
        double sc = 1.0;
        if min_size > self.w { sc = (double)min_size / (double)self.w; }
        while true {
            i64 ww = (i64)((double)self.w * sc + 0.5);
            i64 wh = (i64)((double)self.h * sc + 0.5);
            if ww > g^.w || wh > g^.h { break; }
            i64 step = ww / 12;
            if step < 1 { step = 1; }
            i64 y = 0;
            while y + wh <= g^.h {
                i64 x = 0;
                while x + ww <= g^.w {
                    if self.window_ok(@ii, @sq, x, y, sc) { found.add(x, y, ww, wh); }
                    x += step;
                }
                y += step;
            }
            sc = sc * scale;
        }
        ii.free();
        sq.free();
        return Cascade::group(@found, neighbours);
    }

    // groups boxes that overlap (an overlap above half of the smaller box), keeps a group of more than `neighbours` boxes as the mean box
    static Rects group(Rects^ r, i64 neighbours) {
        i64 n = r^.n;
        i64[] label = arr(n + 1);
        for i = 0 < n; i++ { label.push(i); }
        // the same group: the overlap above half of the smaller area (a simple union by passes)
        bool changed = true;
        while changed {
            changed = false;
            for i = 0 < n; i++ {
                for j = (i + 1) < n; j++ {
                    if label[i] != label[j] && Cascade::overlap_big(r, i, j) {
                        i64 from = label[j];
                        i64 to = label[i];
                        if from < to { to = from; from = label[i]; }
                        for k = 0 < n; k++ { if label[k] == from { label[k] = to; changed = true; } }
                    }
                }
            }
        }
        Rects out = Rects::make();
        for l = 0 < n; l++ {
            i64 cnt = 0;
            i64 sx = 0; i64 sy = 0; i64 sw = 0; i64 sh = 0;
            for i = 0 < n; i++ {
                if label[i] == l { cnt += 1; sx += r^.x[i]; sy += r^.y[i]; sw += r^.w[i]; sh += r^.h[i]; }
            }
            if cnt > neighbours && cnt > 0 { out.add((sx + cnt / 2) / cnt, (sy + cnt / 2) / cnt, (sw + cnt / 2) / cnt, (sh + cnt / 2) / cnt); }
        }
        return out;
    }

    static bool overlap_big(Rects^ r, i64 i, i64 j) {
        i64 x0 = r^.x[i];
        if r^.x[j] > x0 { x0 = r^.x[j]; }
        i64 y0 = r^.y[i];
        if r^.y[j] > y0 { y0 = r^.y[j]; }
        i64 x1 = r^.x[i] + r^.w[i];
        if r^.x[j] + r^.w[j] < x1 { x1 = r^.x[j] + r^.w[j]; }
        i64 y1 = r^.y[i] + r^.h[i];
        if r^.y[j] + r^.h[j] < y1 { y1 = r^.y[j] + r^.h[j]; }
        if x1 <= x0 || y1 <= y0 { return false; }
        i64 inter = (x1 - x0) * (y1 - y0);
        i64 a = r^.w[i] * r^.h[i];
        i64 b = r^.w[j] * r^.h[j];
        i64 small = a;
        if b < small { small = b; }
        return inter * 2 > small;
    }
}
