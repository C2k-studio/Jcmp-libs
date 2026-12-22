# `<url>` — take an address apart (https://host:8080/path?x=1#top), and the %20 escapes

Version 0.1.2 · source: [`libs/url.j`](../libs/url.j) · license MPL-2.0

## Install and use

```
jex install url        # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove url         # take it away
```

In your program:

```
#import <url>
```

Build: `jexcmp program.jex -o program`

## Guide

**Take an address apart**

```
Url u = Url::parse("https://example.com:8080/a/b?x=1&y=two%20words#top");
u.scheme  u.host  u.port (-1 when missing)  u.path  u.query  u.fragment
u.param("y")                         // "two words"
Url::encode("a b&c")  Url::decode("a%20b")
```

## About (the header of the library)

```
url 0.1.2 -- take an address apart (https://host:8080/path?x=1#top), and the %20 escapes.   #import <url>   (license: MPL-2.0)
using Url;   // the short form: then write the calls without Url::   (the full form Url::name(...) always works)
Url u = Url::parse("https://example.com:8080/a/b?x=1&y=two#top");
u.scheme  u.host  u.port (-1 when not written)  u.path  u.query  u.fragment      // the parts as text ("" when missing)
String v = u.param("y");                    // "two": a value of the query ("" when missing)
String e = Url::encode("a b&c");  String d = Url::decode("a%20b");      // percent escapes
if !u.ok { }                                // a bad port: ok is false and port is -1 (the other parts are still filled in)
A port is digits only, 0 to 65535 ("host:" with nothing after it is allowed: port -1). Addresses with [ipv6] hosts are not supported.
A Url frees its memory at the end of its block; so it is moved, not copied (pass a Url^ to a function that only reads it).
```

## Example

File `examples/url.jex`; build and run it:

```
jexcmp examples/url.jex -o url && ./url
```

```jex
// take an address apart, and encode text for it
#import <stdlib>
#import <url>

fnv main() {
    Url u = Url::parse("https://example.com:8080/shop/list?item=turnip&note=two%20words#top");
    jout << "scheme   " << u.scheme << "\n";
    jout << "host     " << u.host << "\n";
    jout << "port     " << u.port << "\n";
    jout << "path     " << u.path << "\n";
    jout << "query    " << u.query << "\n";
    jout << "fragment " << u.fragment << "\n";
    jout << "note     " << u.param("note") << "\n";
    jout << Url::encode("a b&c=d") << "\n";
    jout << Url::decode("50%25+off") << "\n";
}
```

What it prints:

```
scheme   https
host     example.com
port     8080
path     /shop/list
query    item=turnip&note=two%20words
fragment top
note     two words
a%20b%26c%3Dd
50% off
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Url`

| field | type | what it is |
|---|---|---|
| `scheme` | `String` |  |
| `host` | `String` |  |
| `port` | `i64` |  |
| `path` | `String` |  |
| `query` | `String` |  |
| `fragment` | `String` |  |
| `ok` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `x.free()` | `void` |  |
| `Url::port_number(String s)` | `i64` | the port number, or -1 when the text is not digits only or is above 65535 |
| `Url::parse(String s)` | `Url` | take an address apart: scheme, host, port, path, query, fragment |
| `x.param(String name)` | `String` | the value of a name in the query, decoded |
| `Url::encode(String s)` | `String` | make a text safe inside an address (%xx) |
| `Url::hexval(char c)` | `i64` | the value of a hex digit (used inside) |
| `Url::decode(String s)` | `String` | the other way (also + means a space) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Take an address apart (`https://host:8080/path?x=1#top`) and the `%20` escapes.

## The first minute

```
#import <url>
Url u = Url::parse("https://example.com:8080/a?x=1#top");
jout << u.host << " " << u.port << " " << u.param("x") << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `Url::parse(text)` | `scheme host port path query fragment` |
| `u.param(name)` | a query value |
| `Url::encode(s)` `Url::decode(s)` | percent escapes |
| `Url::join(base, ref)` | the address a link means on the page `base` (RFC 3986 5.2) |
| `Url::remove_dots(path)` | `/a/b/../c` becomes `/a/c` |
| `u.ok` | false for a bad port |

## Mistakes that people make

* `port` is -1 when not written, not 80.
* `param` returns "" for a missing name and for an empty value: test the query text if the difference matters.
* `encode` is for one part, not a whole address.

## Memory

Small Strings.

## Cost

Linear in the text.
