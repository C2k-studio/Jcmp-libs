# `<csvx>` — comma-separated text: read and write

Version 0.1.2 · source: [`libs/csvx.j`](../libs/csvx.j) · license MPL-2.0

## Install and use

```
jex install csvx       # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove csvx        # take it away
```

In your program:

```
#import <csvx>
```

Build: `jexcmp program.jex -o program`

`csv_parse` reads a whole text into rows of fields (quoted fields may hold commas, doubled quotes and new lines), `csv_parse_line` one line, `csv_write_line` writes a line back, quoting a field only when it needs it. The standard library has `Csv` for one line; this one also reads many lines.

## About (the header of the library)

```
csvx 0.1.1 -- read and write comma-separated text.   #import <csvx>   (license: MPL-2.0)
needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
String[] f = csv_parse_line("a,\"b,c\"");     // a | b,c
String line = csv_write_line(f);              // a,"b,c"
String[][] rows = csv_parse("a,b\r\nc,d\n");  // 2 rows; an empty last line is not a row
An empty text given to parse_line is one empty field. A quote that is never closed takes the rest of the text.
The names begin with csv_ because the standard library already has a struct Csv.
```

## Example

File `examples/csv.jex`; build and run it:

```
jexcmp examples/csv.jex -o csv && ./csv
```

```jex
// read a small table, then write one line back
#import <stdlib>
#import <csvx>

fnv main() {
    String[][] rows = csv_parse("name,note\nant,\"small, busy\"\nbee,\"says \"\"bzz\"\"\"\n");
    for r in 0..rows.len {
        for i in 0..rows[r].len { jout << "[" << rows[r][i] << "]"; }
        jout << "\n";
    }
    String[] f = arr(2);
    f.push("cat");
    f.push("soft, warm");
    jout << csv_write_line(f) << "\n";
}
```

What it prints:

```
[name][note]
[ant][small, busy]
[bee][says "bzz"]
cat,"soft, warm"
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
