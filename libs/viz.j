// viz 0.1.2 -- charts of the terminal as PURE functions (they return text; nothing is written here).   #import <viz>
//   using Viz;   // the short form: then write the calls without Viz::   (the full form Viz::name(...) always works)
// A series is a String of whole numbers separated by spaces ("3 8 2 9"): no arrays to build, easy to pass between tools.
//   Viz::spark(series, width)          one line, the eight heights ▁▂▃▄▅▆▇█ (the newest `width` values; low = ▁, the highest of the series = █)
//   Viz::spark_to(series, width, top)   the same with a fixed ceiling (a steady value stays steady)     Viz::columns_to(series, h, least)   the chart with a ceiling that is at least `least`
//   Viz::gauge(value, max, width)      a bar of eighths and the percent: "██████▍      53%"
//   Viz::level(value, max)             "ok" below 70%, "warn" below 90%, else "bad": the caller chooses the colour
//   Viz::columns(series, h)            a small chart of h lines (columns of blocks, the newest at the right), lines joined by "\n"
//   Viz::peak(series)  Viz::last(series)  Viz::average(series)
// Limits: whole numbers only (no decimals); a series of thousands of values is cut to the newest `width`; the charts are text, with no colours of their own.
#import <stdlib>
struct Viz {
    static i64 count(String series) {
        String t = series.trim() + "";
        if t.len == 0 { return 0; }
        return t.split(" ").len;
    }

    static i64 at(String series, i64 i) {
        String[] w = series.trim().split(" ");
        if i < 0 || i >= w.len { return 0; }
        switch Num::parse_int(w[i] + "") {
            Result::Ok(v): { return v; }
            Result::Err(e): { return 0; }
        }
        return 0;
    }

    static i64 peak(String series) {
        i64 n = Viz::count(series);
        i64 m = 0;
        for i = 0 < n; i++ { i64 v = Viz::at(series, i); if v > m { m = v; } }
        return m;
    }

    static i64 last(String series) {
        i64 n = Viz::count(series);
        if n == 0 { return 0; }
        return Viz::at(series, n - 1);
    }

    static i64 average(String series) {
        i64 n = Viz::count(series);
        if n == 0 { return 0; }
        i64 s = 0;
        for i = 0 < n; i++ { s += Viz::at(series, i); }
        return s / n;
    }

    // the newest `width` values as one line; an empty series is empty
    static String spark(String series, i64 width) {
        i64 n = Viz::count(series);
        if n == 0 || width <= 0 { return ""; }
        i64 from = 0;
        if n > width { from = n - width; }
        i64 top = 0;
        for i = from < n; i++ { i64 v = Viz::at(series, i); if v > top { top = v; } }
        String[] h = "▁ ▂ ▃ ▄ ▅ ▆ ▇ █".split(" ");
        String out = "";
        for i = from < n; i++ {
            i64 v = Viz::at(series, i);
            i64 k = 0;
            if top > 0 && v > 0 { k = (v * 7 + top / 2) / top; }
            if k > 7 { k = 7; }
            out = out + h[k];
        }
        return out;
    }

    // the same with a fixed ceiling `top` (a series that never goes above it): a quiet value stays low and a steady one stays steady, where spark() would stretch it to the highest value in view
    static String spark_to(String series, i64 width, i64 top) {
        i64 n = Viz::count(series);
        if n == 0 || width <= 0 { return ""; }
        i64 from = 0;
        if n > width { from = n - width; }
        String[] h = "▁ ▂ ▃ ▄ ▅ ▆ ▇ █".split(" ");
        String out = "";
        for i = from < n; i++ {
            i64 v = Viz::at(series, i);
            i64 k = 0;
            if top > 0 && v > 0 { k = (v * 7 + top / 2) / top; }
            if k > 7 { k = 7; }
            if v > top && top > 0 { k = 7; }
            out = out + h[k];
        }
        return out;
    }

    static String gauge(i64 value, i64 max, i64 width) {
        if max <= 0 || width <= 0 { return ""; }
        i64 e = value * width * 8 / max;
        if e < 0 { e = 0; }
        if e > width * 8 { e = width * 8; }
        i64 full = e / 8;
        i64 part = e % 8;
        String[] eighth = "▏ ▎ ▍ ▌ ▋ ▊ ▉".split(" ");
        String out = "";
        for i = 0 < full; i++ { out = out + "█"; }
        i64 used = full;
        if part > 0 { out = out + eighth[part - 1]; used += 1; }
        while used < width { out = out + " "; used += 1; }
        i64 pct = value * 100 / max;
        if pct < 0 { pct = 0; }
        if pct > 100 { pct = 100; }
        return out + " " + stg(pct) + "%";
    }

    static String level(i64 value, i64 max) {
        if max <= 0 { return "ok"; }
        i64 pct = value * 100 / max;
        if pct >= 90 { return "bad"; }
        if pct >= 70 { return "warn"; }
        return "ok";
    }

    // h lines high; the newest columns at the right (at most 60 columns); a column is as many blocks as its share of the highest value (eighths in the top cell)
    static String columns(String series, i64 h) { return Viz::columns_to(series, h, Viz::peak(series)); }

    // the same with a floor for the ceiling: the highest column is at least `least` (a quiet program stays low instead of filling the chart)
    static String columns_to(String series, i64 h, i64 least) {
        i64 n = Viz::count(series);
        if n == 0 || h <= 0 { return ""; }
        i64 from = 0;
        if n > 60 { from = n - 60; }
        i64 top = Viz::peak(series);
        if top < least { top = least; }
        if top <= 0 { top = 1; }
        String[] eighth = "▁ ▂ ▃ ▄ ▅ ▆ ▇ █".split(" ");
        String out = "";
        for row = 0 < h; row++ {
            i64 line = h - 1 - row;
            String s = "";
            for i = from < n; i++ {
                i64 v = Viz::at(series, i);
                i64 units = v * h * 8 / top;
                i64 base = line * 8;
                if units >= base + 8 { s = s + "█"; }
                else if units > base { s = s + eighth[units - base - 1]; }
                else { s = s + " "; }
            }
            if row > 0 { out = out + "\n"; }
            out = out + s;
        }
        return out;
    }
}
