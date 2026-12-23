# Using a library

For: someone new to the language. Assumes: lesson 5; the `jex` tool for `jex install`.
Next: [07-a-small-tool](07-a-small-tool.md)

A library is a file with the extra tools you need. `#import <semver>` brings it in; you call it as `Semver::parse(...)` (the library name in capital letters, `::`, the function). `using Semver;` lets you drop the `Semver::`. Install one with `jex install semver`; while you try a library from a clone, set `J2K_PATH` to its `libs` folder. Each library has a page in `docs/NAME.md` with its calls, and a header with the same calls.

```jex
#import <stdlib>
#import <semver>

void main() {
    Semver v = Semver::parse("v1.2.3-beta.1");
    jout << Semver::text(v) << " " << Semver::compare(Semver::parse("1.2.3"), Semver::parse("1.10.0")) << "\n";
    jout << Semver::satisfies(Semver::parse("1.4.0"), "^1.2.3") << "\n";
}
```

Run it: `jexcmp 06-using-libraries.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
1.2.3-beta.1 -1
true
```

**Try:** Print `Semver::satisfies(Semver::parse("2.0.0"), "^1.2.3")` (what do you expect?).
