# `<multipart>` — multipart/form-data: read the fields and files of a posted form, build an upload body

Version 0.1.0 · source: [`libs/multipart.j`](../libs/multipart.j) · license MPL-2.0

## Install and use

```
jex install multipart        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove multipart         # take it away
```

In your program:

```
#import <multipart>
```

Build: `jexcmp program.jex -o program`

## What it is

Reads the body of a posted HTML form (or an upload from a program): the fields, the files with their names and types, the exact bytes. Builds a body to upload files with `<web>`. Checked against bodies built from known parts (random binary data with near-misses of the boundary), browser layouts (preamble, epilogue, folded headers, `filename*=`), and Python's email parser for what the builder makes.

## The first minute

```
#import <multipart>
MultipartForm f = Multipart::parse(content_type, body);
if f.ok { String title = f.get("title"); i64 photo = f.find("photo"); String bytes = f.data(photo); }
MultipartBuild b = Multipart::builder();
b.field("title", "x"); b.file("photo", "a.png", "image/png", bytes);
// send b.content_type() as the header and b.body() as the body
```

## The calls you need

| call | what it does |
|---|---|
| `Multipart::parse(content_type, body)` | `MultipartForm`: `ok`, `error` |
| `f.count()` `name(i)` `filename(i)` `ctype(i)` `data(i)` `is_file(i)` | the parts in the order sent |
| `f.get(name)` `f.find(name)` | the text of the first field of that name; its number or -1 |
| `Multipart::builder()` `field` `file` `content_type()` `body()` | build an upload |
| `Multipart::boundary(content_type)` | the boundary word |

## Mistakes that people make

* Limit the size of the body before you read it from a socket: this library does not.
* A body that has the boundary inside a part (even right after the blank line of its header) cannot be told apart from two parts: pick a long random boundary (the builder does).
* A file name with a quote comes as `%22` from browsers: that is what is sent, not changed.
* Free the form and the builder.

## Memory

The parts are copied (a part is as big as its data).

## Cost

One pass for each boundary.

## See also

`<httpserver>`, `<web>`, `<mime>`.

## About (the header of the library)

```
multipart 0.1.0 -- multipart/form-data (RFC 7578): read the fields and files of a posted form, and build a body to upload files.   #import <multipart>   (license: MPL-2.0)
  using Multipart;   // the short form: then write the calls without Multipart::   (the full form Multipart::name(...) always works)
  MultipartForm f = Multipart::parse(content_type, body);       // content_type: the value of the Content-Type header ("multipart/form-data; boundary=...")
  if !f.ok { jerr << f.error << "\n"; return; }
  for i in 0..f.count() { f.name(i)  f.filename(i) ("" for a plain field; f.is_file(i))  f.ctype(i) ("text/plain" when the part gave none)  f.data(i) (the bytes) }       // in the order sent
  f.get("title")   f.find("photo")                              // the text of the first field of that name, or ""; the number of the first part of that name, or -1
  MultipartBuild b = Multipart::builder();   b.field("title", "hello");   b.file("photo", "a.png", "image/png", bytes);   String body = b.body();   String ct = b.content_type();    // send both
A part header may be folded; names and file names may be in quotes (with \" and \\) or as filename*=UTF-8''%E0%B8%81 (RFC 5987). The data are exact bytes: the line break before a boundary is not part of them. Limits: 1000 parts, a header of 8 KB for a part;
the size of the whole body is the caller's to limit (read at most that much from the socket). Not here: nested multipart/mixed inside a field (it comes as one part with its own type), streaming to a file.
```

## Example

File `examples/multipart.jex`; build and run it:

```
jexcmp examples/multipart.jex -o multipart && ./multipart
```

```jex
// build an upload body, then read it back as a server would
#import <stdlib>
#import <multipart>

fnv main() {
    MultipartBuild b = Multipart::builder();
    b.field("title", "holiday");
    b.file("photo", "a.txt", "text/plain", "line1\r\nline2");
    MultipartForm f = Multipart::parse(b.content_type(), b.body());
    for i in 0..f.count() { jout << f.name(i) << " [" << f.filename(i) << "] " << f.data(i).len << " bytes\n"; }
    jout << f.get("title") << "\n";
    f.free();
    b.free();
}
```

Output:

```
title [] 7 bytes
photo [a.txt] 12 bytes
holiday
```
