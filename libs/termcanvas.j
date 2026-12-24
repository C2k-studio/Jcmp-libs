// termcanvas 0.1.0 -- a Canvas2d that draws in the terminal: every character cell is two dots (the half block with a colour for the top and one for the bottom, 24-bit colour), so game and ui code written for <canvas2d> runs in a terminal.   #import <termcanvas>   (license: MPL-2.0)
//   using Termcanvas;   // the short form: then write the calls without Termcanvas::   (the full form Termcanvas::name(...) always works)
//   TermCanvas t;  t.make(80, 24);                 // 80 columns and 24 rows of characters = 80 x 48 dots
//   Golden::draw(@t, 0, 80, 48);                   // any code that takes a Canvas2d^ (begin, rect, circle, line, tri, image, ... end)
//   jout << t.frame();                             // the picture as text with colour codes, starting with "cursor to the top left": write it to the terminal; t.dots() are the dots as 0xFFRRGGBB
// The dots are drawn the way SoftCanvas draws them (smooth edges, blending, the 3 x 5 text of canvas_text); end() copies them to the cell picture of <screen>. The terminal shows the colours it is given: the
// golden test (tests/termcanvas_test.jex and tests/termcanvas_frame_test.py) checks that the dots are the golden dots and that the text of frame() decodes to those dots.
// Not here: input (use Term::raw_on and the keys of <gamelib>), a picture file for image() works as in SoftCanvas.
#import <stdlib>
#import <canvas2d>
#import <softcanvas>
#import <screen>

struct TermCanvas impl Canvas2d {
    SoftCanvas sc;
    Screen scr;
    bool made;

    void init(self) { self.made = false; self.sc.init(); }
    void make(self, i64 cols, i64 rows) {
        self.sc.make(cols, rows * 2);
        self.scr = Screen::make(cols, rows * 2);
        self.made = true;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.sc.free();
        self.scr.free();
    }
    i64 width(self) { return self.sc.w; }
    i64 height(self) { return self.sc.h; }
    // the dots drawn so far, 0xFFRRGGBB, row by row
    i64[] dots(self) { return self.sc.px; }
    String frame(self) { return self.scr.frame(); }
    void show(self) { self.scr.show(); }

    void begin(self) { self.sc.begin(); }
    void clear(self, i64 argb) { self.sc.clear(argb); }
    void rect(self, double x, double y, double w, double h, i64 argb) { self.sc.rect(x, y, w, h, argb); }
    void tri(self, double x0, double y0, double x1, double y1, double x2, double y2, i64 argb) { self.sc.tri(x0, y0, x1, y1, x2, y2, argb); }
    void line(self, double x0, double y0, double x1, double y1, double width, i64 argb) { self.sc.line(x0, y0, x1, y1, width, argb); }
    void circle(self, double cx, double cy, double r, i64 argb) { self.sc.circle(cx, cy, r, argb); }
    // the frame is ready: the dots go to the cell picture
    void end(self) {
        self.sc.end();
        for y = 0 < self.sc.h; y++ { for x = 0 < self.sc.w; x++ { self.scr.set_packed(x, y, self.sc.px[y * self.sc.w + x] & 16777215); } }
    }
    bool has_instancing(self) { return false; }
    bool has_shaders(self) { return false; }
    i64 load(self, String path) { return self.sc.load(path); }
    void image(self, i64 pic, double x, double y, double w, double h, i64 tint) { self.sc.image(pic, x, y, w, h, tint); }
}
