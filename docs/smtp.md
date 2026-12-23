# `<smtp>` — send mail by SMTP: TLS or STARTTLS, AUTH PLAIN / LOGIN / XOAUTH2, MAIL FROM / RCPT TO / DATA

Version 0.1.0 · source: [`libs/smtp.j`](../libs/smtp.j) · license MPL-2.0

## Install and use

```
jex install smtp        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove smtp         # take it away
```

In your program:

```
#import <smtp>
```

Build: `jexcmp program.jex -o program`

## What it is

An SMTP client (RFC 5321): connect with TLS at once (465), STARTTLS (587) or plain (a server of your own), log in, send a message made by `<mime>` to some addresses, quit. Checked against a fake SMTP server in Python with real TLS 1.3 handshakes: the certificate is checked, a password is never sent without TLS, dot-stuffing and line ends are right, refused recipients and the SIZE limit are handled.

## The first minute

```
#import <smtp>
SmtpClient s = Smtp::connect("smtp.example.org", 587, "starttls", "my.host");
if s.ok && s.auth_plain("ann@example.org", "password") {
    s.send("ann@example.org", "bob@example.org", raw);
}
s.quit();   s.free();
```

## The calls you need

| call | what it does |
|---|---|
| `Smtp::connect(host, port, security, ehlo_name)` | `security` is "tls", "starttls" or "none"; look at `s.ok` / `s.error` |
| `s.auth_plain(user, pass)` `auth_login` `auth_xoauth2(user, token)` | true on 235 |
| `s.send(from, to_list, raw)` | the whole message to a list of addresses; false with `s.error`; `s.rejected` has the refused ones |
| `s.code` `s.reply` `s.caps` `s.has("STARTTLS")` | the last answer and the extensions |
| `s.quit()` `s.free()` | end |
| `Smtp::connect_with(..., trust_loopback)` | for tests against your own server |

## Mistakes that people make

* A password to a server with no TLS is refused by the library (except 127.0.0.1 / localhost): use "tls" or "starttls".
* `send` returns true when at least one recipient was taken; read `s.rejected` and `s.error` for the others.
* Give the message with the headers `From`, `To`, `Date` (use `MimeBuild.render`): `send` does not add them.
* The server must speak TLS 1.3; the certificate must name the host you connect to (a DNS name, not an IP).
* Free the client.

## Memory

The connection and the last answer.

## Cost

About 6 round trips for a message (greeting, EHLO, STARTTLS, EHLO, AUTH, MAIL, RCPT, DATA).

## See also

`<mail>`, `<mime>`, `<imap>` (to come), `<oauth>` (to come).

## About (the header of the library)

```
smtp 0.1.0 -- send mail by SMTP (RFC 5321): connect with TLS at once (465) or STARTTLS (587) or plain (a server of your own), log in with PLAIN, LOGIN or XOAUTH2, send a message (the text of <mime>) to some addresses, quit.   #import <smtp>   (license: MPL-2.0)
  using Smtp;   // the short form: then write the calls without Smtp::   (the full form Smtp::name(...) always works)
  SmtpClient s = Smtp::connect("smtp.example.org", 587, "starttls", "my.host");     // security: "tls" (implicit), "starttls", "none"; the last name is what you say in EHLO
  if !s.ok { jerr << s.error << "\n"; return; }                                       // s.ok false: s.error says why; s.code and s.reply are the last answer of the server
  s.auth_plain("ann@example.org", "password");        // or s.auth_login(user, pass), s.auth_xoauth2(user, access_token): true when the server said 235
  bool sent = s.send("ann@example.org", "bob@example.org, carol@example.org", raw);   // raw: the whole message (from <mime>: MimeBuild.render); false: s.error and s.rejected (the addresses that the server refused)
  s.quit();   s.free();
Safe by default: the certificate of the server is checked (there is no switch for a real host); a password is never sent without TLS (a refusal with an error), except to 127.0.0.1 / localhost; the secrets are not kept in s.error or s.reply.
The message is sent as it is, with its line ends made CRLF and a dot at the start of a line doubled (RFC 5321 4.5.2). The server's SIZE limit is checked before DATA. Not here: pipelining, DSN, SMTPUTF8, CRAM-MD5.
```

## Example

File `examples/smtp.jex`; build and run it:

```
jexcmp examples/smtp.jex -o smtp && ./smtp
```

```jex
// what SMTP sends for a message (no server needed), and what a failed connection says
#import <stdlib>
#import <smtp>

fnv main() {
    String raw = "Subject: hi\r\n\r\nhello\n.a line that starts with a dot\n";
    jout << SmtpClient::data_form(raw);
    SmtpClient s = Smtp::connect("localhost", 1, "starttls", "my.host");
    jout << "connected: " << s.ok << "\n" << s.error << "\n";
    s.free();
}
```

Output:

```
Subject: hi

hello
..a line that starts with a dot
.
connected: false
cannot connect to localhost:1: cannot connect to 127.0.0.1: connection refused (nothing listens there) (error 111)
```
