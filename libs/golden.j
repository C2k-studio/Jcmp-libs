// golden 0.1.0 -- the same pictures for every drawing backend, and the way to compare what a backend drew with a reference picture (a golden test).   #import <golden>   (license: MPL-2.0)
//   using Golden;   // the short form: then write the calls without Golden::   (the full form Golden::name(...) always works)
//   Golden::draw(c, 0, 64, 48);                       // scene 0 ("shapes") drawn on any Canvas2d^ c whose surface is 64 x 48 dots: begin ... end are called inside; the sizes of the shapes follow w and h
//   i64 n = Golden::diff(pixels_a, pixels_b, 2);      // how many pixels differ by more than 2 in a colour channel (the pixels are i64 0xAARRGGBB, w * h of them, row by row)
//   String ppm = Golden::to_ppm(pixels, 64, 48);      // a picture file (binary P6) to keep as the reference; Golden::from_ppm(ppm, @w, @h) reads one back (an empty list when it is not a P6 of up to 4096 x 4096)
// Scenes: Golden::scenes() of them, named by Golden::scene_name(k): 0 shapes (a box, a see-through circle, a thick line, a triangle), 1 text (the 3 x 5 font), 2 alpha (boxes that overlap, with 25 / 50 / 75 percent colour).
// The test of a backend draws every scene, reads the dots it made, and compares them with the reference file of the scene (tests/golden/NAME_WxH.ppm): the reference of a backend that is not a dot picture (a terminal)
// is the same picture at the size of its own cells. A reference is a record of what the picture looked like when somebody looked at it and found it right (tests/golden_places_test.py checks the exact places by hand).
#import <stdlib>
#import <canvas2d>

struct Golden {
    static i64 scenes() { return 3; }
    static String scene_name(i64 k) {
        if k == 0 { return "shapes"; }
        if k == 1 { return "text"; }
        if k == 2 { return "alpha"; }
        return "";
    }
    static void draw(Canvas2d^ c, i64 scene, i64 w, i64 h) {
        double fw = (double)w;
        double fh = (double)h;
        c^.begin();
        c^.clear(Color::rgb(10, 20, 40));
        if scene == 0 {
            c^.rect(fw * 0.125, fh * 0.125, fw * 0.375, fh * 0.25, Color::rgb(255, 200, 60));
            c^.circle(fw * 0.75, fh * 0.375, fh * 0.25, Color::rgba(255, 255, 255, 128));
            c^.line(0.0, fh, fw, 0.0, 2.0, Color::rgb(255, 0, 0));
            c^.tri(fw * 0.125, fh * 0.9375, fw * 0.4375, fh * 0.6, fw * 0.4375, fh * 0.9375, Color::rgb(60, 220, 120));
        }
        if scene == 1 {
            canvas_text(c, 2.0, 2.0, "HI 123", 2.0, Color::rgb(255, 255, 255));
            canvas_text(c, 2.0, 16.0, "JEX", 3.0, Color::rgb(255, 200, 60));
        }
        if scene == 2 {
            c^.rect(fw * 0.1, fh * 0.1, fw * 0.5, fh * 0.5, Color::rgba(255, 0, 0, 64));
            c^.rect(fw * 0.3, fh * 0.3, fw * 0.5, fh * 0.5, Color::rgba(0, 255, 0, 128));
            c^.rect(fw * 0.2, fh * 0.5, fw * 0.5, fh * 0.4, Color::rgba(0, 0, 255, 192));
        }
        c^.end();
    }
    // the number of pixels where a colour channel (red, green, blue or alpha) differs by more than tol; -1 when the lists have different lengths
    static i64 diff(i64[] a, i64[] b, i64 tol) {
        if a.len != b.len { return 0 - 1; }
        i64 n = 0;
        for i = 0 < a.len; i++ {
            bool bad = false;
            for sh = 0 < 4; sh++ {
                i64 x = (a[i] >> (8 * sh)) & 255;
                i64 y = (b[i] >> (8 * sh)) & 255;
                i64 d = x - y;
                if d < 0 { d = 0 - d; }
                if d > tol { bad = true; }
            }
            if bad { n += 1; }
        }
        return n;
    }
    static String to_ppm(i64[] px, i64 w, i64 h) {
        String o = "P6\n" + stg(w) + " " + stg(h) + "\n255\n";
        for i = 0 < w * h; i++ {
            i64 v = px[i];
            o.push((char)((v >> 16) & 255));
            o.push((char)((v >> 8) & 255));
            o.push((char)(v & 255));
        }
        return o;
    }
    // the pixels (0xFFRRGGBB) of a P6 picture; w[0] and h[0] get the size; an empty list when it is not a P6 (a header with a note line is not read)
    static i64[] from_ppm(String s, i64^ w, i64^ h) {
        i64[] out = arr(1);
        w[0] = 0;
        h[0] = 0;
        if s.len < 11 || s[0] != 'P' || s[1] != '6' { return out; }
        i64 at = 2;
        i64 vals[3];
        for k = 0 < 3; k++ {
            while at < s.len && (s[at] == ' ' || s[at] == '\n') { at += 1; }
            i64 n = 0;
            i64 digits = 0;
            while at < s.len && s[at] >= '0' && s[at] <= '9' { n = n * 10 + (s[at] - '0'); at += 1; digits += 1; }
            if digits == 0 || n > 4096 && k < 2 { return out; }
            vals[k] = n;
        }
        at += 1;
        if vals[2] != 255 || vals[0] < 1 || vals[1] < 1 || at + vals[0] * vals[1] * 3 > s.len { return out; }
        w[0] = vals[0];
        h[0] = vals[1];
        i64[] px = arr(vals[0] * vals[1] + 1);
        for i = 0 < vals[0] * vals[1]; i++ {
            px.push(4278190080 + ((s[at] & 255) << 16) + ((s[at + 1] & 255) << 8) + (s[at + 2] & 255));
            at += 3;
        }
        return px;
    }
}
