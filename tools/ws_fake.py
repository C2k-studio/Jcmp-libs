# a fake WebSocket server for the tests of the library websocket (never a real server): python3 tools/ws_fake.py PORT
# /echo   : answers every text in upper case; answers a close with a close; sends nothing by itself
# /silent : does the handshake and then says nothing at all (for the timeout)
# /dropcl : does the handshake, then closes the socket at once (a lost connection)
import socket, hashlib, base64, struct, sys, threading, time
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
