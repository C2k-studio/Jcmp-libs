# `<pop3>` — download mail by POP3: TLS or STLS, USER / PASS, STAT, LIST, UIDL, RETR, TOP, DELE

Version 0.1.0 · source: [`libs/pop3.j`](../libs/pop3.j) · license MPL-2.0

## Install and use

```
jex install pop3        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove pop3         # take it away
```

In your program:

```
#import <pop3>
```

Build: `jexcmp program.jex -o program`

## What it is

A POP3 client (RFC 1939): connect with TLS at once (995), STLS or plain (a server of your own), log in, count and list the messages and their unique ids, fetch a whole message or its top, delete, quit. The byte stuffing of dots is taken out; a message of 2 MB is read and compared by md5 in the tests. Checked against a fake POP3 server with real TLS 1.3.

## The first minute

```
#import <pop3>
Pop3Client c = Pop3::connect("pop.example.org", 995, "tls");
if c.ok && c.login(user, pass) {
    c.stat();
    for i in 1..c.count + 1 { String raw = c.retr(i); }
}
c.quit();   c.free();
```

## The calls you need

| call | what it does |
|---|---|
| `Pop3::connect(host, port, security)` | "tls", "starttls" (STLS) or "none"; look at `c.ok`, `c.error` |
| `c.login(user, pass)` | USER and PASS |
| `c.stat()` `c.list()` `c.uidl()` | `c.count` `c.octets`; `c.sizes[i]`; `c.uids[i]` (message i + 1) |
| `c.retr(n)` `c.top(n, lines)` | the message (from 1) as bytes, CRLF line ends |
| `c.dele(n)` `c.rset()` `c.quit()` | delete (done at quit), undo, end |

## Mistakes that people make

* Messages are numbered from 1 and the numbers change after a delete at QUIT: keep the `uids`.
* A password to a server with no TLS is refused (except 127.0.0.1 / localhost).
* `dele` only marks; the server removes at `quit()`; a broken connection keeps everything.
* Prefer `<imap>` when the server has it; POP3 has no folders and no flags.
* Free the client.

## Memory

A message is held whole in a String.

## Cost

One round trip for each command.

## See also

`<mail>`, `<imap>`, `<smtp>`, `<mime>`.

## About (the header of the library)

```
pop3 0.1.0 -- download mail by POP3 (RFC 1939): connect with TLS at once (995) or STLS, log in with USER / PASS, count the messages, list their sizes and unique ids, fetch a whole message or only its top, delete, quit.   #import <pop3>   (license: MPL-2.0)
  using Pop3;   // the short form: then write the calls without Pop3::   (the full form Pop3::name(...) always works)
  Pop3Client c = Pop3::connect("pop.example.org", 995, "tls");                       // security: "tls", "starttls" (the command STLS), "none"
  if !c.ok { jerr << c.error << "\n"; return; }
  c.login("ann@example.org", "password");                                            // USER and PASS: refused without TLS (except 127.0.0.1 / localhost)
  c.stat();   c.count   c.octets                                                      // the number of messages and their size
  c.list();   c.sizes[i] (the size of message i + 1)       c.uidl();   c.uids[i]     // the unique ids: they stay when other messages go
  String raw = c.retr(3);   String top = c.top(3, 10);                                // message number 3 (from 1); the header and 10 lines of the body
  c.dele(3);   c.rset();   c.quit();   c.free();                                      // the deleted messages go when you quit
The text of a message comes back as bytes with CRLF line ends and the doubled dots taken out (byte stuffing). A line of 64 KB and a message of 100 MB are the limits. Not here: APOP, the AUTH command, pipelining.
```

## Example

File `examples/pop3.jex`; build and run it:

```
jexcmp examples/pop3.jex -o pop3 && ./pop3
```

```jex
// what a failed POP3 connection says (no server is needed)
#import <stdlib>
#import <pop3>

fnv main() {
    Pop3Client c = Pop3::connect("localhost", 1, "starttls");
    jout << "connected: " << c.ok << "\n" << c.error << "\n";
    c.free();
}
```

Output:

```
connected: false
cannot connect to localhost:1: cannot connect to 127.0.0.1: connection refused (nothing listens there) (error 111)
```
