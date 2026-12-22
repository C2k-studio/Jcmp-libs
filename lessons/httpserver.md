# Lesson: answer a web request

1. `#import <httpserver>` (and `<net>`).
2. Listen: `Result<HttpListener, Error> r = Httpserver::listen(8080); HttpListener s = r.take();` (port 0 lets the system choose; `s.port()` says which).
3. Wait for a client: `Result<HttpRequest, Error> q = s.next(30);`. When it is an Error (a bad request or nobody came), call `next` again.
4. Look at it: `req.method`, `req.path`, `req.param("name")`, `req.header("content-type")`, `req.body`.
5. Answer once: `s.reply(200, "text/plain", "hello");`. The connection is closed; go back to step 3.
6. At the end: `s.close();`. Try it with `curl http://127.0.0.1:8080/hello?name=Ann`.
