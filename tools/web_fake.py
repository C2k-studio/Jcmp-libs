#!/usr/bin/env python3
"""A fake web server for tests/web_server_test.sh (127.0.0.1 only, no network): python3 -I tools/web_fake.py PORT.
Routes (what each test of web / telegram expects is written in tests/web_cases.jex and tests/telegram_cases.jex):
  /echo?...            the request as the server saw it, as lines  key=value  (method, path, host, ua, auth, ctype, clen, extra, body)
  /status/NNN          status NNN, body "status NNN"       /json404   404 with a JSON body
  /redir/CODE          CODE (301 302 303 307 308) with  Location: /echo?r=CODE      /redirabs  302 to the absolute address of /echo
  /loop                302 to itself      /noloc  302 without a Location     /chunked  a chunked body    /badchunk  a chunk size that is not a number
  /multi               headers: X-Custom, Content-Type with other letter cases     /garbage  not HTTP at all     /nohead  a status line and no blank line
  /big                 100000 bytes of 'a' with a Content-Length
  /bot123:ABC/METHOD   the Telegram Bot API (getMe, getUpdates, sendMessage) with the examples of the Bot API documentation; /botBAD/... answers 401; /botBROKEN/... answers HTML 502
  /lastbody            the body and the content type of the last POST to a bot, as  type=...\\nbody=...
"""
import sys, json
from http.server import BaseHTTPRequestHandler, HTTPServer
last = {"type": "", "body": ""}
lastreq = {"method": "", "path": "", "auth": "", "type": "", "body": ""}

