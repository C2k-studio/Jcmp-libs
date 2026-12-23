# `<cookie>` — HTTP cookies (RFC 6265): read and write Cookie and Set-Cookie, and a jar that picks what to send

Version 0.1.0 · source: [`libs/cookie.j`](../libs/cookie.j) · license MPL-2.0

## Install and use

```
jex install cookie        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove cookie         # take it away
```

In your program:

```
#import <cookie>
```

Build: `jexcmp program.jex -o program`

## What it is

Reads a Cookie header (a server) and a Set-Cookie header (a client), writes a Set-Cookie value, and keeps a jar for a client: it stores what responses set and gives the Cookie header for a request, by the rules of RFC 6265 (domain match, path match, default path, Max-Age before Expires, Secure, longer paths first). Dates are checked against Python for 500 instants, Set-Cookie headers against attributes known by construction.

## The first minute

```
#import <cookie>
CookieJar j = Cookie::jar();
j.store("example.org", "/login", true, "sid=abc; Path=/; Max-Age=3600; Secure", now_ms);
String h = j.header_for("www.example.org", "/inbox", true, now_ms);   // "" or "sid=abc"
CookieList l = Cookie::parse_request("a=1; b=2");   // l.get("b")
```

## The calls you need

| call | what it does |
|---|---|
| `Cookie::parse_request(header)` | `CookieList`: `get` `has` `count` `name(i)` `value(i)` |
| `Cookie::parse_set(header)` | `SetCookie`: `ok` `name` `value` `domain` `path` `max_age` `expires_ms` `secure` `http_only` `same_site` |
| `Cookie::set_header(name, value, path, domain, max_age, secure, http_only, same_site)` | a Set-Cookie value, or "" when the name or value is not allowed |
| `Cookie::jar()` `j.store(host, path, https, header, now_ms)` `j.header_for(host, path, https, now_ms)` | the client side |
| `Cookie::date_ms` `domain_match` `path_match` `default_path` | the pieces |

## Mistakes that people make

* The time is a parameter (ms since 1970): the jar never reads the clock.
* There is no public suffix list: `Domain=co.uk` is not refused (a bare `Domain=org` is).
* SameSite is read and written but not enforced; there is no check of cookie prefixes.
* The jar is in memory only: saving it is up to you.
* Free the jar, the list and the `SetCookie`.

## Memory

A few strings for each cookie.

## Cost

The jar is searched in order: fine for hundreds of cookies.

## See also

`<web>`, `<httpserver>`, `<url>`.

## About (the header of the library)

```
cookie 0.1.0 -- HTTP cookies (RFC 6265): read a Cookie header and a Set-Cookie header, write them, and a jar that keeps the cookies of many sites and picks the ones to send.   #import <cookie>   (license: MPL-2.0)
  using Cookie;   // the short form: then write the calls without Cookie::   (the full form Cookie::name(...) always works)
  CookieList l = Cookie::parse_request("a=1; b=two");   l.get("b")   l.count()   l.name(i)   l.value(i)       // what a server reads from the Cookie header
  SetCookie c = Cookie::parse_set("id=abc; Path=/; Domain=example.org; Max-Age=3600; Secure; HttpOnly; SameSite=Lax");        // c.ok  c.name  c.value  c.domain  c.path  c.max_age (-1: none)  c.expires_ms (-1: none)  c.secure  c.http_only  c.same_site ("" "Lax" "Strict" "None")
  String header = Cookie::set_header("id", "abc", "/", "example.org", 3600, true, true, "Lax");      // a Set-Cookie value; refused (""): a name or value with a space, ';' or a control character
  CookieJar j = Cookie::jar();   j.store("example.org", "/app/x", true, "id=abc; Path=/; Max-Age=3600", now_ms);       // from a response: the host and the path of the request, is it https, the header, the time
  String send = j.header_for("www.example.org", "/app/y", true, now_ms);                                                // "id=abc; other=1" for a request, or ""
  Cookie::date_ms("Wed, 21 Oct 2015 07:28:00 GMT")   Cookie::domain_match(host, domain)   Cookie::path_match(request_path, cookie_path)   Cookie::default_path(request_path)
The rules (RFC 6265 section 5): a cookie with no Domain belongs to that host only; with a Domain it goes to that domain and its subdomains (a leading dot is ignored); a Domain that does not cover the request host, or is a bare
top-level word (no dot), is refused; Path matches a path or a "/" boundary under it; Max-Age wins over Expires; a time in the past (or Max-Age <= 0) removes the cookie; Secure cookies go only over https, and a Secure cookie is not stored
from a plain http response; the longer Path is sent first, then the older one. Not here: the public suffix list (so `Domain=co.uk` is not refused), SameSite checks between sites, cookie prefixes (__Host-), size limits of the browsers.
```

## Example

File `examples/cookie.jex`; build and run it:

```
jexcmp examples/cookie.jex -o cookie && ./cookie
```

```jex
// a jar: store the cookies of a response, then see what a later request sends
#import <stdlib>
#import <cookie>

fnv main() {
    CookieJar j = Cookie::jar();
    i64 now = 1800000000000;
    j.store("example.org", "/login", true, "sid=abc123; Path=/; Max-Age=3600; Secure; HttpOnly", now);
    j.store("www.example.org", "/", true, "theme=dark; Domain=example.org", now);
    jout << j.header_for("www.example.org", "/inbox", true, now + 1000) << "\n";
    jout << "[" << j.header_for("www.example.org", "/inbox", false, now + 1000) << "]\n";
    jout << Cookie::set_header("lang", "th", "/", "", 86400, false, false, "Lax") << "\n";
    j.free();
}
```

Output:

```
theme=dark
[theme=dark]
lang=th; Path=/; Max-Age=86400; SameSite=Lax
```
