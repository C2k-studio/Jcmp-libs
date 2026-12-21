# `<datetime>` — ISO 8601 dates with fixed UTC offsets

## What it is

`DateTime` parses, formats, and calculates a date and time at a fixed offset from UTC. It uses the standard library's `Date` for Gregorian calendar arithmetic. It has no time-zone database or daylight-saving rules.

## The first minute

Build and run `examples/datetime.jex`:

```sh
jexcmp examples/datetime.jex -o datetime_example
./datetime_example
```

```text
86400 1970-01-02T07:00:00+07:00
```

The program is:

```jex
#import <stdlib>
#import <datetime>

fnv main() {
    DateTime d = Dt::parse("1970-01-02T07:00:00+07:00").unwrap();
    jout << d.to_unix().unwrap() << " " << d.format_iso() << "\n";
}
```

## The calls you need

| Call | Gives | Example |
|---|---|---|
| `Dt::parse(text)` | `Result<DateTime, Error>` | `Dt::parse("2024-02-29T12:00:00Z")` |
| `Dt::from_unix(seconds, offset_minutes)` | `Result<DateTime, Error>` | `Dt::from_unix(86400, 420)` |
| `d.to_unix()` | `Result<i64, Error>` | `d.to_unix().unwrap()` |
| `d.format_iso()` | `String` | `d.format_iso()` |
| `d.format(pattern)` | `Result<String, Error>` | `d.format("%Y-%m-%d %H:%M")` |
| `Dt::add_days(d, n)` | `Result<DateTime, Error>` | `Dt::add_days(d, 1)` |
| `Dt::add_seconds(d, n)` | `Result<DateTime, Error>` | `Dt::add_seconds(d, 60)` |
| `d.weekday()` | `i64` | `d.weekday()` (0 Sunday) |
| `DateTime::is_leap(year)` | `bool` | `DateTime::is_leap(2024)` |

`parse` accepts exactly `YYYY-MM-DDTHH:MM:SSZ` or `YYYY-MM-DDTHH:MM:SS+HH:MM` / `-HH:MM`. Offsets are fixed minutes from UTC. `format` accepts `%Y`, `%m`, `%d`, `%H`, `%M`, `%S`, `%z` (such as `+0700`), `%a` (English weekday), and `%%`. Years are 0001 through 9999. `format_iso` writes a zero offset as `Z`.

## Mistakes that people make

1. Wrong: `Dt::parse("2023-02-29T00:00:00Z").unwrap()`. This returns an error for a non-leap day. Right: check the `Result`, or use a valid day.
2. Wrong: `d.format("%Q").unwrap()`. `%Q` is not supported. Right: use one of the codes above and handle the `Result`.
3. Wrong: treat `+07:00` as a named time zone. It stays at +07:00 even if a region changes its clock. Right: use a time-zone database elsewhere when daylight-saving rules matter.

## Memory

`DateTime` holds a standard `Date` and an integer offset. It owns no `String` or array and needs no `free(self)`. Formatting returns a new `String` owned by the caller.

## Cost

Parsing and arithmetic take constant time; formatting scans the pattern once and allocates one result string. Nothing is read from disk or network. `DateTime` does no background work.

## See also

`Date` and `Time` in the standard library; `<timer>` for measuring elapsed time.
