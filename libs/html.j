// html 0.1.1 -- reads an HTML subset into a tree (the first stage of the mipo engine).   #import <html>   (license: MPL-2.0)
//   using Html;   // the short form: then write the calls without Html::   (the full form Html::name(...) always works)
//   needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
//   Html d = Html::parse("<p class=a>hi <b>you</b>");
//   i64[] top = Html::children(@d, 0);                 // node 0 is the document
//   d.kind[n] (0 document, 1 element, 2 text, 3 comment), d.tag[n] (lower case), d.data[n] (text or comment), d.parent[n], d.first[n], d.next[n]
//   Html::attr(@d, n, "class")    Html::has_attr(@d, n, "class")    Html::text(@d, n)
//   d.too_deep is true when elements were nested more than 256 deep (the deeper ones are put side by side, nothing is lost).
//   This is NOT the HTML Living Standard parser: no implied html/head/body, only <p> and <li> close themselves, only the entities
//   &amp; &lt; &gt; &quot; &#N; &#xN;, no <textarea>/<title> raw text.
//   Cost: one pass over the text; an end tag looks through at most 256 open elements.
#import <stdlib>

bool html_letter(i64 c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
bool html_space(i64 c) { return c == ' ' || c == '\n' || c == '\t' || c == '\r' || c == 12; }
bool html_void(String t) {
    return t == "br" || t == "img" || t == "hr" || t == "input" || t == "meta" || t == "link";
}
// is word (lower case letters) at place i of s, in any case
bool html_at(String s, i64 i, String word) {
    if i + word.len > s.len { return false; }
    for k = 0 < word.len; k++ {
        i64 c = s[i + k];
        if c >= 'A' && c <= 'Z' { c = c + 32; }
        if c != word[k] { return false; }
    }
    return true;
}
String html_lower(String s, i64 from, i64 to) {
    String out = "";
    for k = from < to; k++ {
        i64 c = s[k];
        if c >= 'A' && c <= 'Z' { c = c + 32; }
        out.push((char)c);
    }
    return out;
}
// the code point as UTF-8
String html_char(i64 cp) {
    String out = "";
    if cp < 128 { out.push((char)cp); }
    else if cp < 2048 { out.push((char)(192 + (cp >> 6))); out.push((char)(128 + (cp & 63))); }
    else if cp < 65536 {
        out.push((char)(224 + (cp >> 12)));
        out.push((char)(128 + ((cp >> 6) & 63)));
        out.push((char)(128 + (cp & 63)));
    } else {
        out.push((char)(240 + (cp >> 18)));
        out.push((char)(128 + ((cp >> 12) & 63)));
        out.push((char)(128 + ((cp >> 6) & 63)));
        out.push((char)(128 + (cp & 63)));
    }
    return out;
}
// the part s[from..to] with the entities turned into characters; an unknown one stays as it is
String html_decode(String s, i64 from, i64 to) {
    String out = "";
    i64 i = from;
    while i < to {
        if s[i] != '&' { out.push(s[i]); i += 1; continue; }
        i64 end = i + 1;
        while end < to && end - i < 12 && s[end] != ';' { end += 1; }
        if end >= to || s[end] != ';' { out.push('&'); i += 1; continue; }
        String name = s.slice(i + 1, end) + "";
        if name == "amp" { out.push('&'); }
        else if name == "lt" { out.push('<'); }
        else if name == "gt" { out.push('>'); }
        else if name == "quot" { out.push('"'); }
        else {
            i64 cp = 0 - 1;
            if name.len > 1 && name[0] == '#' {
                i64 base = 10;
                i64 k = 1;
                if name[1] == 'x' || name[1] == 'X' { base = 16; k = 2; }
                if k < name.len { cp = 0; }
                while k < name.len && cp >= 0 {
                    i64 c = name[k];
                    i64 v = 99;
                    if c >= '0' && c <= '9' { v = c - '0'; }
                    if c >= 'a' && c <= 'f' { v = c - 'a' + 10; }
                    if c >= 'A' && c <= 'F' { v = c - 'A' + 10; }
                    if v >= base { cp = 0 - 1; }
                    else { cp = cp * base + v; if cp > 1114111 { cp = 0 - 1; } }
                    k += 1;
                }
            }
            if cp <= 0 || (cp >= 55296 && cp <= 57343) { out.push('&'); i += 1; continue; }
            out += html_char(cp);
        }
        i = end + 1;
    }
    return out;
}

struct Html {
    i64[] kind;
    String[] tag;
    String[] data;
    i64[] parent;
    i64[] first;
    i64[] next;
    i64[] last;
    i64[] afrom;                    // the attributes of node n are afrom[n] .. afrom[n] + acount[n] - 1
    i64[] acount;
    String[] aname;
    String[] aval;
    i64[] open;                     // the elements that are still open
    bool too_deep;

    i64 add(self, i64 kind, String tag, String data) {
        i64 n = self.kind.len;
        i64 p = 0 - 1;
        if self.open.len > 0 { p = self.open[self.open.len - 1]; }
        self.kind.push(kind);
        self.tag.push(tag + "");
        self.data.push(data + "");
        self.parent.push(p);
        self.first.push(0 - 1);
        self.next.push(0 - 1);
        self.last.push(0 - 1);
        self.afrom.push(self.aname.len);
        self.acount.push(0);
        if p >= 0 {
            if self.first[p] < 0 { self.first[p] = n; }
            else { self.next[self.last[p]] = n; }
            self.last[p] = n;
        }
        return n;
    }
    // close the nearest open element of this name (and what is inside it); stop at a list when stop_list
    void close(self, String name, bool stop_list) {
        i64 i = self.open.len - 1;
        while i > 0 {
            i64 n = self.open[i];
            if self.tag[n] == name {
                while self.open.len > i { self.open.pop(); }
                return;
            }
            if stop_list && (self.tag[n] == "ul" || self.tag[n] == "ol") { return; }
            i -= 1;
        }
    }
    // a start tag; i is the place after '<'; gives the place after the tag (and after the raw text of script / style)
    i64 start_tag(self, String s, i64 i) {
        i64 a = i;
        while i < s.len && !html_space(s[i]) && s[i] != '>' && s[i] != '/' { i += 1; }
        String name = html_lower(s, a, i);
        if name == "p" { self.close("p", false); }
        if name == "li" { self.close("li", true); }
        i64 n = self.add(1, name, "");
        while i < s.len && s[i] != '>' {
            if html_space(s[i]) || s[i] == '/' { i += 1; continue; }
            i64 b = i;
            i += 1;
            while i < s.len && !html_space(s[i]) && s[i] != '=' && s[i] != '>' && s[i] != '/' { i += 1; }
            String key = html_lower(s, b, i);
            String value = "";
            while i < s.len && html_space(s[i]) { i += 1; }
            if i < s.len && s[i] == '=' {
                i += 1;
                while i < s.len && html_space(s[i]) { i += 1; }
                if i < s.len && (s[i] == '"' || s[i] == 39) {
                    char q = s[i];
                    i += 1;
                    i64 v = i;
                    while i < s.len && s[i] != q { i += 1; }
                    value = html_decode(s, v, i);
                    if i < s.len { i += 1; }
                } else {
                    i64 v = i;
                    while i < s.len && !html_space(s[i]) && s[i] != '>' { i += 1; }
                    value = html_decode(s, v, i);
                }
            }
            bool seen = false;                               // the first of two equal names counts
            for k = self.afrom[n] < self.aname.len; k++ { if self.aname[k] == key { seen = true; } }
            if !seen {
                self.aname.push(key + "");
                self.aval.push(value + "");
                self.acount[n] += 1;
            }
        }
        if i < s.len { i += 1; }
        if html_void(name) { return i; }
        if name == "script" || name == "style" {
            String stop = "</" + name;
            i64 e = i;
            while e < s.len && !html_at(s, e, stop) { e += 1; }
            if e > i {
                String raw = s.slice(i, e) + "";
                self.open.push(n);
                self.add(2, "", raw);
                self.open.pop();
            }
            while e < s.len && s[e] != '>' { e += 1; }
            if e < s.len { e += 1; }
            return e;
        }
        if self.open.len > 256 { self.too_deep = true; }
        else { self.open.push(n); }
        return i;
    }
    static Html parse(String s) {
        Html d;
        d.kind = arr(64); d.tag = arr(64); d.data = arr(64); d.parent = arr(64);
        d.first = arr(64); d.next = arr(64); d.last = arr(64); d.afrom = arr(64); d.acount = arr(64);
        d.aname = arr(16); d.aval = arr(16); d.open = arr(32);
        d.too_deep = false;
        d.add(0, "", "");
        d.open.push(0);
        i64 i = 0;
        i64 from = 0;               // where the text that is not yet stored begins
        while i < s.len {
            i64 c = 0;
            if i + 1 < s.len { c = s[i + 1]; }
            bool markup = s[i] == '<' && (html_letter(c) || c == '/' || c == '!' || c == '?');
            if !markup { i += 1; continue; }
            if i > from { d.add(2, "", html_decode(s, from, i)); }
            if html_at(s, i, "<!--") {
                i64 e = i + 4;
                String close_mark = "-->";
                while e < s.len && !html_at(s, e, close_mark) { e += 1; }
                d.add(3, "", s.slice(i + 4, e) + "");
                i = e + 3;
            } else if c == '!' || c == '?' {                  // <!doctype ...> is skipped
                while i < s.len && s[i] != '>' { i += 1; }
                i += 1;
            } else if c == '/' {
                i64 a = i + 2;
                i64 e = a;
                while e < s.len && !html_space(s[e]) && s[e] != '>' { e += 1; }
                String name = html_lower(s, a, e);
                if name.len > 0 { d.close(name, false); }
                while e < s.len && s[e] != '>' { e += 1; }
                i = e + 1;
            } else {
                i = d.start_tag(s, i + 1);
            }
            if i > s.len { i = s.len; }
            from = i;
        }
        if s.len > from { d.add(2, "", html_decode(s, from, s.len)); }
        return d;
    }
    static i64[] children(Html^ d, i64 node) {
        i64[] out = arr(4);
        if node < 0 || node >= d^.kind.len { return out; }
        i64 n = d^.first[node];
        while n >= 0 { out.push(n); n = d^.next[n]; }
        return out;
    }
    static i64 find_attr(Html^ d, i64 node, String name) {
        if node < 0 || node >= d^.kind.len { return 0 - 1; }
        for k = d^.afrom[node] < d^.afrom[node] + d^.acount[node]; k++ { if d^.aname[k] == name { return k; } }
        return 0 - 1;
    }
    static bool has_attr(Html^ d, i64 node, String name) { return Html::find_attr(d, node, name) >= 0; }
    static String attr(Html^ d, i64 node, String name) {
        i64 k = Html::find_attr(d, node, name);
        if k < 0 { return ""; }
        return d^.aval[k] + "";
    }
    // all the text under a node (comments are left out; the text of script and style is in)
    static String text(Html^ d, i64 node) {
        String out = "";
        if node < 0 || node >= d^.kind.len { return out; }
        i64 n = node;
        while true {
            if d^.kind[n] == 2 { out += d^.data[n]; }
            if d^.first[n] >= 0 { n = d^.first[n]; continue; }
            while n != node && d^.next[n] < 0 { n = d^.parent[n]; }
            if n == node { break; }
            n = d^.next[n];
        }
        return out;
    }
    void free(self) {
        self.kind.free();
        self.tag.free();
        self.data.free();
        self.parent.free();
        self.first.free();
        self.next.free();
        self.last.free();
        self.afrom.free();
        self.acount.free();
        self.aname.free();
        self.aval.free();
        self.open.free();
    }
}
