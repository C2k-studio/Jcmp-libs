// shlex 0.1.0 -- split a command line into words the way a POSIX shell does, and quote a word so that a shell reads it back as one word.   #import <shlex>   (license: MPL-2.0)
//   using Shlex;   // the short form: then write the calls without Shlex::   (the full form Shlex::name(...) always works)
//   bool ok;  String[] w = Shlex::split("cp 'my file' \"a \\\"b\\\"\" x\\ y", @ok);     // cp | my file | a "b" | x y     (ok is false for an open quote or a lone \ at the end)
//   String q = Shlex::quote("it's here");          // 'it'"'"'s here'      a word of only safe characters (A-Z a-z 0-9 _ @ % + = : , . / -) is not changed; "" gives ''
//   String line = Shlex::join(w);                  // the words quoted and joined by one space: Shlex::split(line) gives the words back
// The rules are those of Python shlex.split (POSIX mode, no comments): the blanks are space, tab, CR, LF; 'text' keeps every character; inside "text" a \ escapes only " and \ (another \ stays);
// outside quotes a \ escapes the next character (also a blank); '' and "" make an empty word; a word is the pieces next to each other (a'b'"c" is abc). Bytes above 127 go through unchanged.
#import <stdlib>

struct Shlex {
    static bool blank(char c) { return c == ' ' || c == '\t' || c == '\r' || c == '\n'; }

    // the words of a command line; ok is false (and the words so far are returned) when a quote is not closed or the text ends with a lone \
    static String[] split(String s, bool^ ok) {
        String[] out = arr(8);
        String cur = "";
        bool started = false;                 // a word has begun (it may still be empty: '')
        i64 mode = 0;                         // 0 outside quotes, 1 in '...', 2 in "..."
        i64 i = 0;
        ok[0] = true;
        while i < s.len {
            char c = s[i];
            if mode == 1 {
                if c == '\'' { mode = 0; } else { cur.push(c); }
            } else if mode == 2 {
                if c == '"' { mode = 0; }
                else if c == '\\' {
                    if i + 1 >= s.len { ok[0] = false; return out; }
                    char n = s[i + 1];
                    if n != '"' && n != '\\' { cur.push(c); }
                    cur.push(n);
                    i += 1;
                } else { cur.push(c); }
            } else if Shlex::blank(c) {
                if started { out.push(cur + ""); cur.clear(); started = false; }
            } else if c == '\'' { mode = 1; started = true; }
            else if c == '"' { mode = 2; started = true; }
            else if c == '\\' {
                if i + 1 >= s.len { ok[0] = false; return out; }
                cur.push(s[i + 1]);
                started = true;
                i += 1;
            } else { cur.push(c); started = true; }
            i += 1;
        }
        if mode != 0 { ok[0] = false; return out; }
        if started { out.push(cur + ""); }
        return out;
    }

    static bool safe(char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')
            || c == '@' || c == '%' || c == '+' || c == '=' || c == ':' || c == ',' || c == '.' || c == '/' || c == '-' || c == '_';
    }

    // one word for a shell: unchanged when every character is safe, else inside single quotes (a ' becomes '"'"')
    static String quote(String w) {
        if w.len == 0 { return "''"; }
        bool plain = true;
        for i = 0 < w.len; i++ { if !Shlex::safe(w[i]) { plain = false; break; } }
        if plain { return w + ""; }
        String r = "'";
        for i = 0 < w.len; i++ {
            if w[i] == '\'' { r.append("'\"'\"'"); } else { r.push(w[i]); }
        }
        r.push('\'');
        return r;
    }

    static String join(String[] words) {
        String r = "";
        for i = 0 < words.len; i++ {
            if i > 0 { r.push(' '); }
            r.append(Shlex::quote(words[i]));
        }
        return r;
    }
}
