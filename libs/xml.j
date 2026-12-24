// xml 0.1.0 -- XML: read a document into a tree of elements and text (entities, CDATA, namespaces by prefix), look things up, and write XML with the escaping done for you.   #import <xml>   (license: MPL-2.0)
//   using Xml;   // the short form: then write the calls without Xml::   (the full form Xml::name(...) always works)
//   XmlDoc d = Xml::parse("<a x=\"1\"><b>hi &amp; bye</b></a>");   if !d.ok { jerr << d.error << "\n"; return; }
//   i64 a = d.root();   d.name(a)   d.attr(a, "x")   i64 b = d.child(a, "b");   d.text_of(b)       // "a" "1" ... "hi & bye"
//   i64 n = d.first(a);   while n >= 0 { ... n = d.next(n); }       // the children in order: d.is_text(n) tells text from an element
//   d.ns_uri(n)   d.local(n)   d.prefix(n)   d.attr_count(n)   d.attr_name(n, i)   d.attr_value(n, i)   d.has_attr(n, "x")   d.parent(n)   d.line(n)
//   XmlWriter w = Xml::writer();   w.start("a");  w.attr("x", "1");  w.start("b");  w.text("hi & bye");  w.end();  w.end();   String xml = w.take();      // <a x="1"><b>hi &amp; bye</b></a>
// What is read: UTF-8 (a BOM is skipped; a declaration of another encoding is refused), the declaration, comments and processing instructions (skipped), CDATA (joined with the text around it), the five entities and the number
// forms (&#10; &#x1F600;), attribute values (tabs and new lines become spaces, as the standard says), line ends (CRLF and CR become LF), a DOCTYPE (skipped as a whole: its entities are NOT defined, a reference to one is an error,
// so there is no entity bomb). Checked: tags match, one root, no duplicate attribute, no '<' in an attribute, only a space around the root, depth at most 256, names are well formed. Not here: validation against a DTD or a schema,
// other encodings, XPath, a streaming reader. Prefixes are kept as written (`a:b`); ns_uri(n) finds the namespace of a name by the xmlns attributes of the element and its parents.
#import <stdlib>
#import <utf8>

struct XmlText {
    static bool valid_utf8(String s) {
        i64 i = 0;
        while i < s.len {
            i64 c = s[i] & 255;
            i64 n = 0;
            i64 lo = 0;
            if c < 128 { i += 1; continue; }
            else if c >= 194 && c <= 223 { n = 1; lo = 128; }
            else if c >= 224 && c <= 239 { n = 2; lo = 2048; }
            else if c >= 240 && c <= 244 { n = 3; lo = 65536; }
            else { return false; }
            if i + n >= s.len { return false; }
            i64 cp = c & (127 >> (n + 1));
            for k = 1 < n + 1; k++ { i64 d = s[i + k] & 255; if (d & 192) != 128 { return false; } cp = (cp << 6) | (d & 63); }
            if cp < lo || cp > 1114111 || (cp >= 55296 && cp <= 57343) { return false; }
            i += n + 1;
        }
        return true;
    }
    static String escape_text(String s) {
        String o = "";
        for i = 0 < s.len; i++ { char c = s[i]; if c == '&' { o.append("&amp;"); } else if c == '<' { o.append("&lt;"); } else if c == '>' { o.append("&gt;"); } else if c == '\r' { o.append("&#13;"); } else { o.push(c); } }
        return o;
    }
    static String escape_attr(String s) {
        String o = "";
        for i = 0 < s.len; i++ {
            char c = s[i];
            if c == '&' { o.append("&amp;"); } else if c == '<' { o.append("&lt;"); } else if c == '"' { o.append("&quot;"); } else if c == '\n' { o.append("&#10;"); } else if c == '\r' { o.append("&#13;"); } else if c == '\t' { o.append("&#9;"); } else { o.push(c); }
        }
        return o;
    }
}

