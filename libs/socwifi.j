// socwifi 0.1.0 -- the WiFi networks around you: a scan, with the strength, the channel and the kind of security of each.   #import <socwifi>   (license: MPL-2.0)
//   using Socwifi;   // the short form: then write the calls without Socwifi::   (the full form Socwifi::name(...) always works)
//   Socwifi w = Socwifi::scan();
//   if !w.ok() { jout << w.why() << "\n"; }
//   for i = 0 < w.count(); i++ { jout << w.ssid(i) << "  " << w.dbm(i) << " dBm  ch " << w.channel(i) << "  " << w.security(i) << "\n"; }
//   w.strongest()                           // the number of the strongest network, -1 when there is none
// It works inside the app cmf (the app has the permission of the phone: Android lets only an app scan) and on Linux where nmcli is (NetworkManager). Each way is tried in that
// order; when none works, ok() is false and why() says in words what is needed. The reading of the answers is its own function (parse_app, parse_nmcli) so that it is tested
// without a radio. A network that has no name (a hidden one) has the ssid "". The strength is in dBm (-30 very strong .. -90 very weak).
#import <stdlib>
#import <exapi>

struct Socwifi {
    String[] ss;                // the names
    String[] bs;                // the addresses of the access points (BSSID)
    String[] sc;                // the words about security as they came (WPA2-PSK, [WPA2-PSK-CCMP][ESS] ...)
    i64[] dbm_;                 // the strength in dBm
    i64[] mhz_;                 // the frequency in MHz
    String err;                 // "" when the scan worked; else why not

    void free(self) { self.ss.free(); self.bs.free(); self.sc.free(); self.dbm_.free(); self.mhz_.free(); self.err.free(); }

    static Socwifi empty() {
        Socwifi w;
        w.ss = arr(8); w.bs = arr(8); w.sc = arr(8); w.dbm_ = arr(8); w.mhz_ = arr(8); w.err = "";
        return w;
    }

    // a whole number from a text ("-61", " 2412 "); `fallback` when it is not one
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

    fnv add(self, String ssid, String bssid, i64 dbm, i64 mhz, String caps) {
        self.ss.push(ssid + ""); self.bs.push(bssid + ""); self.sc.push(caps + ""); self.dbm_.push(dbm); self.mhz_.push(mhz);
    }

    // the lines that the app cmf gives:  SSID|BSSID|dBm|MHz|SECURITY  (a line with fewer than 5 parts is skipped)
    static Socwifi parse_app(String text) {
        Socwifi w = Socwifi::empty();
        String[] ls = text.split("\n");
        for i = 0 < ls.len; i++ {
            String[] f = ls[i].split("|");
            if f.len < 5 { continue; }
            w.add(f[0] + "", f[1] + "", Socwifi::num(f[2] + "", 0), Socwifi::num(f[3] + "", 0), f[4] + "");
        }
        return w;
    }

    // the lines of  nmcli -t -f SSID,BSSID,SIGNAL,FREQ,SECURITY dev wifi list  (the colons inside a BSSID are written \: ; the signal is a percent: 0..100 % = -100..-50 dBm)
    static Socwifi parse_nmcli(String text) {
        Socwifi w = Socwifi::empty();
        String[] ls = text.split("\n");
        for i = 0 < ls.len; i++ {
            String l = ls[i].replace("\\:", "~") + "";
            String[] f = l.split(":");
            if f.len < 5 { continue; }
            i64 pct = Socwifi::num(f[2] + "", 0);
            String fr = (f[3] + "").replace(" MHz", "") + "";
            w.add(f[0] + "", (f[1] + "").replace("~", ":") + "", pct / 2 - 100, Socwifi::num(fr, 0), f[4] + "");
        }
        return w;
    }

    // true when the program is on the machine (the shell finds it)
    static bool have(String prog) {
        String[] a = arr(4);
        a.push("-c"); a.push("command -v " + prog);
        Result<String, Error> r = Proc::output("sh", a);
        if !r.is_ok() { return false; }
        return r.take().trim().len > 0;
    }

    // look around: the app cmf first, then nmcli
    static Socwifi scan() {
        if Ex::inside() {
            ExResult r = Ex::ask1("wifi");
            if r.ok { return Socwifi::parse_app(r.text + ""); }
            Socwifi bad = Socwifi::empty();
            bad.err = "the app cmf could not scan the WiFi: " + r.text;
            return bad;
        }
        if !Socwifi::have("nmcli") {
            Socwifi none = Socwifi::empty();
            none.err = "a WiFi scan needs the app cmf (the phone lets only an app scan) or nmcli (NetworkManager on Linux); neither is here";
            return none;
        }
        String[] a = arr(8);
        a.push("-t"); a.push("-f"); a.push("SSID,BSSID,SIGNAL,FREQ,SECURITY"); a.push("dev"); a.push("wifi"); a.push("list");
        switch Proc::output("nmcli", a) {
            Result::Ok(t): { return Socwifi::parse_nmcli(t); }
            Result::Err(e): {
                Socwifi bad = Socwifi::empty();
                bad.err = "nmcli did not scan: " + e.message;
                return bad;
            }
        }
    }

    bool ok(self) { return self.err.len == 0; }
    String why(self) { return self.err + ""; }
    i64 count(self) { return self.ss.len; }
    String ssid(self, i64 i) { return self.ss[i] + ""; }
    String bssid(self, i64 i) { return self.bs[i] + ""; }
    i64 dbm(self, i64 i) { return self.dbm_[i]; }
    i64 mhz(self, i64 i) { return self.mhz_[i]; }
    String caps(self, i64 i) { return self.sc[i] + ""; }

    // the number of the channel (IEEE 802.11: 2.4 GHz 1..14, 5 GHz 32..177, 6 GHz 1..233); 0 when the frequency is none of them
    static i64 channel_of(i64 mhz) {
        if mhz == 2484 { return 14; }
        if mhz >= 2412 && mhz <= 2472 { return (mhz - 2407) / 5; }
        if mhz >= 5160 && mhz <= 5885 { return (mhz - 5000) / 5; }
        if mhz >= 5955 && mhz <= 7115 { return (mhz - 5950) / 5; }
        return 0;
    }
    i64 channel(self, i64 i) { return Socwifi::channel_of(self.mhz_[i]); }

    // "open", "WEP", "WPA", "WPA2" or "WPA3" from the words about security (the best one that is named)
    static String security_of(String caps) {
        if caps.contains("WPA3") || caps.contains("SAE") { return "WPA3"; }
        if caps.contains("WPA2") || caps.contains("RSN") { return "WPA2"; }
        if caps.contains("WPA") { return "WPA"; }
        if caps.contains("WEP") { return "WEP"; }
        return "open";
    }
    String security(self, i64 i) { return Socwifi::security_of(self.sc[i]); }

    // the number of the strongest network (the largest dBm); -1 when there is none
    i64 strongest(self) {
        i64 best = 0 - 1;
        for i = 0 < self.dbm_.len; i++ { if best < 0 || self.dbm_[i] > self.dbm_[best] { best = i; } }
        return best;
    }
}
