# a fake WebSocket server for the tests of the library websocket (never a real server): python3 tools/ws_fake.py PORT
# /echo   : answers every text in upper case; answers a close with a close; sends nothing by itself
# /silent : does the handshake and then says nothing at all (for the timeout)
# /dropcl : does the handshake, then closes the socket at once (a lost connection)
# /gateway /gateway-invalid /gateway-close /gateway-quiet /lastsession : a scripted Discord Gateway (see tests/discord_gateway_cases.jex)
import socket, hashlib, base64, struct, sys, threading, time, json
session = {"ident": "", "beats": []}
def frame(op, data, fin=True):
    n = len(data); h = bytes([(128 if fin else 0) | op])
    if n < 126: h += bytes([n])
    elif n < 65536: h += bytes([126]) + struct.pack('>H', n)
    else: h += bytes([127]) + struct.pack('>Q', n)
    return h + data
def readn(c, n):
    b = b''
    while len(b) < n:
        d = c.recv(n - len(b))
        if not d: raise EOFError
        b += d
    return b
def read_frame(c):
    h = readn(c, 2); op = h[0] & 15; n = h[1] & 127
    if n == 126: n = struct.unpack('>H', readn(c, 2))[0]
    elif n == 127: n = struct.unpack('>Q', readn(c, 8))[0]
    mk = readn(c, 4); data = bytes(b ^ mk[i % 4] for i, b in enumerate(readn(c, n)))
    return op, data
def send_json(c, o): c.sendall(frame(1, json.dumps(o).encode()))
def gateway(c, path):
    # the documented flow of the Discord Gateway: Hello (op 10) -> Identify (op 2) -> Ready; heartbeats (op 1, d = the last sequence number); op 7 reconnect; op 9 invalid session
    session["ident"] = {}; session["beats"] = []
    send_json(c, {"op": 10, "d": {"heartbeat_interval": 300}})
    if path == '/gateway-quiet': time.sleep(3); return
    if path == '/gateway-close': time.sleep(0.2); c.sendall(frame(8, b'\x0f\xa0going away')); time.sleep(0.2); return
    if path == '/gateway-invalid': read_frame(c); send_json(c, {"op": 9, "d": False}); time.sleep(0.5); return
    op, data = read_frame(c)                                            # the Identify
    session["ident"] = json.loads(data)
    c.sendall(frame(1, b'this is not json'))                            # a frame that is not JSON must be skipped
    send_json(c, {"op": 0, "s": 1, "t": "READY", "d": {"v": 10, "user": {"username": "bot", "bot": True}, "session_id": "abc"}})
    send_json(c, {"op": 0, "s": 2, "t": "MESSAGE_CREATE", "d": {"id": "55", "channel_id": "900", "content": "hi there \u0e01 \"q\"", "author": {"username": "ann", "bot": False}}})
    send_json(c, {"op": 0, "s": 3, "t": "MESSAGE_CREATE", "d": {"id": "56", "channel_id": "900", "content": "i am a bot", "author": {"username": "other", "bot": True}}})
    send_json(c, {"op": 0, "s": 4, "t": "GUILD_CREATE", "d": {"id": "777", "name": "g"}})
    send_json(c, {"op": 0, "s": None, "t": None, "d": {"nothing": True}})        # an event without a name or a number: not a problem
    c.settimeout(5)
    beats = 0
    try:
        while beats < 2:                                                # wait for two heartbeats by the timer of the client
            op, data = read_frame(c)
            if op == 1:
                o = json.loads(data)
                if o.get("op") == 1: session["beats"].append(o.get("d")); beats += 1; send_json(c, {"op": 11})
        send_json(c, {"op": 1, "d": None})                              # the server asks for a heartbeat at once
        while True:
            op, data = read_frame(c)
            o = json.loads(data) if op == 1 else {}
            if o.get("op") == 1: session["beats"].append(o.get("d")); break
        send_json(c, {"op": 7, "d": None})
        time.sleep(0.5)
    except Exception: pass
def serve(c):
    try:
        req = b''
        while b'\r\n\r\n' not in req: req += c.recv(1024)
        path = req.split(b' ')[1]
        key = [l.split(b': ')[1] for l in req.split(b'\r\n') if l.lower().startswith(b'sec-websocket-key')][0]
        acc = base64.b64encode(hashlib.sha1(key + b'258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest())
        c.sendall(b'HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ' + acc + b'\r\n\r\n')
        if path == b'/dropcl': c.close(); return
        if path == b'/silent': time.sleep(8); c.close(); return
        if path.startswith(b'/gateway'):
            gateway(c, path.decode()); return
        if path == b'/lastsession':
            c.sendall(frame(1, json.dumps(session, sort_keys=True).encode())); time.sleep(0.3); return
        while True:
            h = readn(c, 2); op = h[0] & 15; n = h[1] & 127
            if n == 126: n = struct.unpack('>H', readn(c, 2))[0]
            elif n == 127: n = struct.unpack('>Q', readn(c, 8))[0]
            mk = readn(c, 4); data = bytes(b ^ mk[i % 4] for i, b in enumerate(readn(c, n)))
            if op == 8: c.sendall(frame(8, b'\x03\xe8bye')); break
            if op == 9: c.sendall(frame(10, data))
            elif op == 1: c.sendall(frame(1, data.upper()))
    except Exception:
        pass
    finally:
        try: c.close()
        except Exception: pass
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('127.0.0.1', int(sys.argv[1]))); s.listen(5)
while True:
    c, _ = s.accept()
    threading.Thread(target=serve, args=(c,), daemon=True).start()
