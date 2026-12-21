// test 0.1.1 -- count the cases of a test program, print ok / FAIL and the last line PASS n/n.   #import <test>   (license: MPL-2.0)
//   using Test;   // the short form: then write the calls without Test::   (the full form Test::name(...) always works)
//   needs: the jexcmp of jex-x86.tgz (2026-12-08) or newer
//   Test t = Test::make("my library");          // Test::make("my library", true): quiet, only the failures are shown
//   t.section("numbers");                        // a heading for the cases that follow
//   t.ok(a < b, "a is smaller");
//   t.eq(got, want, "sum");                      // whole numbers
//   t.eq_text(got, want, "name");                // Strings
//   t.eq_double(got, want, 0.001, "half");       // passes when |got - want| <= eps
//   return t.end();                              // from fn main(): the last line, and the exit code 0 or 1
#import <stdlib>

// a double as text with 9 digits after the point
String test_number(double x) {
    if x != x { return "nan"; }
    return Fmt::fixed(x, 9);
}

struct Test {
    String name;
    String part;          // a heading that is not printed yet
    i64 passed;
    i64 total;
    bool quiet;
    bool named;           // the name was printed

    static Test make(String name, bool quiet = false) {
        Test t;
        t.name = name + "";
        t.part = "";
        t.passed = 0;
        t.total = 0;
        t.quiet = quiet;
        t.named = false;
        return t;
    }
    // prints the name and the waiting heading, before the first line under them
    void heading(self) {
        if !self.named {
            jout << "# " << self.name << "\n";
            self.named = true;
        }
        if self.part.len > 0 {
            jout << "== " << self.part << "\n";
            self.part = "";
        }
    }
    void section(self, String name) { self.part = name + ""; }
    // counts one case; got and want are shown only when it fails
    bool note(self, bool good, String what, String got, String want) {
        self.total += 1;
        if good {
            self.passed += 1;
            if !self.quiet {
                self.heading();
                jout << "ok   " << what << "\n";
            }
        } else {
            self.heading();
            jout << "FAIL " << what << " got [" << got << "] want [" << want << "]\n";
        }
        return good;
    }
    bool ok(self, bool good, String what) { return self.note(good, what, "false", "true"); }
    bool eq(self, i64 got, i64 want, String what) { return self.note(got == want, what, stg(got), stg(want)); }
    bool eq_text(self, String got, String want, String what) { return self.note(got == want, what, got, want); }
    bool eq_double(self, double got, double want, double eps, String what) {
        double d = got - want;
        if d < 0.0 { d = 0.0 - d; }
        // got == want is for the infinities; a nan is never equal
        bool good = got == want || d <= eps;
        return self.note(good, what, test_number(got), test_number(want));
    }
    // the last line; 0 when every case passed, else 1
    i64 end(self) {
        if self.passed == self.total {
            jout << "PASS " << self.passed << "/" << self.total << "\n";
            return 0;
        }
        jout << "FAIL " << self.total - self.passed << " of " << self.total << "\n";
        return 1;
    }
    void free(self) {
        self.name.free();
        self.part.free();
    }
}
