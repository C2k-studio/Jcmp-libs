// errctx 0.1.0 -- say where an error happened: wrap an Error with what the program was doing, read the chain back, keep several errors together, and wait longer after each failed try.   #import <errctx>   (license: MPL-2.0)
//   using Errctx;   // the short form: then write the calls without Errctx::   (the full form Errctx::name(...) always works)
//   Error e = Errctx::wrap(@inner, "reading the settings");        // message "reading the settings: cannot open ..." ; the kind is the kind of the inner error
//   Error f = Errctx::wrap(@e, "starting");                        // "starting: reading the settings: cannot open ..."
//   String[] parts = Errctx::chain(@f);   Errctx::root(@f);   Errctx::depth(@f);      // ["starting", "reading the settings", "cannot open ..."]   the last part   3
//   Errctx::kind_name(e.kind)                                      // "NotFound" ...   Errctx::is_kind(@e, ErrorKind::NotFound)
//   Result<i64, Error> r = Errctx::context(some_result, "loading the world");     // an Err gets the context, an Ok stays (a Result<i64, Error>; the same for Result<String, Error>: Errctx::context_text)
//   Errors all = Errors::make();   all.add(Error::make(ErrorKind::Io, "disk"));   // add takes the Error (it moves: pass a call or a variable you do not use again)   all.add(e2);   all.count();   all.summary();     // many errors of a batch: "2 errors: first; second"
//   Errctx::backoff_ms(attempt, 100, 5000)                        // how long to wait before try number `attempt` (0 first): 100, 200, 400 ... at most 5000 (doubling; no random part, so a test can know it)
// The chain is made by the separator ": " (a colon and a space): a message that has ": " inside it is cut there by chain() and depth(): write messages without it when you will read the chain back. The Error of the standard library
// (kind, message) is not changed; these are calls on it. An Error frees its message, so the calls that only read one take a pointer: Errctx::depth(@e).
#import <stdlib>

struct Errctx {
    static Error wrap(Error^ inner, String context) { return Error::make(inner^.kind, context + ": " + inner^.message); }
    static String[] chain(Error^ e) { return e^.message.split(": "); }
    static String root(Error^ e) { String[] p = e^.message.split(": "); String r = p[p.len - 1] + ""; p.free(); return r; }
    static i64 depth(Error^ e) { String[] p = e^.message.split(": "); i64 n = p.len; p.free(); return n; }
    static String kind_name(ErrorKind k) {
        if k == ErrorKind::NotFound { return "NotFound"; }
        if k == ErrorKind::Denied { return "Denied"; }
        if k == ErrorKind::Invalid { return "Invalid"; }
        if k == ErrorKind::Parse { return "Parse"; }
        if k == ErrorKind::Io { return "Io"; }
        return "Other";
    }
    static bool is_kind(Error^ e, ErrorKind k) { return e^.kind == k; }
    static Result<i64, Error> context(Result<i64, Error> r, String what) {
        switch r {
            Result::Ok(v): return Result<i64, Error>::Ok(v);
            Result::Err(e): return Result<i64, Error>::Err(Error::make(e.kind, what + ": " + e.message));
        }
        return Result<i64, Error>::Err(Error::make(ErrorKind::Other, what));
    }
    static Result<String, Error> context_text(Result<String, Error> r, String what) {
        switch r {
            Result::Ok(v): return Result<String, Error>::Ok(v);
            Result::Err(e): return Result<String, Error>::Err(Error::make(e.kind, what + ": " + e.message));
        }
        return Result<String, Error>::Err(Error::make(ErrorKind::Other, what));
    }
    // how long to wait before try number `attempt` (0 is the first try: 0 ms): base, 2 x base, 4 x base ... but at most `cap`
    static i64 backoff_ms(i64 attempt, i64 base, i64 cap) {
        if attempt <= 0 { return 0; }
        i64 w = base;
        for i = 1 < attempt; i++ { w = w * 2; if w >= cap { return cap; } }
        if w > cap { return cap; }
        return w;
    }
}

struct Errors {
    String[] msgs;
    ErrorKind first_kind;
    bool made;
    static Errors make() { Errors e; e.msgs = arr(4); e.first_kind = ErrorKind::Other; e.made = true; return e; }
    void free(self) { if !self.made { return; } self.made = false; for i = 0 < self.msgs.len; i++ { self.msgs[i].free(); } self.msgs.free(); }
    void add(self, Error e) { if self.msgs.len == 0 { self.first_kind = e.kind; } self.msgs.push(e.message + ""); }
    i64 count(self) { return self.msgs.len; }
    bool any(self) { return self.msgs.len > 0; }
    // "" when there is none; the message itself when one; "3 errors: a; b; c" for more
    String summary(self) {
        if self.msgs.len == 0 { return ""; }
        if self.msgs.len == 1 { return self.msgs[0] + ""; }
        String o = stg(self.msgs.len) + " errors: ";
        for i = 0 < self.msgs.len; i++ { if i > 0 { o.append("; "); } o.append(self.msgs[i]); }
        return o;
    }
    // one Error for the whole batch (the kind of the first one), or an Ok(0) when there is none
    Result<i64, Error> result(self) {
        if self.msgs.len == 0 { return Result<i64, Error>::Ok(0); }
        return Result<i64, Error>::Err(Error::make(self.first_kind, self.summary()));
    }
}
