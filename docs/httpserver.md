# `<httpserver>` — a small HTTP/1.1 server

Version 0.1.0 · source: [`libs/httpserver.j`](../libs/httpserver.j) · license MPL-2.0

## Install and use

```
jex install httpserver        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove httpserver         # take it away
```

In your program:

```
#import <httpserver>
```

Build: `jexcmp program.jex -o program`

## What it is

A small HTTP/1.1 server on the std socket calls: wait for a client, read its request (method, path, query, headers, body), send an answer. It is the other half of `<web>`.

## The first minute

```
#import <httpserver>
Result<HttpListener, Error> r = Httpserver::listen(8080);
HttpListener s = r.take();
Result<HttpRequest, Error> q = s.next(30);
HttpRequest req = q.take();
s.reply(200, "text/plain", "hello " + req.param("name"));
```

## The calls you need

| call | what it does |
|---|---|
| `Httpserver::listen(port)` | a `HttpListener` (port 0: any; `s.port()`) |
| `s.next(seconds)` | the next request (an Error after the wait, or when the request is bad: the client already got a 4xx) |
| `req.method` `path` `query` `body` `header(name)` `param(name)` | the parts of a request |
| `s.reply(status, type, body)` | the answer; the connection is closed |
| `Httpserver::response(...)` `parse_request(raw)` `url_decode(...)` | the pure parts, for tests |
| `s.close()` | stops listening and frees memory |

## Mistakes that people make

* One reply for each request: a second `reply` is an Error. Call `next` again for the next client.
* Do not leave a loop on `next` without a way out: it returns an Error after the wait, so check a flag between calls.
* One thread: a slow client can hold the server for up to 5 s. For many clients put each `reply` on a `<threadpool>` job.
* No TLS, no keep-alive, no chunked request body: put a reverse proxy in front for the internet.
* `path` is decoded (`%2F` becomes `/`): check it before you open a file (`..`).

## Memory

A request is held in memory whole (head at most 16 KB, body at most 1 MB).

## Cost

One accept, a few reads, one write and one close for each request.

## See also

`<web>` (the client), `<net>`, `<udp>`, `<threadpool>`.

## About (the header of the library)

```
httpserver 0.1.0 -- a small HTTP/1.1 server: read one request at a time from a port, look at it, send an answer.   #import <httpserver>   (license: MPL-2.0)
  using Httpserver;   // the short form: then write the calls without Httpserver::   (the full form Httpserver::name(...) always works)
  Result<HttpListener, Error> r = Httpserver::listen(8080);   HttpListener s = r.take();     // port 0: the system picks one, s.port() tells which
  Result<HttpRequest, Error> q = s.next(30);          // waits at most 30 s for a client; the request: q.method ("GET"), q.path ("/a b"), q.query ("x=1&y=2"), q.body, q.header("content-type"), q.param("x")
  s.reply(200, "text/plain", "hello");                // sends the answer and closes that connection (Connection: close); one reply for each request
  HttpWire::response(404, "text/plain", "no")       // the text of an answer (status line, Content-Length, body), for tests or your own sending
One request at a time on one thread (a slow client holds the others for up to 5 s: the read limit); no keep-alive, no TLS, no chunked request bodies (the body needs Content-Length).
Limits: a head of 16 KB, a body of 1 MB: a request over them is refused with a 4xx answer and next() gives an error. Safe by default: a bad request never stops the server, next() gives an Error and you call it again.
```

## Example

File `examples/httpserver.jex`; build and run it:

```
jexcmp examples/httpserver.jex -o httpserver && ./httpserver
```

```jex
// a server that answers three requests (a client in the same program asks, to show the whole turn)
#import <stdlib>
#import <net>
#import <httpserver>

fnv main() {
    Result<HttpListener, Error> lr = Httpserver::listen(0);
    HttpListener s = lr.take();
    for k in 0..3 {
        Result<i64, Error> cr = Net::tcp_connect("127.0.0.1", s.port());
        i64 c = cr.take();
        Net::send(c, "GET /hello?name=World" + stg(k) + " HTTP/1.1\r\nHost: x\r\n\r\n");
        Result<HttpRequest, Error> qr = s.next(3);
        HttpRequest q = qr.take();
        s.reply(200, "text/plain", "Hello, " + q.param("name") + "! (path " + q.path + ")");
        Result<String, Error> ar = Net::recv(c, 4096);
        jout << ar.take() << "\n----\n";
        Net::close(c);
    }
    s.close();
}
```

Output:

```
HTTP/1.1 200 OK
Content-Type: text/plain
Content-Length: 28
Connection: close

Hello, World0! (path /hello)
----
HTTP/1.1 200 OK
Content-Type: text/plain
Content-Length: 28
Connection: close

Hello, World1! (path /hello)
----
debug: memory blocks never freed: 27
  leak: 16 bytes made in HttpWire__url_decode
  leak: 48 bytes made in Result__String_Error__take
  leak: 48 bytes made in HttpWire__url_decode
  leak: 48 bytes made in HttpParse__parse_request
  leak: 48 bytes made in HttpParse__parse_request
  leak: 80 bytes made in HttpParse__content_length
  leak: 48 bytes made in HttpParse__parse_request
  leak: 48 bytes made in HttpParse__parse_request
  leak: 48 bytes made in HttpParse__parse_request
  leak: 16 bytes made in HttpWire__url_decode
  leak: 48 bytes made in Result__String_Error__take
  leak: 48 bytes made in HttpWire__url_decode
  leak: 48 bytes made in HttpParse__parse_request
  leak: 48 bytes made in HttpParse__parse_request
  leak: 80 bytes made in HttpParse__content_length
  leak: 48 bytes made in HttpParse__parse_request
  leak: 48 bytes made in HttpParse__parse_request
  leak: 48 bytes made in HttpParse__parse_request
  leak: 16 bytes made in HttpWire__url_decode
  leak: 48 bytes made in HttpWire__url_decode
HTTP/1.1 200 OK
Content-Type: text/plain
Content-Length: 28
Connection: close

Hello, World2! (path /hello)
----
```
