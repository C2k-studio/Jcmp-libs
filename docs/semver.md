# `<semver>` — version numbers such as 1.2.3-beta.1

Version 0.1.1 · source: [`libs/semver.j`](../libs/semver.j) · license MPL-2.0

## Install and use

```
jex install semver        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove semver         # take it away
```

In your program:

```
#import <semver>
```

Build: `jexcmp program.jex -o program`

Reads, compares and writes version numbers by the rules of semantic versioning 2.0.0 (the order of pre-release parts included); a bad text gives `ok = false`.

## About (the header of the library)

```
semver 0.1.1 -- version numbers like 1.2.3 and 1.2.3-beta.1 (semantic versioning 2.0.0).   #import <semver>   (license: MPL-2.0)
using Semver;   // the short form: then write the calls without Semver::   (the full form Semver::name(...) always works)
needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
Semver v = Semver::parse("v1.2.3-beta.1");     // a leading v is allowed
if !v.ok { }                                    // a bad text: ok is false
Semver::compare(a, b)                           // -1, 0 or 1
Semver::text(v)                                 // 1.2.3-beta.1
Build metadata (+...) is checked and then dropped: it has no part in the order. Each number may have at most 18 digits.
```

## Example

File `examples/semver.jex`; build and run it:

```
jexcmp examples/semver.jex -o semver && ./semver
```

```jex
// is there a newer version?
#import <stdlib>
#import <semver>

fnv main() {
    Semver have = Semver::parse("1.4.0-beta.2");
    Semver found = Semver::parse("v1.4.0");
    if !have.ok || !found.ok { jout << "bad version\n"; return; }
    jout << "have  " << Semver::text(have) << "\n";
    jout << "found " << Semver::text(found) << "\n";
    if Semver::compare(found, have) > 0 { jout << "an update is available\n"; }
    else { jout << "up to date\n"; }
}
```

What it prints:

```
have  1.4.0-beta.2
found 1.4.0
an update is available
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Semver`

| field | type | what it is |
|---|---|---|
| `major` | `i64` |  |
| `minor` | `i64` |  |
| `patch` | `i64` |  |
| `pre` | `String` |  |
| `ok` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `Semver::parse(String text)` | `Semver` | read a version text (a leading v is allowed; build metadata is checked and dropped); `ok` is false when the text is bad |
| `Semver::compare(Semver a, Semver b)` | `i64` | -1, 0 or 1 by semantic versioning 2.0.0 (a pre-release is lower than the same version without one) |
| `Semver::text(Semver v)` | `String` | the version as text again (1.2.3-beta.1) |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `semver_digits(String s)` | `bool` | all digits, and not empty |
| `semver_idents(String s, bool no_leading_zero)` | `bool` | the dot-separated identifiers of a pre-release or of build metadata |
| `semver_number(String s)` | `i64` | a version number: digits, no leading zero; -1 if bad |
| `semver_order(i64 a, i64 b)` | `i64` |  |
| `semver_ascii(String a, String b)` | `i64` | byte by byte |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Version numbers like 1.2.3 and 1.2.3-beta.1 (semantic versioning 2.0.0): parse, compare, write back.

## The first minute

```
#import <semver>
Semver v = Semver::parse("v1.2.3-beta.1");
jout << Semver::text(v) << " " << Semver::compare(v, Semver::parse("1.2.3")) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `Semver::parse(text)` | the version; `v.ok` false for bad text |
| `Semver::compare(a, b)` | -1, 0 or 1 |
| `Semver::text(v)` | `1.2.3-beta.1` |
| `Semver::satisfies(v, range)` | `^1.2.3`, `~1.2.3`, `>=1.0.0 <2.0.0`, `1.2.x`, `*`, sets joined by `||` (as npm; checked against it) |
| `Semver::bump_major(v)` `bump_minor` `bump_patch` | the next version |

## Mistakes that people make

* Check `v.ok` before you compare.
* A pre-release (`-beta`) is lower than the release.
* A leading `v` is accepted and dropped.

## Memory

Small Strings.

## Cost

Linear in the text.
