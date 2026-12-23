# `<mail>` — the shared connection of the mail libraries: plain, TLS or STARTTLS, lines and exact byte counts, secrets kept out of logs

Version 0.1.0 · source: [`libs/mail.j`](../libs/mail.j) · license MPL-2.0

## Install and use

```
jex install mail        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove mail         # take it away
```

In your program:

```
#import <mail>
```

Build: `jexcmp program.jex -o program`

## What it is

The part that `smtp`, `imap` (and later `pop3`) share: a socket to a mail server that is plain, encrypted from the start (ports 465, 993, 995) or upgraded after a plain talk (STARTTLS), a reader of lines and of an exact number of bytes (for IMAP literals), limits on what a server may send, and `Mail::redact` to keep passwords and tokens out of a log. The certificate is always checked (std TLS 1.3 client); there is no switch for a real host.

## The first minute

```
#import <mail>
MailConn c = MailConn::make();
if c.open("mail.example.org", 993, true) {
    String greeting = c.line();
    c.send("a1 LOGOUT\r\n");
}
c.free();
```

## The calls you need

| call | what it does |
|---|---|
| `MailConn::make()` | a connection (fields `timeout` 15 s, `trust_loopback`) |
| `c.open(host, port, tls)` | connect; false and `c.error` on a failure |
| `c.upgrade(host)` | STARTTLS on the open socket |
| `c.send(text)` `c.line()` `c.take(n)` | write, read a line (no CRLF), read exactly n bytes |
| `c.eof` `c.error` | the end of the connection / why a read gave nothing |
| `Mail::redact(text)` | `AUTH PLAIN ***`, `LOGIN ***`, `Bearer ***` |

## Mistakes that people make

* TLS is the 1.3 of the std library: a server that speaks only TLS 1.2 cannot be reached (the error says so).
* The std check matches DNS names, not IP addresses in a certificate: connect by name.
* `trust_loopback` is for tests against a server of your own on 127.0.0.1 / localhost; any other host is checked.
* A line over 64 KB and a literal over 100 MB are refused.
* Log with `Mail::redact`, never the raw talk.

## Memory

The bytes read and not yet given.

## Cost

One system call for each 16 KB read.

## See also

`<smtp>`, `<imap>` (to come), `<mime>`, `<web>`, the std `Crypto` (TLS).

## About (the header of the library)

```
mail 0.1.0 -- the connection that the mail libraries share: a socket to a mail server, plain, with TLS from the start (smtps 465, imaps 993, pop3s 995) or upgraded after a plain talk (STARTTLS), a reader of lines and of exact numbers of bytes, and a way to keep secrets out of logs.   #import <mail>   (license: MPL-2.0)
  using Mail;   // the short form: then write the calls without Mail::   (the full form Mail::name(...) always works)
  MailConn c = MailConn::make();   c.timeout = 20;                        // seconds to wait for the server (default 15)
  bool ok = c.open("mail.example.org", 587, false);                       // host, port, tls from the start (true: smtps / imaps); false: plain until c.upgrade(host)
  if !ok { jout << c.error << "\n"; }                                     // c.error says what failed: the name, the connection, the certificate (a bad certificate is refused: there is no way to switch the check off for a real host)
  bool up = c.upgrade("mail.example.org");                                // STARTTLS: after the server said "go ahead", the same socket talks TLS (the certificate is checked for that name)
  c.send("EHLO me\r\n");   String line = c.line();   String five = c.take(5);   c.close();     // line(): up to the end of the line without CRLF ("" at the end with c.eof true); take(n): exactly n bytes (an IMAP literal)
  Mail::redact("AUTH PLAIN dGVzdA==")  // "AUTH PLAIN ***"   hides the secret of AUTH, LOGIN, PASS and XOAUTH2 lines and "Bearer ..." in a text that is going to a log
TLS is the 1.3 of the std library: a server that only speaks TLS 1.2 gives the error "the server does not speak TLS 1.3". The certificate chain, the dates and the host name are checked against the CA files of the std (J2K_CA, SSL_CERT_FILE, the system store).
For tests against a server of your own on this machine: c.trust_loopback = true lets a connection to 127.0.0.1 / localhost skip the certificate check (only those two names: any other host is still checked).
A line is at most 65536 bytes (longer: error "line too long"); a take() is at most 100 MB. Not safe for two threads at once.
```

## Example

File `examples/mail.jex`; build and run it:

```
jexcmp examples/mail.jex -o mail && ./mail
```

```jex
// secrets are hidden before a line goes to a log
#import <stdlib>
#import <mail>

fnv main() {
    jout << Mail::redact("A1 LOGIN ann hunter2\nAUTH PLAIN AGFubgBodW50ZXIy\nAuthorization: Bearer abc.def.ghi\nMAIL FROM:<ann@example.org>") << "\n";
    MailConn c = MailConn::make();
    bool ok = c.open("localhost", 1, false);
    jout << "open: " << ok << "\n" << c.error << "\n";
    c.free();
}
```

Output:

```
A1 LOGIN ***
AUTH PLAIN ***
Authorization: Bearer ***
MAIL FROM:<ann@example.org>
open: false
cannot connect to localhost:1: cannot connect to 127.0.0.1: connection refused (nothing listens there) (error 111)
```
