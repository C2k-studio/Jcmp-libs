# `<csvx>` — read and write comma-separated text

Version 0.1.0 · source: [`libs/csvx.j`](../libs/csvx.j) · license MPL-2.0

## Install and use

```
jex install csvx        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove csvx         # take it away
```

In your program:

```
#import <csvx>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
csvx 0.1.0 -- read and write comma-separated text.   #import <csvx>   (license: MPL-2.0)
needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
String[] f = csv_parse_line("a,\"b,c\"");     // a | b,c
String line = csv_write_line(f);              // a,"b,c"
String[][] rows = csv_parse("a,b\r\nc,d\n");  // 2 rows; an empty last line is not a row
An empty text given to parse_line is one empty field. A quote that is never closed takes the rest of the text.
The names begin with csv_ because the standard library already has a struct Csv.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `csv_parse(String text)` | `String[][]` |  |
| `csv_parse_line(String line)` | `String[]` |  |
| `csv_write_line(String[] fields)` | `String` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
