#!/usr/bin/env python3
"""gamelib in a pretend exshell (a pseudo terminal): where does the picture of a game go?
Usage: gamelib_popup_test.py GAME   (a program built from examples that opens a Game and ends on Esc)"""
import os, pty, select, sys, time

def run(args, env):
    pid, fd = pty.fork()
    if pid == 0:
        os.environ.clear()
        os.environ.update(env)
        os.execv(args[0], args)
    out, start, sent = b'', time.time(), False
    while time.time() - start < 15:
        r, _, _ = select.select([fd], [], [], 0.1)
        if r:
            try:
                d = os.read(fd, 65536)
            except OSError:
                break
            if not d:
                break
            out += d
        if not sent and time.time() - start > 1.0:
            os.write(fd, b'\x1b')
            sent = True
    try:
        os.kill(pid, 9)
    except OSError:
        pass
    os.waitpid(pid, 0)
    return out

def check(name, ok, out):
    if not ok:
        print('FAIL ' + name + ': ' + repr(out[:300]))
        sys.exit(1)
    print('ok   ' + name)

game = os.path.abspath(sys.argv[1])
base = {'TMPDIR': os.environ.get('TMPDIR', '/tmp'), 'HOME': os.environ.get('HOME', '/tmp')}
window, whole = b'\x1b]7777;gfx;open;', b'\x1b[?1049h'

o = run([game], dict(base, EXSHELL='1'))
check('in exshell the picture is in a window', window in o, o)
check('in exshell the terminal behind stays', whole not in o, o)
o = run([game, '-popup'], dict(base, EXSHELL='1'))
check('-popup is still understood', window in o and whole not in o, o)
o = run([game], dict(base, EXSHELL='1', GAMEJ_TERM='1'))
check('GAMEJ_TERM=1 draws in the terminal', window not in o and whole in o, o)
o = run([game], base)
check('another terminal is the screen', window not in o and whole in o, o)
