// table 0.1.2 -- print rows of text in tidy columns (for tools and for the console of a game).   #import <table>   (license: MPL-2.0)
//   using Table;   // the short form: then write the calls without Table::   (the full form Table::name(...) always works)
//   Table t = Table::make("name", "price", "left");   // up to 6 column titles; or Table::make1 .. for fewer: leave the rest ""
//   t.row("turnip", "35", "7");   t.row("potato", "80", "2");
//   t.right(1);                                       // align column 1 to the right (numbers)
//   jout << t.render();                               // columns as wide as their longest text, two spaces apart, a line under the titles
//   With every title "" the table has no columns: row() adds nothing and render() gives "".
//   A Table frees its memory at the end of its block; so it is moved, not copied (pass a Table^ to a function that only reads it).
#import <stdlib>
#import <utf8>

struct Table {
    i64 cols;
    String[] cells;                // row after row, cols cells each; row 0 is the titles
    bool[] align_right;

    static Table make(String a, String b, String c, String d, String e, String f) {
        Table t;
        t.cells = arr(32);
        t.align_right = arr(6);
        t.cols = 0;
        String[] titles = arr(6);
        titles.push(a + ""); titles.push(b + ""); titles.push(c + ""); titles.push(d + ""); titles.push(e + ""); titles.push(f + "");
        for i = 0 < 6; i++ { if titles[i].len > 0 { t.cols = i + 1; } }
        for i = 0 < 6; i++ { t.align_right.push(false); }
        for i = 0 < t.cols; i++ { t.cells.push(titles[i] + ""); }
        return t;
    }

    void free(self) { self.cells.free(); self.align_right.free(); }

    void right(self, i64 col) { if col >= 0 && col < 6 { self.align_right[col] = true; } }

    void row(self, String a, String b, String c, String d, String e, String f) {
        String[] v = arr(6);
        v.push(a + ""); v.push(b + ""); v.push(c + ""); v.push(d + ""); v.push(e + ""); v.push(f + "");
        for i = 0 < self.cols; i++ { self.cells.push(v[i] + ""); }
    }

    String render(self) {
        if self.cols == 0 { return ""; }
        i64 rows = self.cells.len / self.cols;
        i64[] width = arr(6);
        for c = 0 < self.cols; c++ { width.push(0); }
        for r = 0 < rows; r++ { for c = 0 < self.cols; c++ {
            i64 n = Utf8::len(self.cells[r * self.cols + c]);
            if n > width[c] { width[c] = n; }
        } }
        String out = "";
        for r = 0 < rows; r++ {
            String line = "";
            for c = 0 < self.cols; c++ {
                String cell = self.cells[r * self.cols + c] + "";
                i64 pad = width[c] - Utf8::len(cell);
                if self.align_right[c] { line = line + " ".repeat(pad) + cell; } else { line = line + cell + " ".repeat(pad); }
                if c + 1 < self.cols { line = line + "  "; }
            }
            i64 e = line.len;
            while e > 0 && line[e - 1] == ' ' { e -= 1; }
            out = out + line.slice(0, e) + "\n";
            if r == 0 {
                String rule = "";
                for c = 0 < self.cols; c++ { rule = rule + "-".repeat(width[c]); if c + 1 < self.cols { rule = rule + "  "; } }
                out = out + rule + "\n";
            }
        }
        return out;
    }
}
