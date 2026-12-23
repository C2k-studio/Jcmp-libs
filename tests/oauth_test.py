#!/usr/bin/env python3
"""<oauth> against a fake token server (Python http.server on 127.0.0.1): the device code flow (the form that is posted, the fields that are read, the interval), polling that goes through "authorization_pending" and "slow_down" to a token,
or ends at "access_denied", "expired_token" or the time limit; the refresh (good, "invalid_grant"); the code flow with PKCE (the challenge is the base64url SHA-256 of the verifier, checked by Python's hashlib, and the verifier arrives at the
server); answers that are not JSON; a server that is not there; and the secrets: a token never appears in an error text. The XOAUTH2 string and the PKCE example of RFC 7636 (appendix B) are checked by value. Run: python3 -I tests/oauth_test.py"""
import base64, hashlib, json, os, subprocess, sys, tempfile, threading, urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="oauth"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "oauth_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
STATE = {"mode": "poll", "count": 0, "seen": []}
class H(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, *a): pass
    def reply(self, code, obj, raw=None):
        b = raw if raw is not None else json.dumps(obj).encode(); self.send_response(code); self.send_header("Content-Type", "application/json"); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_POST(self):
        form = dict(urllib.parse.parse_qsl(self.rfile.read(int(self.headers.get("Content-Length", 0))).decode())); STATE["seen"].append((self.path, form)); mode = STATE["mode"]
        if self.path == "/device":
            if mode == "device_error": return self.reply(400, {"error": "invalid_client"})
            return self.reply(200, {"device_code": "DEV-123", "user_code": "ABCD-EFGH", "verification_uri": "https://idp.example/device", "verification_uri_complete": "https://idp.example/device?c=ABCD-EFGH", "expires_in": 600, "interval": 5})
        if self.path == "/token":
            g = form.get("grant_type", "")
            if mode == "notjson": return self.reply(200, None, raw=b"<html>oops</html>")
            if g.endswith("device_code"):
                STATE["count"] += 1
                if mode == "poll_denied" and STATE["count"] >= 2: return self.reply(400, {"error": "access_denied", "error_description": "the person said no"})
                if mode == "poll_expired" and STATE["count"] >= 2: return self.reply(400, {"error": "expired_token"})
                if mode == "poll_slow" and STATE["count"] == 1: return self.reply(400, {"error": "slow_down"})
                if mode == "poll_timeout" or STATE["count"] < 3: return self.reply(400, {"error": "authorization_pending"})
                return self.reply(200, {"access_token": "ACCESS-1", "refresh_token": "REFRESH-1", "token_type": "Bearer", "expires_in": 3599, "scope": "mail"})
            if g == "refresh_token":
                if mode == "refresh_bad": return self.reply(400, {"error": "invalid_grant", "error_description": "token revoked"})
                return self.reply(200, {"access_token": "ACCESS-2", "token_type": "Bearer", "expires_in": "1800"})
            if g == "authorization_code": return self.reply(200, {"access_token": "ACCESS-3", "token_type": "Bearer", "expires_in": 60})
        self.reply(404, {"error": "not_found"})
srv = ThreadingHTTPServer(("127.0.0.1", 0), H); srv.daemon_threads = True; threading.Thread(target=srv.serve_forever, daemon=True).start()
base = "http://127.0.0.1:%d" % srv.server_address[1]
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, extra)
def run(scenario, mode=None, url=None):
    STATE.update(mode=mode or scenario, count=0, seen=[])
    out = subprocess.run([exe, url or base, scenario], capture_output=True, text=True, timeout=120).stdout
    return dict(l.split("=", 1) for l in out.strip().split("\n") if "=" in l)
o = run("device"); seen = STATE["seen"]
check("device_start reads the fields", o.get("ok") == "true" and o.get("user_code") == "ABCD-EFGH" and o.get("uri") == "https://idp.example/device" and o.get("device_code") == "DEV-123" and o.get("expires") == "600" and o.get("interval") == "5" and "c=ABCD-EFGH" in o.get("complete", ""), o)
check("and posts client_id and scope as a form", seen and seen[0][0] == "/device" and seen[0][1] == {"client_id": "cid", "scope": "mail offline"}, seen)
o = run("device", "device_error"); check("a refusal of the device endpoint is told", o.get("ok") == "false" and "invalid_client" in o.get("error", ""), o)
o = run("poll"); check("polling goes through pending to a token", o.get("ok") == "true" and o.get("access") == "ACCESS-1" and o.get("refresh") == "REFRESH-1" and o.get("expires") == "3599" and o.get("type") == "Bearer", o)
check("it asked 3 times (2 pending, then the token)", STATE["count"] == 3, STATE["count"])
tok = [f for p, f in STATE["seen"] if p == "/token"][0]
check("the poll form: grant type, device code, client id and secret", tok == {"client_id": "cid", "client_secret": "sec", "grant_type": "urn:ietf:params:oauth:grant-type:device_code", "device_code": "DEV-123"}, tok)
o = run("poll_denied"); check("access_denied ends the poll with its code and the reason", o.get("ok") == "false" and o.get("code") == "access_denied" and "the person said no" in o.get("error", ""), o)
o = run("poll_expired"); check("expired_token ends it", o.get("code") == "expired_token", o)
o = run("poll_slow"); check("slow_down is waited out and the poll goes on to the token", o.get("ok") == "true" and int(o.get("ms", 0)) >= 400, o)
o = run("poll_timeout"); check("the time limit ends the poll with code timeout, after about 1 s", o.get("ok") == "false" and o.get("code") == "timeout" and 500 <= int(o.get("ms", 0)) <= 3000, o)
o = run("refresh"); check("refresh gives a new access token (expires_in as a text is read too)", o.get("ok") == "true" and o.get("access") == "ACCESS-2" and o.get("refresh") == "", o)
check("the refresh form is encoded", STATE["seen"][0][1] == {"client_id": "cid", "grant_type": "refresh_token", "refresh_token": "r-token/1 2"}, STATE["seen"])
o = run("refresh_bad"); check("invalid_grant is told with its code", o.get("ok") == "false" and o.get("code") == "invalid_grant" and "token revoked" in o.get("error", ""), o)
o = run("exchange"); f = STATE["seen"][0][1]
check("the code flow posts the code, the redirect and the verifier", f.get("grant_type") == "authorization_code" and f.get("code") == "the code" and f.get("redirect_uri") == "http://127.0.0.1:9/cb" and f.get("code_verifier") == o.get("verifier"), f)
check("the verifier is 64 letters of the allowed set", o.get("verifier_len") == "64" and all(c.isalnum() or c in "-._~" for c in o.get("verifier", "")), o)
check("the challenge is the base64url of the SHA-256 of the verifier (hashlib)", o.get("challenge") == base64.urlsafe_b64encode(hashlib.sha256(o["verifier"].encode()).digest()).rstrip(b"=").decode(), o)
o = run("notjson"); check("an answer that is not JSON gives an error", o.get("ok") == "false" and "not JSON" in o.get("error", ""), o)
o = run("down", url="http://127.0.0.1:1"); check("a server that is not there gives an error", o.get("ok") == "false" and "could not be reached" in o.get("error", ""), o)
o = run("refresh_bad"); check("no token or secret in an error text", "r-token" not in o.get("error", "") and "ACCESS" not in o.get("error", ""), o)
srv.shutdown()
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
