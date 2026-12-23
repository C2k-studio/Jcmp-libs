# 6.5 Networking: cookies

For: someone new to the language. Subject: Networking. Assumes: lesson 6.
Next: [19-uploads](19-uploads.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Ask the jar for `www.example.org` and say which cookies you expect before you run it.

## Read

A web server remembers you with cookies: it sends `Set-Cookie` and your program must send the right ones back. `<cookie>` has a jar that follows RFC 6265. Here `sid` is host-only (no Domain), secure and lasts an hour; `theme` has `Domain=example.org`, so it goes to every host of that domain. Check by hand: a request to `example.org` over https sends both, the older first: `sid=abc123; theme=dark`; over plain http the Secure cookie is not sent: `theme=dark`. The builder writes the header a server sends: the order is Path, Domain, Max-Age, Secure, HttpOnly, SameSite. The time is a parameter (ms since 1970): the jar never reads the clock, so a test can say what time it is.

## Show

```jex
// a jar: store the cookies of a response, then see what a later request sends
#import <stdlib>
#import <cookie>

fnv main() {
    CookieJar j = Cookie::jar();
    i64 now = 1800000000000;
    j.store("example.org", "/login", true, "sid=abc123; Path=/; Max-Age=3600; Secure; HttpOnly", now);
    j.store("www.example.org", "/", true, "theme=dark; Domain=example.org", now);
    jout << j.header_for("example.org", "/inbox", true, now + 1000) << "\n";
    jout << "[" << j.header_for("example.org", "/inbox", false, now + 1000) << "]\n";
    jout << Cookie::set_header("lang", "th", "/", "", 86400, false, false, "Lax") << "\n";
    j.free();
}
```

Run it: `jexcmp 18-cookies.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
sid=abc123; theme=dark
[theme=dark]
lang=th; Path=/; Max-Age=86400; SameSite=Lax
```
