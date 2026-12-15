# busy_test.py: the spinner of the library busy on a terminal (pty): frames are drawn, the exit status passes, no terminal draws nothing.
# python3 tests/busy_test.py   (needs examples/busy_demo.jex built as $TMPDIR/bd:  jexcmp examples/busy_demo.jex -o $TMPDIR/bd)
import os, pty, re, subprocess, sys, time
bd = os.path.join(os.environ.get('TMPDIR', '/tmp'), 'bd')
pid, fd = pty.fork()
if pid == 0:
    os.execv(bd, ['bd'])
out = b''
t = time.time()
while time.time() - t < 10:
    try:
        d = os.read(fd, 4096)
    except OSError:
        break
    if not d:
        break
    out += d
_, st = os.waitpid(pid, 0)
s = out.decode('utf8', 'replace')
frames = len(re.findall(r'[⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏]', s))
ok = frames > 8 and os.WEXITSTATUS(st) == 3 and 'the first answer is 41' in s and s.rstrip().endswith('the answer is 42')
r = subprocess.run([bd], capture_output=True)
# a program that ends without done: the helper goes away by itself (nothing of ours is left)
subprocess.run([bd, 'leave'], stdin=subprocess.DEVNULL)

ok = ok and r.returncode == 3 and b'\xe2\xa0' not in r.stderr and r.stdout == b'the first answer is 41\nthe answer is 42\n'
print('busy_test:', 'ok' if ok else 'FAIL', frames, 'frames')
sys.exit(0 if ok else 1)
