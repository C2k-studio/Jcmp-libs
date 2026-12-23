# 6.4 A web server and a web client

For: someone new to the language. Subject: Networking. Assumes: lessons 12 and 18.
Next: [35-sqlite](35-sqlite.md)

## Teach

1. Save the program as `http.jex`; it needs `<cpu>` (threads), `<net>`, `<httpserver>` and `<web>`.
2. `Httpserver::listen(0)` opens a port that the system picks; `server.port()` says which.
3. The thread `serve` waits for a request with `server.next(10)` and answers it with `server.reply(status, type, body)`.
4. The main program asks with `Web::get(url, "")` and prints the status and the body; then it waits for the thread with `t.join()`.

**Exercise:** Add a third page `/time` that answers `noon` and ask for it (the loop and the thread must count 3).

## Read

A web page is a conversation: the client sends a request (a method, a path, headers), the server sends back a status (200 is fine, 404 is not found) and a body. Both sides are libraries here, and in this lesson they talk inside one program, on the address `127.0.0.1` (this computer only), so nothing leaves the machine. The server answers one request at a time; it needs its own thread because the client waits for the answer. A status of 400 or more is **not** an error for the client (`Web::get` gives it to you in `status`): only a connection that fails is. For a real site use `https://` (TLS 1.3 with a checked certificate); never put a secret in a URL.

## Show

```jex
#import <stdlib>
#import <cpu>
#import <net>
#import <httpserver>
#import <web>

HttpListener server;

// the server: answers two requests, then stops
void serve(void^ arg) {
    for k in 0..2 {
        Result<HttpRequest, Error> qr = server.next(10);
        HttpRequest q = qr.take();
        if q.path == "/hello" {
            server.reply(200, "text/plain", "Hello, " + q.param("name") + "!");
        } else {
            server.reply(404, "text/plain", "no such page");
        }
    }
}

void main() {
    Result<HttpListener, Error> lr = Httpserver::listen(0);
    server = lr.take();
    String base = "http://127.0.0.1:" + stg(server.port());
    Thread t = Thread::create(serve, (void^)0);
    HttpResponse a = Web::get(base + "/hello?name=Ann", "").unwrap();
    HttpResponse b = Web::get(base + "/other", "").unwrap();
    t.join();
    jout << a.status << " " << a.body << "\n";
    jout << b.status << " " << b.body << "\n";
    server.close();
}
```

Run it: `jexcmp 34-http.jex -o prog && ./prog`. The output is:

```text
200 Hello, Ann!
404 no such page
```

The first request is `/hello?name=Ann`: the server reads the parameter `name` and answers 200 `Hello, Ann!`. The second is `/other`: the server has no such page and answers 404. The client prints both, in the order it asked.
