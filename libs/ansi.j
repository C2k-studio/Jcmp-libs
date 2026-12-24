// ansi 0.1.2 -- colours, the cursor, a progress bar and questions for programs in a terminal.   #import <ansi>   (license: MPL-2.0)
//   using Ansi;   // the short form: then write the calls without Ansi::   (the full form Ansi::name(...) always works)
//   jout << Ansi::red("no") << " " << Ansi::green("yes") << " " << Ansi::bold("big") << "\n";
//   jout << Ansi::rgb(255, 128, 0) << "orange" << Ansi::reset() << "\n";
//   jout << Ansi::clear() << Ansi::move(1, 1);          // the whole screen; row 1, column 1
//   jout << Ansi::bar(37, 100, 20) << "\n";             // [#######.............]  37%
//   bool y = Ansi::yes("Save the game?", true);         // Enter takes the default
//   i64 n = Ansi::choose("Where?", "farm|river|market"); // the number of the line, from 0; -1 for nothing
#import <stdlib>

struct Ansi {
    static String esc(String tail) {
        String s = "";
        s.push((char)27);
        return s + "[" + tail;
    }
    static String reset() { return Ansi::esc("0m"); }
    static String wrap(String code, String text) { return Ansi::esc(code + "m") + text + Ansi::reset(); }
    static String red(String t) { return Ansi::wrap("31", t); }
    static String green(String t) { return Ansi::wrap("32", t); }
    static String yellow(String t) { return Ansi::wrap("33", t); }
    static String blue(String t) { return Ansi::wrap("34", t); }
    static String magenta(String t) { return Ansi::wrap("35", t); }
    static String cyan(String t) { return Ansi::wrap("36", t); }
    static String gray(String t) { return Ansi::wrap("90", t); }
    static String bold(String t) { return Ansi::wrap("1", t); }
    static String dim(String t) { return Ansi::wrap("2", t); }
    static String under(String t) { return Ansi::wrap("4", t); }
    static String rgb(i64 r, i64 g, i64 b) { return Ansi::esc("38;2;" + stg(r) + ";" + stg(g) + ";" + stg(b) + "m"); }
    static String back(i64 r, i64 g, i64 b) { return Ansi::esc("48;2;" + stg(r) + ";" + stg(g) + ";" + stg(b) + "m"); }
    static String clear() { return Ansi::esc("2J") + Ansi::esc("H"); }
    static String move(i64 row, i64 col) { return Ansi::esc(stg(row) + ";" + stg(col) + "H"); }
    static String hide_cursor() { return Ansi::esc("?25l"); }
    static String show_cursor() { return Ansi::esc("?25h"); }
    static String bar(i64 done, i64 total, i64 width) {
        i64 d = done;
        if d < 0 { d = 0; }
        i64 t = total;
        if t < 1 { t = 1; }
        if d > t { d = t; }
        i64 fill = d * width / t;
        String pct = stg(d * 100 / t);
        while pct.len < 3 { pct = " " + pct; }                    // the number is 3 wide: the bar does not move when it goes from 9 to 10 or from 99 to 100
        return "[" + "#".repeat(fill) + ".".repeat(width - fill) + "] " + pct + "%";
    }
    static bool yes(String question, bool def) {
        if def { jout << question << " [Y/n] "; } else { jout << question << " [y/N] "; }
        String a = Input::line().trim() + "";
        if a.len == 0 { return def; }
        return a[0] == 'y' || a[0] == 'Y';
    }
    static i64 choose(String question, String options) {
        String[] o = options.split("|");
        jout << question << "\n";
        for i = 0 < o.len; i++ { jout << "  " << i + 1 << ". " << o[i] << "\n"; }
        jout << "> ";
        String a = Input::line().trim() + "";
        if a.len == 0 || a.len > 6 { return 0 - 1; }
        i64 n = 0;
        for i = 0 < a.len; i++ { if a[i] < '0' || a[i] > '9' { return 0 - 1; } n = n * 10 + (a[i] - '0'); }
        if n < 1 || n > o.len { return 0 - 1; }
        return n - 1;
    }
}
