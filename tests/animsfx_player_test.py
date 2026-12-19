# animsfx_player_test.py: outside the app cmf a sound is played by a player that is found in PATH (here a pretend `paplay` that writes what it was asked to play);
# with no player the bell is written. Run:  python3 tests/animsfx_player_test.py   (needs $TMPDIR/sfx_play built from tests/sfx_play.jex)
import os, pty, select, subprocess, sys, tempfile, time
tmp = os.environ.get("TMPDIR", "/tmp")
exe = os.path.join(tmp, "sfx_play")
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
def run(path_dirs):
    env = dict(os.environ, PATH=path_dirs, TMPDIR=tmp)
    env.pop("CMF_API", None)
    pid, fd = pty.fork()
    if pid == 0:
        os.execve(exe, [exe], env)
    out = b""; t = time.time()
    while time.time() - t < 4:
        r, _, _ = select.select([fd], [], [], 0.2)
        if r:
            try: d = os.read(fd, 4096)
            except OSError: break
            if not d: break
            out += d
    return out.decode("utf8", "replace")
d = tempfile.mkdtemp()
mark = os.path.join(d, "played.txt")
fake = os.path.join(d, "paplay")
open(fake, "w").write('#!/bin/sh\necho "$1" > "%s"\n' % mark)
os.chmod(fake, 0o755)
sh_dir = os.path.dirname(subprocess.check_output(["which", "sh"]).decode().strip())
out = run(d + ":" + sh_dir)
expect("a player in PATH makes the sound real", "real=yes" in out)
time.sleep(0.5)
played = open(mark).read().strip() if os.path.exists(mark) else ""
expect("the player was asked to play the WAV file of the sound (%r)" % played, played.endswith("animsfx-radar_ping.wav"))
expect("the player is quiet: the screen has no bell", "\x07" not in out)
os.unlink(fake)
empty = tempfile.mkdtemp()
out2 = run(empty + ":" + sh_dir)
expect("without a player the sound is not real", "real=no" in out2)
expect("without a player the bell is written", "\x07" in out2)
print("animsfx player test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