class H(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, *a): pass
    def send(self, code, body, ctype="text/plain", extra=None, chunked=False):
        b = body if isinstance(body, bytes) else body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        for k, v in (extra or []): self.send_header(k, v)
        if chunked:
            self.send_header("Transfer-Encoding", "chunked")
            self.send_header("Connection", "close"); self.end_headers()
            for part in (b"Hello, ", b"chunked ", b"world"):
                self.wfile.write(b"%x\r\n" % len(part) + part + b"\r\n")
            self.wfile.write(b"0\r\n\r\n")
        else:
            if self.command != "HEAD" or True: self.send_header("Content-Length", str(len(b)))
            self.send_header("Connection", "close"); self.end_headers()
            if self.command != "HEAD": self.wfile.write(b)
        self.close_connection = True
    def handle_any(self):
        n = int(self.headers.get("Content-Length", "0") or 0)
        body = self.rfile.read(n).decode("utf-8", "replace") if n else ""
        p = self.path
        if p.startswith("/echo"):
            self.send(200, "method=%s\npath=%s\nhost=%s\nua=%s\nauth=%s\nctype=%s\nclen=%s\nextra=%s\nbody=%s" % (
                self.command, p, self.headers.get("Host", ""), self.headers.get("User-Agent", ""), self.headers.get("Authorization", ""),
                self.headers.get("Content-Type", ""), self.headers.get("Content-Length", ""), self.headers.get("X-Extra", ""), body))
        elif p.startswith("/status/"): self.send(int(p[8:]), "status " + p[8:])
        elif p == "/json404": self.send(404, '{"error":"not here"}', "application/json")
        elif p.startswith("/redir/"): self.send(int(p[7:]), "moved", extra=[("Location", "/echo?r=" + p[7:])])
        elif p == "/redirabs": self.send(302, "moved", extra=[("Location", "http://127.0.0.1:%d/echo?r=abs" % self.server.server_port)])
        elif p == "/loop": self.send(302, "again", extra=[("Location", "/loop")])
        elif p == "/noloc": self.send(302, "no location")
        elif p == "/chunked": self.send(200, "", chunked=True)
        elif p == "/badchunk":
            self.wfile.write(b"HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\nConnection: close\r\n\r\nZZ\r\nhello\r\n0\r\n\r\n"); self.close_connection = True
        elif p == "/multi": self.send(200, "multi", "Text/Plain; charset=utf-8", extra=[("X-Custom", "Value One"), ("x-lower", "low")])
        elif p == "/garbage": self.wfile.write(b"this is not http at all\r\n\r\nbody"); self.close_connection = True
        elif p == "/nohead": self.wfile.write(b"HTTP/1.1 200 OK\r\nX: y"); self.close_connection = True
        elif p == "/big": self.send(200, "a" * 100000)
        elif p == "/lastbody": self.send(200, "type=%s\nbody=%s" % (last["type"], last["body"]))
        elif p == "/lastreq": self.send(200, "method=%s\npath=%s\nauth=%s\ntype=%s\nbody=%s" % (lastreq["method"], lastreq["path"], lastreq["auth"], lastreq["type"], lastreq["body"]))
        elif p.startswith("/channels/"):
            lastreq.update(method=self.command, path=p, auth=self.headers.get("Authorization", ""), type=self.headers.get("Content-Type", ""), body=body)
            parts = p.split("?")[0].split("/")            # "", channels, ID, messages
            cid = parts[2]
            if self.headers.get("Authorization", "") != "Bot GOODTOKEN": return self.send(401, json.dumps({"message": "401: Unauthorized", "code": 0}), "application/json")
            if cid == "999": return self.send(404, json.dumps({"message": "Unknown Channel", "code": 10003}), "application/json")
            if cid == "429": return self.send(429, json.dumps({"message": "You are being rate limited.", "retry_after": 0.5, "global": False}), "application/json")
            if cid == "500": return self.send(500, "<html>oops</html>", "text/html")
            if cid == "bad": return self.send(200, "this is not json", "text/plain")
            if self.command == "POST": return self.send(200, json.dumps({"id": "1004", "content": json.loads(body).get("content"), "author": {"id": "2", "username": "bot", "bot": True}}), "application/json")
            q = dict(x.split("=") for x in (p.split("?")[1].split("&") if "?" in p else []))
            msgs = [{"id": "1003", "content": "third", "author": {"id": "2", "username": "bob", "bot": True}},
                    {"id": "1002", "content": "second \u0e01 \"q\"", "author": {"id": "3", "username": "ann"}},
                    {"id": "1001", "content": "first", "author": {"id": "3", "username": "ann", "bot": False}}]
            after = int(q.get("after", "0")); lim = int(q.get("limit", "50"))
            self.send(200, json.dumps([m for m in msgs if int(m["id"]) > after][:lim]), "application/json")
        elif p.startswith("/bot"):
            tok, _, method = p[4:].partition("/")
            if tok == "BROKEN": return self.send(502, "<html><body>Bad Gateway</body></html>", "text/html")
            if tok == "BAD": return self.send(401, json.dumps({"ok": False, "error_code": 401, "description": "Unauthorized"}), "application/json")
            last["type"] = self.headers.get("Content-Type", ""); last["body"] = body
            req = json.loads(body) if body else {}
            if method == "getMe":
                r = {"ok": True, "result": {"id": 123456789, "is_bot": True, "first_name": "TestBot", "username": "test_bot", "can_join_groups": True}}
            elif method == "sendMessage":
                if req.get("chat_id") == 0: r = {"ok": False, "error_code": 400, "description": "Bad Request: chat not found"}
                else: r = {"ok": True, "result": {"message_id": 7, "chat": {"id": req.get("chat_id")}, "text": req.get("text")}}
            elif method == "getUpdates":
                off = req.get("offset", 0)
                ups = [
                    {"update_id": 100, "message": {"message_id": 1, "from": {"id": 5, "is_bot": False, "first_name": "Ann", "username": "ann"}, "chat": {"id": 5, "type": "private"}, "date": 1, "text": "hello"}},
                    {"update_id": 101, "edited_message": {"message_id": 1, "chat": {"id": 5}, "text": "edited"}},
                    {"update_id": 102, "message": {"message_id": 2, "from": {"id": 6, "first_name": "Bo"}, "chat": {"id": 6, "type": "private"}, "date": 2, "sticker": {"file_id": "x"}}},
                    {"update_id": 103, "message": {"message_id": 3, "from": {"id": 7, "username": "bob"}, "chat": {"id": -1001234567890, "type": "supergroup"}, "date": 3, "text": "สวัสดี \"quoted\" \\ end"}},
                ]
                r = {"ok": True, "result": [u for u in ups if u["update_id"] >= off]}
            else: r = {"ok": False, "error_code": 404, "description": "Not Found"}
            self.send(200, json.dumps(r), "application/json")
        else: self.send(404, "no route " + p)
    do_GET = do_POST = do_PUT = do_DELETE = do_HEAD = do_PATCH = handle_any

HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
