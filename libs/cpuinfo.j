// cpuinfo 0.2.0 -- what CPU the program runs on, from /proc/cpuinfo (Linux, WSL, Android).   #import <cpuinfo>   (license: MPL-2.0)
//   using Cpuinfo;   // the short form: then write the calls without Cpuinfo::   (the full form Cpuinfo::name(...) always works)
//   needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
//   Cpuinfo c = Cpuinfo::read();            // c.ok false: the file could not be read or had no processor line
//   Cpuinfo c = Cpuinfo::parse(text);
//   c.arch ("x86_64", "aarch64" or ""), c.vendor, c.model, c.cores, c.features, c.implementer, c.part
//   Cpuinfo::has(@c, "avx2")      Cpuinfo::arm_name(0x41, 0xd05)   // "Cortex-A55"
//   arch is a guess from the text: x86_64 when the flags have "lm", aarch64 when "CPU architecture" is 8.
//   Only the first processor's values are kept (on a phone with two kinds of cores, only the first kind). Other lines, "Serial" too, are not kept.
//   0.2.0: a Cpuinfo frees itself (it moves when passed by value: has() takes a pointer).
//   The ARM codes are those of https://github.com/torvalds/linux/blob/master/arch/arm64/include/asm/cputype.h ; anything else is "unknown".
#import <stdlib>

// "0xd05" or "65" to a number
i64 cpuinfo_number(String s) {
    i64 base = 10;
    i64 from = 0;
    if s.len > 2 && s[0] == '0' && s[1] == 'x' { base = 16; from = 2; }
    i64 n = 0;
    for i = from < s.len; i++ {
        i64 c = s[i];
        i64 d = 99;
        if c >= '0' && c <= '9' { d = c - '0'; }
        if c >= 'a' && c <= 'f' { d = c - 'a' + 10; }
        if c >= 'A' && c <= 'F' { d = c - 'A' + 10; }
        if d >= base || n > 1000000 { return 0; }
        n = n * base + d;
    }
    return n;
}

struct Cpuinfo {
    bool ok;
    String arch;
    String vendor;
    String model;
    i64 cores;
    String[] features;
    i64 implementer;
    i64 part;
    bool made;                 // false for a value that was moved away

    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.arch.free(); self.vendor.free(); self.model.free();
        for i = 0 < self.features.len; i++ { self.features[i].free(); }
        self.features.free();
    }

    static Cpuinfo parse(String text) {
        Cpuinfo c;
        c.ok = false;
        c.made = true;
        c.arch = "";
        c.vendor = "";
        c.model = "";
        c.cores = 0;
        c.features = arr(8);
        c.implementer = 0;
        c.part = 0;
        i64 version = 0;
        String[] lines = text.split("\n");
        for i = 0 < lines.len; i++ {
            String l = lines[i] + "";
            i64 colon = l.find(":");
            if colon < 0 { continue; }
            String k = l.slice(0, colon).trim() + "";
            String v = l.slice(colon + 1, l.len).trim() + "";
            if k == "processor" { c.cores += 1; }
            else if k == "vendor_id" && c.vendor.len == 0 { c.vendor = v + ""; }
            else if (k == "model name" || k == "Processor") && c.model.len == 0 { c.model = v + ""; }
            else if k == "CPU implementer" && c.implementer == 0 { c.implementer = cpuinfo_number(v); }
            else if k == "CPU part" && c.part == 0 { c.part = cpuinfo_number(v); }
            else if k == "CPU architecture" && version == 0 { version = cpuinfo_number(v); }
            else if (k == "flags" || k == "Features") && c.features.len == 0 {
                String[] w = v.split(" ");
                for j = 0 < w.len; j++ { if w[j].len > 0 { c.features.push(w[j] + ""); } }
            }
        }
        if version == 8 { c.arch = "aarch64"; }
        for j = 0 < c.features.len; j++ { if c.features[j] == "lm" { c.arch = "x86_64"; } }
        if c.implementer == 65 && c.vendor.len == 0 { c.vendor = "ARM"; }
        c.ok = c.cores > 0;
        return c;
    }
    static Cpuinfo read() {
        Result<String, Error> r = Fs::read_text("/proc/cpuinfo");
        if !r.is_ok() { return Cpuinfo::parse(""); }
        String s = "";
        switch r { Result::Ok(v): { s = v; } Result::Err(e): { } }
        return Cpuinfo::parse(s);
    }
    static bool has(Cpuinfo^ info, String feature) {
        for i = 0 < info^.features.len; i++ { if info^.features[i] == feature { return true; } }
        return false;
    }
    static String arm_name(i64 implementer, i64 part) {
        if implementer != 65 { return "unknown"; }
        if part == 3331 { return "Cortex-A53"; }   // 0xd03
        if part == 3333 { return "Cortex-A55"; }   // 0xd05
        if part == 3335 { return "Cortex-A57"; }   // 0xd07
        if part == 3336 { return "Cortex-A72"; }   // 0xd08
        if part == 3337 { return "Cortex-A73"; }   // 0xd09
        if part == 3338 { return "Cortex-A75"; }   // 0xd0a
        if part == 3339 { return "Cortex-A76"; }   // 0xd0b
        if part == 3341 { return "Cortex-A77"; }   // 0xd0d
        if part == 3393 { return "Cortex-A78"; }   // 0xd41
        if part == 3396 { return "Cortex-X1"; }    // 0xd44
        if part == 3398 { return "Cortex-A510"; }  // 0xd46
        if part == 3399 { return "Cortex-A710"; }  // 0xd47
        if part == 3400 { return "Cortex-X2"; }    // 0xd48
        return "unknown";
    }
}
