# Lesson: describe a tool once

1. `Jexcli c = Jexcli::make("mytool", "1.0.0", "what it does");`
2. `c.command("", "build", "build it");` `c.arg("build", "TARGET", true);` `c.flag("build", "output", "o", "FILE", "where");`
3. `JexcliResult r = c.parse(Env::args());`
4. `if r.exit_code != 0 { jerr << r.message; return; }` and `if r.help { jout << r.message; return; }`
5. Read `r.command`, `r.arg(0)`, `r.flag("output")`.
