// websocket 0.3.1 -- a WebSocket client (RFC 6455) over ws and wss.   #import <websocket>   (needs <net>; license: MPL-2.0)
//   using Websocket;   // the short form: then write the calls without Websocket::   (the full form Websocket::name(...) always works)
//   WebSocket ws = Ws::connect("wss://gateway.discord.gg/?v=10&encoding=json", "")?;
//   ws.send_text("{\"op\":1}");
//   WsMessage m = ws.recv()?;           // m.kind: 1 text, 2 binary, 8 closed (m.text = the reason); pings are answered by recv itself
//   WsMessage w = ws.recv_wait(500);    // waits at most 500 ms: kind 0 when nothing came (to send a heartbeat in between)
//   ws.set_timeout(30000);              // a silent server: recv gives kind 8 with the reason "timeout" after 30 seconds (the default is to wait for ever)
//   ws.close();                         // sends close, waits up to 1 second for the answer, closes the socket; free(ws) does it too if you forget
// recv waits for the next whole message (fragments are put together). It is blocking: use a thread (<tasks>) when the program has other work.
// The answer "Sec-WebSocket-Accept" is not checked (no SHA-1 yet); the status 101 is.

#import <net>

struct WsMessage {
    i64 kind;                          // 1 text, 2 binary, 8 the connection was closed
    String text;                       // the bytes of the message
    void free(self) { self.text.free(); }
}

struct WebSocket {
    static WsMessage msg(i64 kind, String text) {
        WsMessage m;
        m.kind = kind;
        m.text = text + "";
        return m;
    }

    i64 secure;
    i64 h;
    bool open;
    String buf;                        // bytes read but not used yet
    i64 timeout_s;                     // 0: wait for ever; else the seconds that the socket waits for a byte (set_timeout)
    String why;                        // why the connection was lost, for the message of kind 8
    void free(self) {                  // the connection is closed when you forget to, and the buffers go
        if self.open { self.close(); }
        self.buf.free();
        self.why.free();
    }

    // more bytes in buf until it has n; false when the connection is gone
    bool need(self, i64 n) {
        while self.buf.len < n {
            String piece = "";
            switch Net::http_chan_recv(self.secure, self.h, 8192) {
                Result::Ok(t): { piece = t; }
                Result::Err(e): {
                    self.open = false;
                    if self.timeout_s > 0 { self.why = "timeout: the server was silent for " + stg(self.timeout_s) + " s"; } else { self.why = "connection lost"; }
                    return false;
                }
            }
            if piece.len == 0 { self.open = false; self.why = "connection closed by the server"; return false; }
            self.buf = self.buf + piece;
        }
        return true;
    }

    // one frame: opcode 1 text, 2 binary, 8 close, 9 ping, 10 pong; the bytes are masked as a client must
    bool send_frame(self, i64 op, String data) {
        if !self.open { return false; }
        String f = "";
        f.push((char)(128 + op));
        i64 n = data.len;
        if n < 126 { f.push((char)(128 + n)); }
        else if n < 65536 { f.push((char)(128 + 126)); f.push((char)((n >> 8) & 255)); f.push((char)(n & 255)); }
        else {
            f.push((char)(128 + 127));
            for k = 0 < 8; k++ { f.push((char)((n >> (8 * (7 - k))) & 255)); }
        }
        char mk[4];
        Sys::random(@mk, 4);
        for k = 0 < 4; k++ { f.push(mk[k]); }
        for i = 0 < n; i++ { f.push((char)((data[i] xor mk[i % 4]) & 255)); }
        switch Net::http_chan_send(self.secure, self.h, f) {
            Result::Ok(x): { return true; }
            Result::Err(e): { self.open = false; self.why = "send failed"; return false; }
        }
        return false;
    }

    bool send_text(self, String text) { return self.send_frame(1, text); }
    bool send_binary(self, String data) { return self.send_frame(2, data); }
    bool ping(self, String data) { return self.send_frame(9, data); }                 // the answer (pong) is skipped by recv; a server that does not answer shows up as a timeout

