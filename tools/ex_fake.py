#!/usr/bin/env python3
"""A fake app for tests/exapi_test.sh (a unix socket in a folder of the test; never the real cmf): python3 -I tools/ex_fake.py SOCKET_PATH
The protocol of exapi.j: the client sends the words parted by a zero byte and shuts down its sending side; the app answers one letter (0 done, 1 not done) and a text, and closes.
Every request is written to SOCKET_PATH.log as one line: the words joined by the bar | (a new line inside a word is written as \\n). Answers by the first word:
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
    elif w0 == 'bigtext': r = '0' + 'x' * 10000
    elif w0 == 'fail': r = '1no'
    else: r = '0'
    c.sendall(r.encode()); c.close()
