#!/usr/bin/env python3
"""A fake app for tests/exapi_test.sh (a unix socket in a folder of the test; never the real cmf): python3 -I tools/ex_fake.py SOCKET_PATH
The protocol of exapi.j: the client sends the words parted by a zero byte and shuts down its sending side; the app answers one letter (0 done, 1 not done) and a text, and closes.
Every request is written to SOCKET_PATH.log as one line: the words joined by the bar | (a new line inside a word is written as \\n). Answers by the first word (camera: see libs/camera.j; the file SOCKET_PATH.nocam makes the camera refused, SOCKET_PATH.allow lets `camera request` say yes, SOCKET_PATH.mode makes a wrong frame answer):
version, paste, battery (a "charging" tail when the file SOCKET_PATH.chg exists), sysinfo, pick, apps, get (key color -> blue, else not done), bigtext (10000 letters), silent (no answer at all),
all the others: done with no text, and the word fail: not done with the text "no".  """
import socket, sys, os
path = sys.argv[1]
if os.path.exists(path): os.unlink(path)
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); s.bind(path); s.listen(5)
while True:
    c, _ = s.accept()
    data = b''
    while True:
        d = c.recv(4096)
        if not d: break
        data += d
    words = [w.decode('utf-8', 'replace') for w in data.split(b'\0')]
    with open(path + '.log', 'a') as f: f.write('|'.join(w.replace('\n', '\\n') for w in words) + '\n')
    w0 = words[0]
    if w0 == 'silent': c.close(); continue
    if w0 == 'version': r = '0cmf 0.1.120'
    elif w0 == 'paste': r = '0clipboard ก text'
    elif w0 == 'battery': r = '087' + (' charging' if os.path.exists(path + '.chg') else '')
    elif w0 == 'sysinfo': r = '0battery_pct 87\nplugged 1\ndisk /data 100 40'
    elif w0 == 'pick': r = '0/data/x/pic.png'
    elif w0 == 'apps': r = '0one\ntwo'
    elif w0 == 'get': r = '0blue' if len(words) > 1 and words[1] == 'color' else '1no such key'
    elif w0 == 'camera':
        sub = words[1] if len(words) > 1 else ''
        if sub == 'permission': r = '1denied' if os.path.exists(path + '.nocam') else '0granted'
        elif sub == 'request':
            if os.path.exists(path + '.allow'):
                try: os.unlink(path + '.nocam')
                except OSError: pass
                r = '0granted'
            else: r = '1denied'
        elif sub == 'list': r = '0back 640x480\nfront 640x480'
        elif sub == 'frame':
            fc, fw, fh = words[2], int(words[3]), int(words[4])
            if fw > 1920 or fh > 1080: r = '1too big'
            elif os.path.exists(path + '.nocam'): r = '1the camera is not allowed'
            elif os.path.exists(path + '.mode') and open(path + '.mode').read().strip() == 'badsize':
                fp = path + '.frame'; open(fp, 'wb').write(b'abc'); r = '0%s %d %d' % (fp, fw, fh)
            elif os.path.exists(path + '.mode') and open(path + '.mode').read().strip() == 'badanswer': r = '0no size here'
            elif os.path.exists(path + '.mode') and open(path + '.mode').read().strip() == 'missingfile': r = '0/no/such/dir/frame.rgba 4 4'
            elif os.path.exists(path + '.mode') and open(path + '.mode').read().strip() == 'huge': r = '0%s 5000 5000' % (path + '.frame')
            else:
                fp = path + '.frame'
                data = bytearray()
                for y in range(fh):
                    for x in range(fw): data += bytes([x * 255 // max(fw - 1, 1), y * 255 // max(fh - 1, 1), (x + y) & 255, 255])
                open(fp, 'wb').write(bytes(data)); r = '0%s %d %d' % (fp, fw, fh)
        else: r = '1unknown camera word'
    elif w0 == 'bigtext': r = '0' + 'x' * 10000
    elif w0 == 'fail': r = '1no'
    else: r = '0'
    c.sendall(r.encode()); c.close()
