#!/usr/bin/env python3
"""popupcanvas in a pretend exshell (a pseudo terminal): the window opens with the right size, every present() puts W x H x 4 bytes in the
file, a touch reaches the program, a key ends it and the window is closed, the cross of the window ends it without a second close,
and outside exshell the program says so and ends.
Usage: popupcanvas_test.py DEMO     (a program built from examples/popupcanvas.jex: 320 x 200, an ellipse that follows the finger, ends on q)"""
import os, pty, re, select, sys, tempfile, time

W, H = 320, 200

def run(demo, work, plan, env_extra, timeout=30):
    """plan: the things the person does, one after each picture: a list of messages ('touch;D;250;150;0', 'gfx-closed') or a key string."""
    pid, fd = pty.fork()
    if pid == 0:
        os.environ['TMPDIR'] = work
        os.environ.pop('EXSHELL', None)
        os.environ.update(env_extra)
        os.execv(demo, [demo])
    def say(m): os.write(fd, b'\x1b]7777;' + m.encode() + b'\x07')
    buf, text, log, opened, pics, due = b'', b'', [], None, [], None
    t0 = time.time()
    plan = list(plan)
    while time.time() - t0 < timeout:
        r, _, _ = select.select([fd], [], [], 0.1)
        if fd in r:
            try: d = os.read(fd, 65536)
            except OSError: d = b''
            buf += d
            while True:
                m = re.search(rb'\x1b\]7777;gfx;([^\x07]*)\x07', buf)
                if not m: break
                text += buf[:m.start()]; buf = buf[m.end():]
                c = m.group(1).decode()
                if c.startswith('open;'):
                    _, w, h, path = c.split(';', 3); opened = (int(w), int(h), path); log.append('open %s %s' % (w, h))
                elif c == 'present':
                    w, h, path = opened
                    try: data = open(path, 'rb').read()
                    except FileNotFoundError: continue          # the program ended and took its file away before this message was read (late data of the pty)
                    pics.append(data); log.append('present %d bytes' % len(data))
                    if due is None and plan: due = time.time() + 0.3          # not pushed back by the next picture: this program draws every 100 ms
                elif c == 'close':
                    log.append('close')
        if due and time.time() >= due and plan:
            due = None; step = plan.pop(0)
            if isinstance(step, list):
                for s in step: say(s); time.sleep(0.05)
            else: os.write(fd, step.encode())
        p, status = os.waitpid(pid, os.WNOHANG)
        if p:
            try:
                while select.select([fd], [], [], 0.2)[0]:
                    d = os.read(fd, 65536)
                    if not d: break
                    buf += d
            except OSError: pass
            text += re.sub(rb'\x1b\][^\x07]*\x07', b'', buf)
            for m in re.finditer(rb'\x1b\]7777;gfx;close\x07', buf): log.append('close')
            return log, pics, text.decode(errors='replace'), os.waitstatus_to_exitcode(status)
    os.kill(pid, 9)
    return log, pics, text.decode(errors='replace'), 99

def pixel(data, x, y):
    i = (y * W + x) * 4
    return tuple(data[i:i + 4])           # blue, green, red, alpha

def check(name, ok, info=''):
    if not ok:
        print('FAIL ' + name + (': ' + str(info)[:300] if info else '')); sys.exit(1)
    print('ok   ' + name)

demo = os.path.abspath(sys.argv[1])
with tempfile.TemporaryDirectory() as work:
    # 1. in exshell: open, a picture of the right size, a touch moves the ellipse, a key ends it, the window is closed
    log, pics, text, rc = run(demo, work, [[('touch;D;250;150;0')], 'q'], {'EXSHELL': '1'})
    check('the window opens with its size', 'open %d %d' % (W, H) in log, log)
    check('every picture has W x H x 4 bytes', len(pics) >= 2 and all(len(p) == W * H * 4 for p in pics), [len(p) for p in pics])
    check('the first picture has the ellipse in the middle (the colour of the ellipse, blue green red alpha)', pixel(pics[0], 160, 100) == (60, 200, 255, 255), pixel(pics[0], 160, 100))
    check('the background is the colour that was cleared', pixel(pics[0], 5, 195) == (40, 20, 10, 255), pixel(pics[0], 5, 195))
    check('a touch moved the ellipse to the finger', pixel(pics[-1], 250, 150) == (60, 200, 255, 255) and pixel(pics[-1], 160, 100) != (60, 200, 255, 255), (pixel(pics[-1], 250, 150), pixel(pics[-1], 160, 100)))
    check('the program ended well and counted the touch', rc == 0 and 'touches 1' in text, (rc, text))
    check('the window was closed by the program (q)', log.count('close') == 1, log)
    check('the picture file is gone', not [f for f in os.listdir(work) if f.startswith('popupcanvas-fb-')], os.listdir(work))
    # 2. the cross of the window: the app says gfx-closed, the program ends and does not send a second close
    log, pics, text, rc = run(demo, work, [['gfx-closed']], {'EXSHELL': '1'})
    check('the cross ends the program', rc == 0, (rc, text))
    check('no close is sent after the app closed the window', log.count('close') == 0, log)
    # 3. outside exshell: no window, a clear message, a failure
    log, pics, text, rc = run(demo, work, [], {})
    check('outside exshell nothing is opened', not log, log)
    check('outside exshell the program says why and fails', rc == 1 and 'not the terminal of exshell' in text, (rc, text))
print('popupcanvas tests passed')
