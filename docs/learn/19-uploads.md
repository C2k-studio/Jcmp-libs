# 6.6 Networking: uploading a file

For: someone new to the language. Subject: Networking. Assumes: lesson 18.
Next: [20-errors-result](20-errors-result.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Add a file with the bytes `--` in it and check that it reads back whole.

## Read

A web form that sends a file uses `multipart/form-data`: the parts are separated by a boundary word, each part has its own headers and its bytes. `<multipart>` builds such a body (`field` for text, `file` for a file with its name and type; `content_type()` is the header to send with it) and reads one back. Check by hand: the field `title` has the value `holiday` (7 bytes); the file `a.txt` holds `line1`, a line break and `line2` (5 + 2 + 5 = 12 bytes), and the line break inside the file is kept exactly: the line break before a boundary is not part of the data. The boundary is chosen at random and is long, so it cannot be in the data by chance.

## Show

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

Run it: `jexcmp 19-uploads.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
title [] 7 bytes
photo [a.txt] 12 bytes
holiday
```
