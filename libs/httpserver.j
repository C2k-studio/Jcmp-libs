// httpserver 0.1.0 -- a small HTTP/1.1 server: read one request at a time from a port, look at it, send an answer.   #import <httpserver>   (license: MPL-2.0)
//   using Httpserver;   // the short form: then write the calls without Httpserver::   (the full form Httpserver::name(...) always works)
//   Result<HttpListener, Error> r = Httpserver::listen(8080);   HttpListener s = r.take();     // port 0: the system picks one, s.port() tells which
//   Result<HttpRequest, Error> q = s.next(30);          // waits at most 30 s for a client; the request: q.method ("GET"), q.path ("/a b"), q.query ("x=1&y=2"), q.body, q.header("content-type"), q.param("x")
//   s.reply(200, "text/plain", "hello");                // sends the answer and closes that connection (Connection: close); one reply for each request
//   HttpWire::response(404, "text/plain", "no")       // the text of an answer (status line, Content-Length, body), for tests or your own sending
// One request at a time on one thread (a slow client holds the others for up to 5 s: the read limit); no keep-alive, no TLS, no chunked request bodies (the body needs Content-Length).
// Limits: a head of 16 KB, a body of 1 MB: a request over them is refused with a 4xx answer and next() gives an error. Safe by default: a bad request never stops the server, next() gives an Error and you call it again.
#import <stdlib>
#import <net>

struct HttpWire {
    static String reason(i64 status) {
        if status == 200 { return "OK"; }
        if status == 201 { return "Created"; }
        if status == 204 { return "No Content"; }
        if status == 301 { return "Moved Permanently"; }
        if status == 302 { return "Found"; }
        if status == 304 { return "Not Modified"; }
        if status == 400 { return "Bad Request"; }
        if status == 401 { return "Unauthorized"; }
        if status == 403 { return "Forbidden"; }
        if status == 404 { return "Not Found"; }
        if status == 405 { return "Method Not Allowed"; }
        if status == 408 { return "Request Timeout"; }
        if status == 413 { return "Payload Too Large"; }
        if status == 431 { return "Request Header Fields Too Large"; }
        if status == 500 { return "Internal Server Error"; }
        if status == 501 { return "Not Implemented" ; }
        if status == 503 { return "Service Unavailable"; }
        return "Status";
    }
    // the whole answer: status line, Content-Type, Content-Length, Connection: close, an empty line, the body
    static String response(i64 status, String content_type, String body) {
        return "HTTP/1.1 " + stg(status) + " " + HttpWire::reason(status) + "\r\nContent-Type: " + content_type + "\r\nContent-Length: " + stg(body.len) + "\r\nConnection: close\r\n\r\n" + body;
    }
    // %41 -> A; plus_space: + -> space (a query, not a path)
    static String url_decode(String s, bool plus_space) {
        String o = "";
        i64 i = 0;
        while i < s.len {
            char c = s[i];
            if c == '%' && i + 2 < s.len + 0 && Net::http_hex_value(s[i + 1]) >= 0 && Net::http_hex_value(s[i + 2]) >= 0 {
                o.push((char)(Net::http_hex_value(s[i + 1]) * 16 + Net::http_hex_value(s[i + 2])));
                i += 3;
            } else if c == '+' && plus_space {
                o.push(' ');
                i += 1;
            } else {
                o.push(c);
                i += 1;
            }
        }
        return o;
    }
}

struct HttpRequest {
    String method;
    String path;               // percent-decoded
    String query;              // the text after ?, not decoded
    String version;
    String head;               // the header lines, one for each line, without the request line
    String body;

    // the value of a header (the name in any case), or ""
    String header(self, String name) {
        String want = Net::http_lower_ascii(name);
        String[] ls = self.head.split("\n");
        for i = 0 < ls.len; i++ {
            String l = ls[i];
            if l.len > 0 && l[l.len - 1] == '\r' { l = l.slice(0, l.len - 1); }
            i64 c = l.find(":");
            if c > 0 {
                String name = Net::http_lower_ascii(l.slice(0, c).trim());
                if name == want { return l.slice(c + 1, l.len).trim(); }
            }
        }
        return "";
    }
    // the value (decoded) of a name in the query, or ""
    String param(self, String name) {
        String[] ps = self.query.split("&");
        for i = 0 < ps.len; i++ {
            i64 e = ps[i].find("=");
            String k = ps[i];
            String v = "";
            if e >= 0 { k = ps[i].slice(0, e); v = ps[i].slice(e + 1, ps[i].len); }
            if HttpWire::url_decode(k, true) == name { return HttpWire::url_decode(v, true); }
        }
        return "";
    }
}

struct HttpParse {
    // the value of Content-Length in a head (no body: 0); -1 when it is not a number
    static i64 content_length(String head) {
        HttpRequest h;
        h.head = head;
        String v = h.header("content-length");
        if v.len == 0 { return 0; }
        if v.len > 9 { return 0 - 1; }
        for i = 0 < v.len; i++ { if v[i] < '0' || v[i] > '9' { return 0 - 1; } }
        return v.to_int();
    }