    // ms of silence after which recv gives up (the socket waits in whole seconds, so 1500 ms is 2 s); 0 waits for ever. The connection is treated as lost then.
    void set_timeout(self, i64 ms) {
        i64 sec = 0;
        if ms > 0 { sec = (ms + 999) / 1000; }
        self.timeout_s = sec;
        if self.open { Sys::set_receive_timeout(self.fd(), sec); }
    }

    // the next message; ping is answered, pong is skipped; a close frame (or a lost connection) gives kind 8
    WsMessage recv(self) {
        String msg = "";
        i64 kind = 0;
        while true {
            if !self.need(2) { return WebSocket::msg(8, self.why + ""); }
            i64 b0 = self.buf[0] & 255;
            i64 b1 = self.buf[1] & 255;
            i64 op = b0 & 15;
            bool fin = (b0 & 128) != 0;
            i64 len = b1 & 127;
            i64 p = 2;
            if len == 126 {
                if !self.need(4) { return WebSocket::msg(8, self.why + ""); }
                len = ((self.buf[2] & 255) << 8) | (self.buf[3] & 255);
                p = 4;
            } else if len == 127 {
                if !self.need(10) { return WebSocket::msg(8, self.why + ""); }
                len = 0;
                for k = 2 < 10; k++ { len = (len << 8) | (self.buf[k] & 255); }
                p = 10;
            }
            if !self.need(p + len) { return WebSocket::msg(8, self.why + ""); }
            String payload = self.buf.slice(p, p + len) + "";
            String left = self.buf.slice(p + len, self.buf.len) + "";
            self.buf = left;
            if op == 9 { self.send_frame(10, payload); continue; }
            if op == 10 { continue; }
            if op == 8 {
                self.send_frame(8, "");
                self.open = false;
                String why = "";
                if payload.len > 2 { why = payload.slice(2, payload.len) + ""; }
                return WebSocket::msg(8, why);
            }
            if op == 1 || op == 2 { kind = op; msg = payload; } else { msg = msg + payload; }
            if fin { return WebSocket::msg(kind, msg); }
        }
        return WebSocket::msg(8, "");
    }

    // the file number under the connection (for a TLS connection: the socket below it)
    i64 fd(self) {
        if self.secure == 0 { return self.h; }
        return Crypto::tls_geti((char^)self.h, 0);
    }

    // like recv, but waits at most ms milliseconds for something to arrive: kind 0 and text "" when nothing came (the connection stays open)
    WsMessage recv_wait(self, i64 ms) {
        if self.open && self.buf.len < 2 {
            char pfd[8];
            char ts[16];
            for i = 0 < 8; i++ { pfd[i] = 0; }
            for i = 0 < 16; i++ { ts[i] = 0; }
            i64 f = self.fd();
            pfd[0] = (char)(f & 255);
            pfd[1] = (char)((f >> 8) & 255);
            pfd[2] = (char)((f >> 16) & 255);
            pfd[3] = (char)((f >> 24) & 255);
            pfd[4] = 1;                                     // POLLIN
            i64 sec = ms / 1000;
            i64 nsec = (ms % 1000) * 1000000;
            for k = 0 < 8; k++ { ts[k] = (char)((sec >> (8 * k)) & 255); }
            for k = 0 < 8; k++ { ts[8 + k] = (char)((nsec >> (8 * k)) & 255); }
            i64 rc = Sys::ppoll(@pfd, 1, @ts);
            if rc <= 0 { return WebSocket::msg(0, ""); }
        }
        return self.recv();
    }

    void close(self) {
        if self.open {
            self.send_frame(8, "");
            // the clean end: wait (at most 1 second) for the close of the server before the socket goes
            Sys::set_receive_timeout(self.fd(), 1);
            self.timeout_s = 1;
            while self.need(2) {
                i64 op = self.buf[0] & 15;
                i64 len = self.buf[1] & 127;
                i64 p = 2;
                if len == 126 { if !self.need(4) { break; } len = ((self.buf[2] & 255) << 8) | (self.buf[3] & 255); p = 4; }
                else if len == 127 { break; }
                if !self.need(p + len) { break; }
                String left = self.buf.slice(p + len, self.buf.len) + "";
                self.buf = left;
                if op == 8 { break; }
            }
        }
        if self.h != 0 { Net::http_chan_close(self.secure, self.h); }
        self.open = false;
        self.h = 0;
    }
}

