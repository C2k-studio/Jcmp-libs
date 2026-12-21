# `<web>` — an HTTP client for the APIs of the web (any method, headers, a body, the status), over http and https

Version 0.1.3 · source: [`libs/web.j`](../libs/web.j) · license MPL-2.0

## Install and use

```
jex install web        # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove web         # take it away
```

In your program:

```
#import <web>
```

Build: `jexcmp program.jex -o program`

## Guide

An HTTP client for APIs: any method, headers, a body, the status code, over http and https (TLS). `#import <web>` (it imports `<net>`).

```jk
#import <stdlib>
#import <web>
void main() {
    Result<HttpResponse, Error> rr = Web::get("https://api.github.com/zen", "User-Agent: demo");
    switch rr {
        Result::Ok(r): { cout << r.status << " " << r.body << "\n"; }
        Result::Err(e): { cout << "failed: " << e.message << "\n"; }
    }
}
```
* `Web::request(method, url, headers, body)`, `Web::get(url, headers)`, `Web::post_json(url, headers, json)`, `Web::post_form(url, headers, "a=1&b=2")`: `headers` is text with one header a line (`"A: x\r\nB: y"`, "" for none). Redirects (301 302 303 307 308) are followed up to 5 times; chunked answers are put together.
* `HttpResponse`: `status`, `head` (the header lines), `body`, `r.header("content-type")` (any case). A status of 400 or more is **not** an error: the text of the API is in `body`. Only a connection that fails is an `Error`.
* `Web::url_encode(s)`: the text for a query (`a b` -> `a%20b`).

## About (the header of the library)

```
web 0.1.3 -- an HTTP client for the APIs of the web (any method, headers, a body, the status), over http and https.   #import <web>   (needs <net>; license: MPL-2.0)
using Web;   // the short form: then write the calls without Web::   (the full form Web::name(...) always works)
HttpResponse r = Web::request("POST", "https://api.example.org/x", "Authorization: Bearer KEY", "{\"a\":1}")?;
jout << r.status << " " << r.body << "\n";          // r.header("content-type") reads a header of the answer
Web::get(url, headers)    Web::post_json(url, headers, json)    Web::post_form(url, headers, "a=1&b=2")
One request, one connection (Connection: close); redirects (301 302 303 307 308) are followed up to 5 times; chunked answers are put together.
An answer with a status of 400 or more is NOT an error here (r.status says it, r.body has the text of the API); only a connection that fails is an Error.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `HttpResponse`

| field | type | what it is |
|---|---|---|
| `status` | `i64` |  |
| `head` | `String` | the lines of the header, without the status line, each ended by \r\n |
| `body` | `String` |  |

| call | gives | what it does |
|---|---|---|
| `x.header(String name)` | `String` | the value of a header of the answer ("" when it is not there); the name in any case |

### struct `Web`

| call | gives | what it does |
|---|---|---|
| `Web::bad(ErrorKind k, String why)` | `Result<HttpResponse, Error>` |  |
| `Web::request_at(String method, String url, String headers, String body, i64 depth)` | `Result<HttpResponse, Error>` |  |
| `Web::request(String method, String url, String headers, String body)` | `Result<HttpResponse, Error>` |  |
| `Web::get(String url, String headers)` | `Result<HttpResponse, Error>` |  |
| `Web::post_json(String url, String headers, String json)` | `Result<HttpResponse, Error>` |  |
| `Web::post_form(String url, String headers, String form)` | `Result<HttpResponse, Error>` |  |
| `Web::url_encode(String s)` | `String` | text for a query: letters, digits and - _ . ~ stay, the other bytes become %XX |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