    // a request text (request line, headers, an empty line, the body) -> the parts; an Error when the request line is not "METHOD target HTTP/x.y"
    static Result<HttpRequest, Error> parse_request(String raw) {
        i64 e = raw.find("\r\n");
        if e < 0 { return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Parse, "no request line")); }
        String[] w = raw.slice(0, e).split(" ");
        if w.len != 3 || w[0].len == 0 || !w[2].starts_with("HTTP/") || !w[1].starts_with("/") {
            return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Parse, "the request line is not METHOD /target HTTP/1.1"));
        }
        for i = 0 < w[0].len; i++ { if w[0][i] < 'A' || w[0][i] > 'Z' { return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Parse, "the method is not in capital letters")); } }
        HttpRequest q;
        q.method = w[0];
        q.version = w[2];
        String target = w[1];
        i64 qm = target.find("?");
        q.query = "";
        if qm >= 0 { q.query = target.slice(qm + 1, target.len); target = target.slice(0, qm); }
        q.path = HttpWire::url_decode(target, false);
        i64 he = raw.find("\r\n\r\n");
        q.head = "";
        q.body = "";
        if he < 0 { q.head = raw.slice(e + 2, raw.len); return Result<HttpRequest, Error>::Ok(q); }
        if he > e { q.head = raw.slice(e + 2, he); }
        q.body = raw.slice(he + 4, raw.len);
        return Result<HttpRequest, Error>::Ok(q);
    }
}

struct HttpListener {
    i64[] st;                  // [0] the listening socket, [1] the connection that waits for a reply (-1 none); an array: a method gets a copy of the struct

    i64 port(self) { return Net::port_of(self.st[0]); }

    // waits at most `seconds` for a client, reads its request
    Result<HttpRequest, Error> next(self, i64 seconds) {
        if seconds < 1 { seconds = 1; }
        if self.st[1] >= 0 { Sys::close(self.st[1]); self.st[1] = 0 - 1; }
        Sys::set_receive_timeout(self.st[0], seconds);
        i64 c = Sys::accept(self.st[0]);
        while c == 0 - 4 { c = Sys::accept(self.st[0]); }
        if c < 0 {
            if c == 0 - 11 { return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Io, "no client came in " + stg(seconds) + " s")); }
            return Result<HttpRequest, Error>::Err(Net::fail("accept failed", c));
        }
        self.st[1] = c;
        Sys::set_receive_timeout(c, 5);
        String raw = "";
        i64 head_end = 0 - 1;
        while head_end < 0 {
            if raw.len > 16384 { self.refuse(431, "head too big"); return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Invalid, "the head of the request is over 16 KB")); }
            Result<String, Error> r = Net::recv(c, 4096);
            switch r {
                Result::Ok(v): {
                    if v.len == 0 { self.refuse(400, "no request"); return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Io, "the client closed before the head ended")); }
                    raw.append(v);
                }
                Result::Err(e): { self.refuse(408, "too slow"); return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Io, "the client did not finish its request: " + e.message)); }
            }
            head_end = raw.find("\r\n\r\n");
        }
        i64 want = HttpParse::content_length(raw.slice(0, head_end));
        if want < 0 { self.refuse(400, "bad Content-Length"); return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Parse, "Content-Length is not a number")); }
        if want > 1048576 { self.refuse(413, "body too big"); return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Invalid, "the body is over 1 MB")); }
        while raw.len < head_end + 4 + want {
            Result<String, Error> r = Net::recv(c, 65536);
            switch r {
                Result::Ok(v): {
                    if v.len == 0 { self.refuse(400, "body cut"); return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Io, "the client closed before the body ended")); }
                    raw.append(v);
                }
                Result::Err(e): { self.refuse(408, "too slow"); return Result<HttpRequest, Error>::Err(Error::make(ErrorKind::Io, "the client did not finish its body: " + e.message)); }
            }
        }
        Result<HttpRequest, Error> q = HttpParse::parse_request(raw.slice(0, head_end + 4 + want));
        if q.is_err() { self.refuse(400, "bad request"); }
        return q;
    }

    void refuse(self, i64 status, String why) {
        Net::send(self.st[1], HttpWire::response(status, "text/plain", why + "\n"));
        Sys::close(self.st[1]);
        self.st[1] = 0 - 1;
    }

    // the answer to the request that next() gave; the connection is closed. An Error when there is no request waiting for an answer.
    Result<i64, Error> reply(self, i64 status, String content_type, String body) {
        if self.st[1] < 0 { return Result<i64, Error>::Err(Error::make(ErrorKind::Invalid, "no request is waiting for an answer")); }
        Result<i64, Error> r = Net::send(self.st[1], HttpWire::response(status, content_type, body));
        Sys::close(self.st[1]);
        self.st[1] = 0 - 1;
        return r;
    }

    i64 close(self) {
        if self.st[1] >= 0 { Sys::close(self.st[1]); }
        i64 r = Sys::close(self.st[0]);
        self.st.free();
        return r;
    }
}

struct Httpserver {
    static i64 content_length(String head) { return HttpParse::content_length(head); }
    static Result<HttpRequest, Error> parse_request(String raw) { return HttpParse::parse_request(raw); }
    static String reason(i64 status) { return HttpWire::reason(status); }
    static String response(i64 status, String content_type, String body) { return HttpWire::response(status, content_type, body); }
    static String url_decode(String s, bool plus_space) { return HttpWire::url_decode(s, plus_space); }

    static Result<HttpListener, Error> listen(i64 port) {
        if port < 0 || port > 65535 { return Result<HttpListener, Error>::Err(Error::make(ErrorKind::Invalid, "a port is 0 .. 65535")); }
        Result<i64, Error> r = Net::tcp_listen(port);
        switch r {
            Result::Ok(fd): {
                HttpListener l;
                l.st = arr(2);
                l.st.push(fd);
                l.st.push(0 - 1);
                return Result<HttpListener, Error>::Ok(l);
            }
            Result::Err(e): { return Result<HttpListener, Error>::Err(Error::make(e.kind, e.message)); }
        }
        return Result<HttpListener, Error>::Err(Error::make(ErrorKind::Other, "listen"));
    }





}