struct XmlDoc {
    String src;
    i64 pos;
    bool ok;
    String error;
    bool made;
    i64[] kind;                // 0 element, 1 text
    String[] nm;               // the name of an element
    String[] tx;               // the text of a text node
    i64[] par;
    i64[] fst;
    i64[] lst;
    i64[] nxt;
    i64[] at;                  // the first attribute of an element in an / av
    i64[] atn;                 // how many
    i64[] ln;                  // the line where the element starts
    String[] an;
    String[] av;

    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.src.free(); self.error.free();
        for i = 0 < self.nm.len; i++ { self.nm[i].free(); self.tx[i].free(); }
        for i = 0 < self.an.len; i++ { self.an[i].free(); self.av[i].free(); }
        self.kind.free(); self.nm.free(); self.tx.free(); self.par.free(); self.fst.free(); self.lst.free(); self.nxt.free(); self.at.free(); self.atn.free(); self.ln.free(); self.an.free(); self.av.free();
    }
    bool fail(self, String why) {
        if self.ok { self.ok = false; self.error = why + " (line " + stg(self.line_at(self.pos)) + ")"; }
        return false;
    }
    i64 line_at(self, i64 p) { i64 n = 1; i64 e = p; if e > self.src.len { e = self.src.len; } for i = 0 < e; i++ { if self.src[i] == '\n' { n += 1; } } return n; }
    // ---- the tree
    i64 root(self) { for i = 0 < self.kind.len; i++ { if self.kind[i] == 0 && self.par[i] < 0 { return i; } } return 0 - 1; }
    bool is_text(self, i64 n) { return self.kind[n] == 1; }
    String name(self, i64 n) { return self.nm[n] + ""; }
    String text(self, i64 n) { return self.tx[n] + ""; }
    i64 first(self, i64 n) { return self.fst[n]; }
    i64 next(self, i64 n) { return self.nxt[n]; }
    i64 parent(self, i64 n) { return self.par[n]; }
    i64 line(self, i64 n) { return self.ln[n]; }
    i64 attr_count(self, i64 n) { return self.atn[n]; }
    String attr_name(self, i64 n, i64 i) { return self.an[self.at[n] + i] + ""; }
    String attr_value(self, i64 n, i64 i) { return self.av[self.at[n] + i] + ""; }
    bool has_attr(self, i64 n, String name) { for i = 0 < self.atn[n]; i++ { if self.an[self.at[n] + i] == name { return true; } } return false; }
    String attr(self, i64 n, String name) { for i = 0 < self.atn[n]; i++ { if self.an[self.at[n] + i] == name { return self.av[self.at[n] + i] + ""; } } return ""; }
    // the first child element with this name, or -1
    i64 child(self, i64 n, String name) { i64 c = self.fst[n]; while c >= 0 { if self.kind[c] == 0 && self.nm[c] == name { return c; } c = self.nxt[c]; } return 0 - 1; }
    i64 child_count(self, i64 n) { i64 k = 0; i64 c = self.fst[n]; while c >= 0 { if self.kind[c] == 0 { k += 1; } c = self.nxt[c]; } return k; }
    // all the text inside a node, in order
    String text_of(self, i64 n) {
        if self.kind[n] == 1 { return self.tx[n] + ""; }
        String o = "";
        i64 c = self.fst[n];
        while c >= 0 { o.append(self.text_of(c)); c = self.nxt[c]; }
        return o;
    }
    String prefix(self, i64 n) { String s = self.nm[n] + ""; i64 k = s.find(":"); if k < 0 { return ""; } return s.slice(0, k); }
    String local(self, i64 n) { String s = self.nm[n] + ""; i64 k = s.find(":"); if k < 0 { return s; } return s.slice(k + 1, s.len); }
    // the namespace of the name of an element: "" when there is none
    String ns_uri(self, i64 n) {
        String p = self.prefix(n);
        String want = "xmlns";
        if p.len > 0 { want = "xmlns:" + p; }
        i64 e = n;
        while e >= 0 {
            if self.kind[e] == 0 && self.has_attr(e, want) { return self.attr(e, want); }
            e = self.par[e];
        }
        return "";
    }
    // ---- the parser
    i64 add(self, i64 kind, String name, String text, i64 parent) {
        if kind == 1 && parent >= 0 && self.lst[parent] >= 0 && self.kind[self.lst[parent]] == 1 {
            self.tx[self.lst[parent]].append(text);
            return self.lst[parent];
        }
        self.kind.push(kind); self.nm.push(name + ""); self.tx.push(text + ""); self.par.push(parent); self.fst.push(0 - 1); self.lst.push(0 - 1); self.nxt.push(0 - 1); self.at.push(0); self.atn.push(0); self.ln.push(self.line_at(self.pos));
        i64 n = self.kind.len - 1;
        if parent >= 0 {
            if self.lst[parent] < 0 { self.fst[parent] = n; } else { self.nxt[self.lst[parent]] = n; }
            self.lst[parent] = n;
        }
        return n;
    }
    bool at_str(self, String s) { if self.pos + s.len > self.src.len { return false; } for i = 0 < s.len; i++ { if self.src[self.pos + i] != s[i] { return false; } } return true; }
    bool is_space(self, char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r'; }
    void skip_ws(self) { while self.pos < self.src.len && self.is_space(self.src[self.pos]) { self.pos += 1; } }
    bool name_start(self, char c) { i64 b = c & 255; return (b >= 65 && b <= 90) || (b >= 97 && b <= 122) || b == 95 || b == 58 || b >= 128; }
    bool name_char(self, char c) { i64 b = c & 255; return self.name_start(c) || (b >= 48 && b <= 57) || b == 45 || b == 46; }
    String read_name(self) {
        if self.pos >= self.src.len || !self.name_start(self.src[self.pos]) { self.fail("a name was expected"); return ""; }
        i64 s = self.pos;
        while self.pos < self.src.len && self.name_char(self.src[self.pos]) { self.pos += 1; }
        return self.src.slice(s, self.pos);
    }
    // a processing instruction after "<?": skipped; the target "xml" is only for the declaration at the very start
    bool skip_pi(self) {
        self.pos += 2;
        String target = self.read_name();
        if !self.ok { return false; }
        if target.lower() == "xml" { return self.fail("an XML declaration is only allowed at the start"); }
        return self.skip_to("?>", "a processing instruction");
    }
    // skips up to and including `end`; false (and the error) when it is not found
    bool skip_to(self, String end, String what) {
        while self.pos < self.src.len { if self.at_str(end) { self.pos += end.len; return true; } self.pos += 1; }
        return self.fail("the data ends inside " + what);
    }
    // the text of raw with the references replaced and the line ends normalised; attr: tabs and new lines become spaces
    String decode(self, String raw, bool attr) {
        String o = "";
        i64 i = 0;
        while i < raw.len {
            char c = raw[i];
            if c == '\r' {
                if i + 1 < raw.len && raw[i + 1] == '\n' { i += 1; }
                if attr { o.push(' '); } else { o.push('\n'); }
                i += 1;
                continue;
            }
            if attr && (c == '\n' || c == '\t') { o.push(' '); i += 1; continue; }
            if (c & 255) < 32 && c != '\t' && c != '\n' { self.fail("a control character that XML does not allow"); return ""; }
            if c != '&' { o.push(c); i += 1; continue; }
            i64 semi = i + 1;
            while semi < raw.len && raw[semi] != ';' && semi - i < 12 { semi += 1; }
            if semi >= raw.len || raw[semi] != ';' { self.fail("a '&' that is not a reference"); return ""; }
            String ref = raw.slice(i + 1, semi);
            i = semi + 1;
            if ref == "lt" { o.push('<'); } else if ref == "gt" { o.push('>'); } else if ref == "amp" { o.push('&'); } else if ref == "quot" { o.push('"'); } else if ref == "apos" { o.push('\''); }
            else if ref.len > 1 && ref[0] == '#' {
                i64 cp = 0;
                bool good = true;
                i64 from = 1;
                i64 base = 10;
                if ref[1] == 'x' { from = 2; base = 16; }
                if from >= ref.len { good = false; }
                for k = from < ref.len; k++ {
                    i64 b = ref[k] & 255;
                    i64 dv = 0 - 1;
                    if b >= 48 && b <= 57 { dv = b - 48; } else if base == 16 && b >= 97 && b <= 102 { dv = b - 87; } else if base == 16 && b >= 65 && b <= 70 { dv = b - 55; }
                    if dv < 0 { good = false; break; }
                    cp = cp * base + dv;
                    if cp > 1114111 { good = false; break; }
                }
                if !good || cp == 0 || (cp < 32 && cp != 9 && cp != 10 && cp != 13) || (cp >= 55296 && cp <= 57343) || cp == 65534 || cp == 65535 { self.fail("a character reference that is not allowed"); return ""; }
                o.append(Utf8::encode(cp));
            } else { self.fail("an undefined entity &" + ref + ";"); return ""; }
        }
        return o;
    }
    bool parse_attrs(self, i64 el) {
        self.at[el] = self.an.len;
        while true {
            i64 before = self.pos;
            self.skip_ws();
            if self.pos >= self.src.len { return self.fail("the data ends inside a tag"); }
            char c = self.src[self.pos];
            if c == '>' || c == '/' { return true; }
            if self.pos == before { return self.fail("a space was expected between attributes"); }
            String an = self.read_name();
            if !self.ok { return false; }
            self.skip_ws();
            if self.pos >= self.src.len || self.src[self.pos] != '=' { return self.fail("'=' was expected after the attribute " + an); }
            self.pos += 1;
            self.skip_ws();
            if self.pos >= self.src.len || (self.src[self.pos] != '"' && self.src[self.pos] != '\'') { return self.fail("a quote was expected after the attribute " + an); }
            char q = self.src[self.pos];
            self.pos += 1;
            i64 s = self.pos;
            while self.pos < self.src.len && self.src[self.pos] != q { if self.src[self.pos] == '<' { return self.fail("'<' inside an attribute value"); } self.pos += 1; }
            if self.pos >= self.src.len { return self.fail("the data ends inside an attribute value"); }
            String raw = self.src.slice(s, self.pos);
            self.pos += 1;
            for k = 0 < self.atn[el]; k++ { if self.an[self.at[el] + k] == an { return self.fail("the attribute " + an + " is given twice"); } }
            String v = self.decode(raw, true);
            if !self.ok { return false; }
            self.an.push(an); self.av.push(v);
            self.atn[el] += 1;
        }
        return true;
    }
    bool parse_element(self, i64 parent, i64 depth) {
        if depth > 256 { return self.fail("nesting deeper than 256"); }
        self.pos += 1;                                          // the '<'
        String name = self.read_name();
        if !self.ok { return false; }
        i64 el = self.add(0, name, "", parent);
        if !self.parse_attrs(el) { return false; }
        if self.at_str("/>") { self.pos += 2; return true; }
        self.pos += 1;                                          // the '>'
        while true {
            if self.pos >= self.src.len { return self.fail("the data ends inside <" + name + ">"); }
            if self.at_str("</") {
                self.pos += 2;
                String cn = self.read_name();
                if !self.ok { return false; }
                if cn != name { return self.fail("</" + cn + "> closes <" + name + ">"); }
                self.skip_ws();
                if self.pos >= self.src.len || self.src[self.pos] != '>' { return self.fail("'>' was expected"); }
                self.pos += 1;
                return true;
            }
            if self.at_str("<!--") { self.pos += 4; i64 s = self.pos; if !self.skip_to("-->", "a comment") { return false; } if self.src.slice(s, self.pos - 3).find("--") >= 0 { return self.fail("'--' inside a comment"); } continue; }
            if self.at_str("<![CDATA[") {
                self.pos += 9;
                i64 s = self.pos;
                if !self.skip_to("]]>", "CDATA") { return false; }
                String raw = self.src.slice(s, self.pos - 3);
                String t = "";
                i64 k = 0;
                while k < raw.len { if (raw[k] & 255) < 32 && raw[k] != '\t' && raw[k] != '\n' && raw[k] != '\r' { return self.fail("a control character that XML does not allow"); } if raw[k] == '\r' { if k + 1 < raw.len && raw[k + 1] == '\n' { k += 1; } t.push('\n'); } else { t.push(raw[k]); } k += 1; }
                if t.len > 0 { self.add(1, "", t, el); }
                continue;
            }
            if self.at_str("<?") { if !self.skip_pi() { return false; } continue; }
            if self.src[self.pos] == '<' { if !self.parse_element(el, depth + 1) { return false; } continue; }
            i64 s = self.pos;
            while self.pos < self.src.len && self.src[self.pos] != '<' { self.pos += 1; }
            String raw = self.src.slice(s, self.pos);
            if raw.find("]]>") >= 0 { return self.fail("']]>' in the text"); }
            String t = self.decode(raw, false);
            if !self.ok { return false; }
            if t.len > 0 { self.add(1, "", t, el); }
        }
        return true;
    }
    // comments, processing instructions, a DOCTYPE and spaces around the root
    bool misc(self, bool allow_doctype) {
        while true {
            self.skip_ws();
            if self.at_str("<!--") { self.pos += 4; if !self.skip_to("-->", "a comment") { return false; } continue; }
            if self.at_str("<?") { if !self.skip_pi() { return false; } continue; }
            bool doctype = self.at_str("<!DOCTYPE");
            if allow_doctype && doctype {
                i64 depth = 0;
                self.pos += 9;
                while self.pos < self.src.len {
                    char c = self.src[self.pos];
                    if c == '[' { depth += 1; } else if c == ']' { depth -= 1; } else if c == '>' && depth <= 0 { break; }
                    self.pos += 1;
                }
                if self.pos >= self.src.len { return self.fail("the data ends inside the DOCTYPE"); }
                self.pos += 1;
                continue;
            }
            return true;
        }
        return true;
    }
    bool run(self) {
        if !XmlText::valid_utf8(self.src) { return self.fail("the data is not valid UTF-8"); }
        if self.at_str("\xef\xbb\xbf") { self.pos += 3; }
        bool has_decl = false;
        if self.at_str("<?xml") && self.pos + 5 < self.src.len { has_decl = self.is_space(self.src[self.pos + 5]); }
        if has_decl {
            i64 s = self.pos;
            self.pos += 2;
            if !self.skip_to("?>", "the declaration") { return false; }
            String decl = self.src.slice(s, self.pos);
            i64 e = decl.find("encoding");
            if e >= 0 {
                String rest = decl.slice(e, decl.len).lower();
                if rest.find("utf-8") < 0 && rest.find("utf8") < 0 { return self.fail("only UTF-8 is supported"); }
            }
        }
        if !self.misc(true) { return false; }
        if self.pos >= self.src.len || self.src[self.pos] != '<' { return self.fail("the root element was expected"); }
        if !self.parse_element(0 - 1, 0) { return false; }
        if !self.misc(false) { return false; }
        if self.pos < self.src.len { return self.fail("something follows the root element"); }
        return true;
    }
}