// Ws::connect makes a WebSocket (a separate struct: a struct cannot give a Result of itself from its own functions)
struct Ws {
    static Result<WebSocket, Error> bad(ErrorKind k, String why) {
        return Result<WebSocket, Error>::Err(Error::make(k, why));
    }

    // headers: extra lines for the handshake, separated by \r\n ("" for none)
    static Result<WebSocket, Error> connect(String url, String headers) {
        i64 secure = 0;
        i64 plen = 5;
        i64 port = 80;
        if url.starts_with("wss://") { secure = 1; plen = 6; port = 443; }
        else if !url.starts_with("ws://") { return Ws::bad(ErrorKind::Invalid, "not a ws or wss address: " + url); }
        String rest = url.slice(plen, url.len);
        i64 slash = rest.find("/");
        String hostport = rest;
        String path = "/";
        if slash >= 0 {
            hostport = rest.slice(0, slash);
            path = rest.slice(slash, rest.len);
        }
        String host = hostport;
        i64 colon = hostport.find(":");
        if colon >= 0 {
            host = hostport.slice(0, colon);
            String ps = hostport.slice(colon + 1, hostport.len);
            port = 0;
            for i = 0 < ps.len; i++ {
                if ps[i] < '0' || ps[i] > '9' { return Ws::bad(ErrorKind::Invalid, "bad port in " + url); }
                port = port * 10 + (ps[i] - '0');
            }
        }
        if host.len == 0 { return Ws::bad(ErrorKind::Invalid, "no host in " + url); }
        i64 h = 0;
        switch Net::http_open(host, port, secure) {
            Result::Ok(x): { h = x; }
            Result::Err(e): { return Ws::bad(e.kind, e.message); }
        }
        char kb[16];
        Sys::random(@kb, 16);
        String raw = "";
        for i = 0 < 16; i++ { raw.push(kb[i]); }
        String req = "GET " + path + " HTTP/1.1\r\nHost: " + hostport + "\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: " + Base64::encode(raw) + "\r\nSec-WebSocket-Version: 13\r\nUser-Agent: j2k-websocket\r\n";
        if headers.len > 0 { req = req + headers + "\r\n"; }
        req = req + "\r\n";
        switch Net::http_chan_send(secure, h, req) {
            Result::Ok(n): { }
            Result::Err(e): { Net::http_chan_close(secure, h); return Ws::bad(e.kind, e.message); }
        }
        String got = "";
        i64 he = 0 - 1;
        while he < 0 {
            String piece = "";
            switch Net::http_chan_recv(secure, h, 4096) {
                Result::Ok(t): { piece = t; }
                Result::Err(e): { Net::http_chan_close(secure, h); return Ws::bad(e.kind, e.message); }
            }
            if piece.len == 0 { Net::http_chan_close(secure, h); return Ws::bad(ErrorKind::Io, host + " closed the connection in the handshake"); }
            got = got + piece;
            he = got.find("\r\n\r\n");
        }
        String head = got.slice(0, he);
        if !head.starts_with("HTTP/1.1 101") {
            Net::http_chan_close(secure, h);
            String line = head;
            i64 eol = head.find("\r\n");
            if eol >= 0 { line = head.slice(0, eol); }
            return Ws::bad(ErrorKind::Io, "the server did not upgrade: " + line);
        }
        WebSocket ws;
        ws.secure = secure;
        ws.h = h;
        ws.open = true;
        ws.buf = got.slice(he + 4, got.len) + "";
        ws.timeout_s = 0;
        ws.why = "connection lost";
        return Result<WebSocket, Error>::Ok(ws);
    }

}

