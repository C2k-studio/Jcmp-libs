// socbt 0.1.0 -- the Bluetooth devices around you: a scan with the name, the address and the strength, and pair / unpair.   #import <socbt>   (license: MPL-2.0)
//   using Socbt;   // the short form: then write the calls without Socbt::   (the full form Socbt::name(...) always works)
//   Socbt b = Socbt::scan();
//   if !b.ok() { jout << b.why() << "\n"; }
//   for i = 0 < b.count(); i++ { jout << b.name(i) << "  " << b.address(i) << "  " << b.dbm(i) << " dBm  " << b.state(i) << "\n"; }
//   String answer = Socbt::pair("AA:BB:CC:00:11:22");        // the answer of the system in words
// It works inside the app cmf (the app has the Bluetooth permission of the phone) and on Linux where bluetoothctl is (BlueZ; it lists the devices that the system knows: the
// strength is 0 there). When none works, ok() is false and why() says in words what is needed. The reading of the answers is its own function (parse_app, parse_bluetoothctl)
// so that it is tested without a radio. The name of a device may be ""; the state is the word of the system (paired, bonded, new ...).
#import <stdlib>
#import <exapi>

struct Socbt {
    String[] nm;                // the names
    String[] ad;                // the addresses (AA:BB:CC:00:11:22)
    i64[] dbm_;                 // the strength in dBm (0: not known)
    String[] st;                // the state in words
    String err;                 // "" when the scan worked; else why not

    void free(self) { self.nm.free(); self.ad.free(); self.dbm_.free(); self.st.free(); self.err.free(); }

    static Socbt empty() {
        Socbt b;
        b.nm = arr(8); b.ad = arr(8); b.dbm_ = arr(8); b.st = arr(8); b.err = "";
        return b;
    }

    static i64 num(String t, i64 fallback) {
        String s = t.trim();
        if s.len == 0 { return fallback; }
        i64 k = 0;
        i64 neg = 0;
        if s[0] == '-' { neg = 1; k = 1; }
        if k >= s.len { return fallback; }
        i64 v = 0;
        while k < s.len { if s[k] < '0' || s[k] > '9' { return fallback; } v = v * 10 + (s[k] - '0'); k += 1; }
        if neg == 1 { return 0 - v; }
        return v;
    }

    fnv add(self, String name, String address, i64 dbm, String state) {
        self.nm.push(name + ""); self.ad.push(address + ""); self.dbm_.push(dbm); self.st.push(state + "");
    }

    // the lines that the app cmf gives:  NAME|ADDRESS|dBm|STATE  (a line with fewer than 4 parts is skipped)
    static Socbt parse_app(String text) {
        Socbt b = Socbt::empty();
        String[] ls = text.split("\n");
        for i = 0 < ls.len; i++ {
            String[] f = ls[i].split("|");
            if f.len < 4 { continue; }
            b.add(f[0] + "", f[1] + "", Socbt::num(f[2] + "", 0), f[3] + "");
        }
        return b;
    }

    // the lines of  bluetoothctl devices :  Device AA:BB:CC:00:11:22 Name of the device   (the name may have spaces; no strength is told)
    static Socbt parse_bluetoothctl(String text) {
        Socbt b = Socbt::empty();
        String[] ls = text.split("\n");
        for i = 0 < ls.len; i++ {
            String l = ls[i].trim() + "";
            if !l.starts_with("Device ") { continue; }
            String rest = l.slice(7, l.len) + "";
            i64 sp = rest.find(" ");
            if sp < 0 { b.add("", rest, 0, "known"); continue; }
            b.add(rest.slice(sp + 1, rest.len).trim() + "", rest.slice(0, sp) + "", 0, "known");
        }
        return b;
    }

    static bool have(String prog) {
        String[] a = arr(4);
        a.push("-c"); a.push("command -v " + prog);
        Result<String, Error> r = Proc::output("sh", a);
        if !r.is_ok() { return false; }
        return r.take().trim().len > 0;
    }

    // look around: the app cmf first, then bluetoothctl
    static Socbt scan() {
        if Ex::inside() {
            ExResult r = Ex::ask1("bluetooth");
            if r.ok { return Socbt::parse_app(r.text + ""); }
            Socbt bad = Socbt::empty();
            bad.err = "the app cmf could not scan Bluetooth: " + r.text;
            return bad;
        }
        if !Socbt::have("bluetoothctl") {
            Socbt none = Socbt::empty();
            none.err = "a Bluetooth scan needs the app cmf (the phone lets only an app use Bluetooth) or bluetoothctl (BlueZ on Linux); neither is here";
            return none;
        }
        String[] a = arr(2);
        a.push("devices");
        switch Proc::output("bluetoothctl", a) {
            Result::Ok(t): { return Socbt::parse_bluetoothctl(t); }
            Result::Err(e): {
                Socbt bad2 = Socbt::empty();
                bad2.err = "bluetoothctl did not answer: " + e.message;
                return bad2;
            }
        }
    }

    // pair with a device (or unpair); the answer of the system in words
    static String ask(String verb_app, String verb_linux, String address) {
        if Ex::inside() {
            String[] w = arr(2);
            w.push(verb_app); w.push(address + "");
            ExResult r = Ex::request(w);
            return r.text + "";
        }
        if !Socbt::have("bluetoothctl") { return "pairing needs the app cmf or bluetoothctl (BlueZ on Linux); neither is here"; }
        String[] a = arr(4);
        a.push(verb_linux); a.push(address + "");
        switch Proc::output("bluetoothctl", a) {
            Result::Ok(t): { return t.trim() + ""; }
            Result::Err(e): { return "bluetoothctl did not answer: " + e.message; }
        }
    }
    static String pair(String address) { return Socbt::ask("btpair", "pair", address); }
    static String unpair(String address) { return Socbt::ask("btunpair", "remove", address); }

    bool ok(self) { return self.err.len == 0; }
    String why(self) { return self.err + ""; }
    i64 count(self) { return self.nm.len; }
    String name(self, i64 i) { return self.nm[i] + ""; }
    String address(self, i64 i) { return self.ad[i] + ""; }
    i64 dbm(self, i64 i) { return self.dbm_[i]; }
    String state(self, i64 i) { return self.st[i] + ""; }
    // the number of the strongest device (the largest dBm; the ones with no strength are not counted); -1 when there is none
    i64 strongest(self) {
        i64 best = 0 - 1;
        for i = 0 < self.dbm_.len; i++ { if self.dbm_[i] != 0 && (best < 0 || self.dbm_[i] > self.dbm_[best]) { best = i; } }
        return best;
    }
}
