# `<mime>` — e-mail messages: read and write headers, multipart, base64, quoted-printable, charsets, encoded words, addresses, dates

Version 0.1.0 · source: [`libs/mime.j`](../libs/mime.j) · license MPL-2.0

## Install and use

```
jex install mime        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove mime         # take it away
```

In your program:

```
#import <mime>
```

Build: `jexcmp program.jex -o program`

## What it is

The message format of e-mail (RFC 5322, 2045, 2047, 2231): read a message into its headers and parts (multipart to 16 levels, base64, quoted-printable, charsets, file names, content ids), write one (UTF-8 text, attachments, headers with letters of other alphabets), and the pieces: encoded words, quoted-printable, address lists, dates. It reads whatever it is given and never stops: what could not be read is told in `problems`. Compared with Python's `email` package on made and hand-written messages.

## The first minute

```
#import <mime>
MimeMsg m = Mime::parse(raw);
jout << m.header("subject") << "\n" << m.first_text("text/plain") << "\n";
m.free();
```

## The calls you need

| call | gives |
|---|---|
| `Mime::parse(raw)` | a `MimeMsg`; `problems` tells what was wrong |
| `m.header(name)` | the value, unfolded and decoded |
| `m.parts()` `ctype(i)` `filename(i)` `charset(i)` `disposition(i)` `is_attachment(i)` `parent(i)` `cid(i)` | the tree of parts (part 0 is the message) |
| `m.text(i)` `m.bytes(i)` `m.first_text(type)` | the body as UTF-8 / the decoded bytes |
| `MimeBuild::make()` `header` `text` `attach(name, type, data)` `render(now_ms)` | write a message |
| `Mime::decode_words` `encode_word` `qp_decode` `qp_encode` `base64_decode` `base64_encode` | the codecs |
| `Mime::address_list(s, names, addrs)` `Mime::date(ms)` | addresses and the date of a header |

## Mistakes that people make

* Free the `MimeMsg` and the `MimeBuild`.
* Part 0 is the whole message: for a plain message the text is `m.text(0)`; for a multipart use `first_text` or walk the parts.
* Charsets other than us-ascii, utf-8, iso-8859-1 and windows-1252 are not converted (`problems` says so): the text is the raw bytes.
* `message/rfc822` parts are kept as bytes, not parsed.
* Never open an attachment by its name alone: check the name and the size first (`is_attachment`, `bytes(i).len`).

## Memory

The message is held whole: every part decoded in memory; a limit of 1000 parts and 16 levels.

## Cost

Linear in the size of the message.

## See also

`<mail>`, `<smtp>`, `<imap>` (to come), `<utf8>`, `<checksum>`.

## About (the header of the library)

```
mime 0.1.0 -- e-mail messages (RFC 5322 / 2045 / 2047 / 2231): read a message into its headers and parts (multipart, base64, quoted-printable, charsets), write one, words of other alphabets in headers, address lists, dates.   #import <mime>   (license: MPL-2.0)
  using Mime;   // the short form: then write the calls without Mime::   (the full form Mime::name(...) always works)
  MimeMsg m = Mime::parse(raw);                         // raw: the bytes of the message; it never fails: a broken message gives what could be read (m.problems says what was wrong)
  m.header("subject")   m.header("from")                // the value, unfolded and with the encoded words (=?utf-8?B?...?=) decoded; the name in any case; "" when missing
  for i in 0..m.parts() { m.ctype(i) ("text/plain")  m.filename(i)  m.charset(i)  m.is_attachment(i)  m.text(i) (the body as UTF-8)  m.bytes(i) (the body decoded, any bytes)  m.parent(i) }     // part 0 is the whole message; a multipart has children
  m.first_text("text/plain")  m.first_text("text/html")  // the text of the first part of that type, or ""
  MimeBuild b = MimeBuild::make();   b.header("From", "Ann <ann@example.org>");   b.header("To", "bob@example.org");   b.header("Subject", "สวัสดี");   b.text("hello");   b.attach("a.txt", "text/plain", bytes);
  String raw = b.render(1700000000000);                  // the message as bytes (CRLF lines, UTF-8 text sent as base64, a Date and a Message-ID when you gave none); the non-ASCII header values become encoded words
  Mime::decode_words(s)   Mime::encode_word(s)   Mime::qp_decode(s)   Mime::qp_encode(s)   Mime::base64_decode(s)   Mime::address_list("Ann <a@b>, \"C, D\" <c@d>")   Mime::date(ms)
Charsets: us-ascii, utf-8, iso-8859-1 and windows-1252 become UTF-8; another charset is left as it is (m.problems says so). Limits: a line of 64 KB is not cut but a message of more than 1000 parts or 16 levels of multipart is read only so far.
Not here: RFC 2231 continued parameters (filename*0*=), message/rfc822 parts are kept as bytes (not parsed), S/MIME and PGP. Safe by default: nothing is run or opened; a boundary that is not found, a base64 with bad letters, an unfinished encoded word never stop the read.
```

## Example

File `examples/mime.jex`; build and run it:

```
jexcmp examples/mime.jex -o mime && ./mime
```

```jex
// make a message with an attachment, then read it back
#import <stdlib>
#import <mime>

fnv main() {
    MimeBuild b = MimeBuild::make();
    b.header("From", "Ann <ann@example.org>");
    b.header("To", "bob@example.org");
    b.header("Subject", "สวัสดี hello");
    b.text("see the file\nสวัสดีครับ");
    b.attach("notes.txt", "text/plain", "some notes\n");
    String raw = b.render(1700000000000);
    MimeMsg m = Mime::parse(raw);
    jout << "subject: " << m.header("subject") << "\n";
    for i in 0..m.parts() {
        jout << "part " << i << ": " << m.ctype(i);
        if m.filename(i).len > 0 { jout << " file " << m.filename(i); }
        jout << "\n";
    }
    jout << "text: " << m.first_text("text/plain") << "\n";
    m.free();
    b.free();
}
```

Output:

```
subject: สวัสดี hello
part 0: multipart/mixed
part 1: text/plain
part 2: text/plain file notes.txt
text: see the file
สวัสดีครับ
```
