# `<datetime>` — ISO 8601 dates with fixed UTC offsets

Version 0.1.0 · source: [`libs/datetime.j`](../libs/datetime.j) · license MPL-2.0

## Install and use

```
jex install datetime        # fetch it (once)
jex list              # every library; a * marks the ones installed
jex remove datetime         # take it away
```

In your program:

```
#import <datetime>
```

Build: `jexcmp program.jex -o program`

Parses, formats, and calculates dates with a fixed offset from UTC using the standard Date calendar. No time-zone database or daylight-saving rules.

## About (the header of the library)

```
datetime 0.1.0 -- ISO 8601 dates with fixed UTC offsets.   #import <datetime>   (license: MPL-2.0)
needs: jexcmp 1.2.48.0 or newer.  The calls that make a DateTime are in the struct Dt (a struct cannot give a Result of itself).
DateTime d = Dt::parse("1970-01-02T07:00:00+07:00").unwrap();  d.to_unix().unwrap(); // 86400
d.format_iso()          // 1970-01-02T07:00:00+07:00
d.format("%Y-%m-%d").unwrap()   // 1970-01-02
Dt::from_unix(seconds, offset_minutes).unwrap(); Dt::add_days(d, 1).unwrap(); Dt::add_seconds(d, 60).unwrap();
DateTime uses the standard Date for Gregorian calendar arithmetic; no time-zone database or DST.
```

## Example

File `examples/datetime.jex`; build and run it:

```
jexcmp examples/datetime.jex -o datetime && ./datetime
```

```jex
// Parse a date with a fixed UTC offset and show its Unix time.
#import <stdlib>
#import <datetime>

fnv main() {
    DateTime d = Dt::parse("1970-01-02T07:00:00+07:00").unwrap();
    jout << d.to_unix().unwrap() << " " << d.format_iso() << "\n";
}
```

What it prints:

```
86400 1970-01-02T07:00:00+07:00
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `DateTime`

| field | type | what it is |
|---|---|---|
| `date` | `Date` |  |
| `offset_minutes` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `DateTime::bad_number(String why)` | `Result<i64, Error>` |  |
| `DateTime::bad_format(String why)` | `Result<String, Error>` |  |
| `DateTime::digits(String s, i64 at, i64 count)` | `i64` |  |
| `DateTime::valid(Date d)` | `bool` |  |
| `DateTime::valid_offset(i64 m)` | `bool` |  |
| `DateTime::two(i64 n)` | `String` |  |
| `DateTime::four(i64 n)` | `String` |  |
| `DateTime::offset_text(i64 m, bool colon)` | `String` |  |
| `DateTime::day_name(i64 w)` | `String` |  |
| `x.to_unix()` | `Result<i64, Error>` | convert the date and offset to Unix seconds |
| `x.format_iso()` | `String` | write the canonical ISO 8601 timestamp |
| `x.format(String pattern)` | `Result<String, Error>` | format using the supported strftime-like codes |
| `x.weekday()` | `i64` | weekday, 0 Sunday through 6 Saturday |
| `DateTime::is_leap(i64 year)` | `bool` | whether a year is a Gregorian leap year |

### struct `Dt`

A struct cannot give a Result of itself from its own functions (the compiler expands Result<DateTime, Error> before DateTime is complete), so the functions that make a DateTime are in this second struct, as Ws is for WebSocket.

| call | gives | what it does |
|---|---|---|
| `Dt::bad(String why)` | `Result<DateTime, Error>` |  |
| `Dt::parse(String s)` | `Result<DateTime, Error>` | parse a strict ISO 8601 timestamp with Z or a fixed numeric offset |
| `Dt::from_unix(i64 seconds, i64 offset_minutes)` | `Result<DateTime, Error>` | make a date and time from Unix seconds at a fixed offset |
| `Dt::add_days(DateTime d, i64 days)` | `Result<DateTime, Error>` | move by calendar days at the same fixed offset |
| `Dt::add_seconds(DateTime d, i64 seconds)` | `Result<DateTime, Error>` | move by elapsed seconds at the same fixed offset |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