struct XmlWriter {
    String out;
    String[] stack;
    bool open;                 // a start tag is still open: '>' not written yet
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.out.free(); for i = 0 < self.stack.len; i++ { self.stack[i].free(); } self.stack.free(); }
    void close_tag(self) { if self.open { self.out.append(">"); self.open = false; } }
    void start(self, String name) { self.close_tag(); self.out.append("<"); self.out.append(name); self.stack.push(name + ""); self.open = true; }
    // an attribute of the element just started
    void attr(self, String name, String value) { if !self.open { return; } self.out.append(" "); self.out.append(name); self.out.append("=\""); self.out.append(XmlText::escape_attr(value)); self.out.append("\""); }
    void text(self, String s) { self.close_tag(); self.out.append(XmlText::escape_text(s)); }
    void end(self) {
        if self.stack.len == 0 { return; }
        String name = self.stack[self.stack.len - 1] + "";
        self.stack[self.stack.len - 1].free();
        self.stack.pop();
        if self.open { self.out.append("/>"); self.open = false; } else { self.out.append("</"); self.out.append(name); self.out.append(">"); }
    }
    String take(self) { while self.stack.len > 0 { self.end(); } String s = self.out + ""; self.out.clear(); return s; }
}

struct Xml {
    static XmlDoc parse(String src) {
        XmlDoc d;
        d.src = src + ""; d.pos = 0; d.ok = true; d.error = ""; d.made = true;
        d.kind = arr(16); d.nm = arr(16); d.tx = arr(16); d.par = arr(16); d.fst = arr(16); d.lst = arr(16); d.nxt = arr(16); d.at = arr(16); d.atn = arr(16); d.ln = arr(16); d.an = arr(8); d.av = arr(8);
        d.run();
        return d;
    }
    static XmlWriter writer() { XmlWriter w; w.out = ""; w.stack = arr(8); w.open = false; w.made = true; return w; }
    static String escape_text(String s) { return XmlText::escape_text(s); }
    static String escape_attr(String s) { return XmlText::escape_attr(s); }
}
