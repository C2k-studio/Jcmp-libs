# `<imap>` — read and manage mail by IMAP: TLS or STARTTLS, LOGIN or XOAUTH2, folders, search, headers, whole messages, flags, delete, append

Version 0.1.0 · source: [`libs/imap.j`](../libs/imap.j) · license MPL-2.0

## Install and use

```
jex install imap        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove imap         # take it away
```

In your program:

```
#import <imap>
```

Build: `jexcmp program.jex -o program`

## What it is

An IMAP4rev1 client (RFC 3501): connect with TLS at once (993), STARTTLS (143) or plain (a server of your own), log in, list the folders, select one, search by UID, fetch the headers or whole messages (literals up to 100 MB), set flags, expunge, append, log out. The messages come as bytes for `<mime>`. Checked against a fake IMAP server with real TLS 1.3 handshakes: 3 MB messages, 1.5 MB appends, binary and 8-bit bodies.

## The first minute

```
#import <imap>
ImapClient c = Imap::connect("imap.example.org", 993, "tls");
if c.ok && c.login("ann@example.org", "password") {
    c.select("INBOX", true);
    i64[] ids = c.search("UNSEEN");
    if ids.len > 0 { String raw = c.fetch_message(ids[0]); }
}
c.logout();   c.free();
```

## The calls you need

| call | what it does |
|---|---|
| `Imap::connect(host, port, security)` | "tls", "starttls" or "none"; look at `c.ok`, `c.error` |
| `c.login(user, pass)` `c.login_xoauth2(user, token)` | true when the server said OK |
| `c.list(pattern)` | fills `c.f_name[i]` (as the server writes it) `c.f_flags[i]` `c.f_delim` |
| `c.select(folder, readonly)` | then `c.exists` `c.recent` `c.uidvalidity` `c.uidnext` |
| `c.search(criteria)` | UIDs: `ALL`, `UNSEEN`, `FROM "x"`, `SUBJECT "x"`, `SINCE 1-Jan-2026` |
| `c.fetch_headers(uid_set)` | `c.m_uid[i]` `m_flags[i]` `m_size[i]` `m_head[i]` |
| `c.fetch_message(uid)` | the whole message (the Seen flag is not set) |
| `c.store(set, "+FLAGS"/"-FLAGS"/"FLAGS", flags)` `c.expunge()` `c.append(folder, flags, raw)` | change the mailbox |
| `c.status` `c.text` `c.caps` `c.has(cap)` | the last answer and the capabilities |
| `Imap::utf7_decode` `utf7_encode` | folder names with letters outside ASCII |

## Mistakes that people make

* A password to a server with no TLS is refused (except 127.0.0.1 / localhost).
* `f_name` is the name as the server writes it (modified UTF-7): give it back to `select` as it is, and decode it with `Imap::utf7_decode` only to show it.
* The numbers are UIDs, not message numbers: a UID does not change when other messages are deleted; check `uidvalidity` when you cache.
* `fetch_headers("1:*")` on a big folder is big: ask for ranges.
* Not here yet: IDLE, partial body fetch, NAMESPACE, SORT / THREAD, CONDSTORE.
* Free the client; call `logout()` first.

## Memory

The headers of the last fetch and the last answer; a whole message is held in a String.

## Cost

One round trip for each command; `fetch_message` moves the message once.

## See also

`<mail>`, `<smtp>`, `<mime>`, `<oauth>` (to come).

## About (the header of the library)

```
imap 0.1.0 -- read and manage mail by IMAP4rev1 (RFC 3501): connect with TLS at once (993) or STARTTLS (143), log in (LOGIN or XOAUTH2), list the folders, select one, search, fetch the headers or the whole message, set flags, delete, append, log out.   #import <imap>   (license: MPL-2.0)
  using Imap;   // the short form: then write the calls without Imap::   (the full form Imap::name(...) always works)
  ImapClient c = Imap::connect("imap.example.org", 993, "tls");                      // security: "tls" (implicit), "starttls", "none" (a server of your own)
  if !c.ok { jerr << c.error << "\n"; return; }                                       // c.ok false: c.error says why; c.status ("OK" "NO" "BAD") and c.text are the last answer
  c.login("ann@example.org", "password");                                            // or c.login_xoauth2(user, access_token): true when the server said OK
  c.list("*");                                                                       // the folders: c.f_name[i], c.f_flags[i] (the text inside the brackets), c.f_delim
  c.select("INBOX", false);                                                          // true: read only (EXAMINE). Then c.exists, c.recent, c.uidvalidity, c.uidnext
  i64[] ids = c.search("UNSEEN");                                                    // UIDs (UID SEARCH with that text: ALL, UNSEEN, FROM "x", SINCE 1-Jan-2026 ...)
  c.fetch_headers("1:*");                                                            // a UID set: fills c.m_uid[i], c.m_flags[i], c.m_size[i], c.m_head[i] (the header bytes: give them to <mime>)
  String raw = c.fetch_message(uid);                                                 // the whole message (BODY.PEEK[]: the \Seen flag is not set)
  c.store(uid_set, "+FLAGS", "<flag>");   c.expunge();   c.append("Sent", "<flag>", raw);          // a flag is written with a backslash: Seen, Flagged, Deleted ... as in RFC 3501   c.logout();   c.free();
Safe by default: the certificate is checked, a password is never sent without TLS (refused, except to 127.0.0.1 / localhost), the secrets are not kept in c.error or c.text. A literal ({n}) is read with a limit of 100 MB; a line of 64 KB.
Folder names with letters outside ASCII are in "modified UTF-7": use Imap::utf7_decode / utf7_encode. Not here: IDLE, CONDSTORE, QRESYNC, SORT / THREAD, partial fetch of a body, NAMESPACE (planned).
```

## Example

File `examples/imap.jex`; build and run it:

```
jexcmp examples/imap.jex -o imap && ./imap
```

```jex
// folder names in IMAP are in modified UTF-7; and what a failed connection says (no server is needed)
#import <stdlib>
#import <imap>

fnv main() {
    jout << Imap::utf7_encode("Archive/ข่าว") << "\n";
    jout << Imap::utf7_decode("~peter/mail/&U,BTFw-/&ZeVnLIqe-") << "\n";
    ImapClient c = Imap::connect("localhost", 1, "starttls");
    jout << "connected: " << c.ok << "\n" << c.error << "\n";
    c.free();
}
```

Output:

```
Archive/&DgIOSA4yDic-
~peter/mail/台北/日本語
connected: false
cannot connect to localhost:1: cannot connect to 127.0.0.1: connection refused (nothing listens there) (error 111)
```
