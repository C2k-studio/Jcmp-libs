# `<drive>` — the drives of Chemora OS (design 44): the letter before the colon, `h:/docs`, `0:/Download`, `:/x` (home), `r:/`

Version 0.1.1 · source: [`libs/drive.j`](../libs/drive.j) · license MPL-2.0

## Install and use

```
jex install drive        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove drive         # take it away
```

In your program:

```
#import <drive>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
drive 0.1.1 -- the drives of Chemora OS (design 44): the letter before the colon, `h:/docs`, `0:/Download`, `:/x` (home), `r:/`.   #import <drive>
using Drive;   // the short form: then write the calls without Drive::   (the full form Drive::name(...) always works)
Drive::is_path("h:/docs")        // true: NAME:/... or :/...   (a URL such as https://x is never a drive path)
Drive::real("h:/docs")           // the place on this machine ("" when the name is not a drive that exists)
Drive::reserved("h")             // true for the names of the system (h s r c t l p d n v), the digits, and f (the old name of h)
Drive::name_ok("music")          // a name that a person may make with `drive new`: letters, digits and _, up to 12, not reserved
h is home (HOME); f is the same for three releases; 0 and u are the storage of the phone; r is the root /; the other drives are
the lines `NAME /full/path` of the file ~/.cmsh_drives (the file ~/.jsh_drives is read when there is no new one).
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Drive`

| call | gives | what it does |
|---|---|---|
| `Drive::reserved(String name)` | `bool` |  |
| `Drive::name_ok(String name)` | `bool` |  |
| `Drive::is_path(String p)` | `bool` | NAME:/rest or :/rest, and not a URL (`https://` has two slashes after the colon) |
| `Drive::home()` | `String` |  |
| `Drive::phone()` | `String` |  |
| `Drive::user_drive(String name)` | `String` |  |
| `Drive::real(String p)` | `String` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
