#!/usr/bin/env python3
"""<xml> against Python's xml.etree.ElementTree (expat): the same tree for 300 documents (hand-made ones with entities, CDATA, comments, processing instructions, CRLF, attributes with tabs / new lines, a BOM, a DOCTYPE;
and random ones with Thai and emoji text), and the same refusal for 40 malformed documents. Both print one line for each node ("E name k=v|k=v" with the attributes sorted, "T text", one space of indent for each level).
Run: python3 -I tests/xml_test.py   (the last line is PASS n/n)"""
import os, random, subprocess, sys, tempfile
import xml.etree.ElementTree as ET
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
jc = os.environ.get("JCMP", os.path.expanduser("~/Jcmp/bin/jcmp"))
env = dict(os.environ, JCMP_LIB=os.path.expanduser("~/Jcmp/Library"), J2K_PATH=os.path.join(root, "libs"))
tmp = tempfile.mkdtemp(prefix="xmlt"); exe = os.path.join(tmp, "cases")
r = subprocess.run([jc, os.path.join(here, "xml_cases.jex"), "-o", exe], env=env, capture_output=True, text=True)
if r.returncode: print(r.stdout + r.stderr); print("FAILED build"); sys.exit(1)
def esc(s): return s.replace("\\", "\\\\").replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t").replace("|", "\\p").replace("=", "\\e")
def dump(e, depth, out):
    at = "|".join(esc(k) + "=" + esc(v) for k, v in sorted(e.attrib.items()))
    out.append(" " * depth + "E " + e.tag + " " + at)
    if e.text: out.append(" " * (depth + 1) + "T " + esc(e.text))
    for c in e:
        dump(c, depth + 1, out)
        if c.tail: out.append(" " * (depth + 1) + "T " + esc(c.tail))
def oracle(data):
    try: root_el = ET.fromstring(data)
    except ET.ParseError: return None
    out = []; dump(root_el, 0, out); return "\n".join(out)
def mine(data):
    p = os.path.join(tmp, "doc.xml"); open(p, "wb").write(data)
    o = subprocess.run([exe, p], capture_output=True, timeout=60).stdout.decode("utf-8", "replace").rstrip("\n")
    return None if o.startswith("ERROR") else o
n = bad = 0
def check(what, data):
    global n, bad
    n += 1
    a = oracle(data); b = mine(data)
    if a != b: bad += 1; print("FAIL", what, repr(data[:120]), "\n  expat:", repr(a)[:200], "\n  ours: ", repr(b)[:200])
valid = [
 b'<a/>', b'<a></a>', b'<a x="1" y=\'2\'>t</a>', b'<?xml version="1.0" encoding="UTF-8"?>\n<a>t</a>\n', b'\xef\xbb\xbf<a>bom</a>', b'<!-- c --><a><!-- inside -->x<!-- more -->y</a><!-- after -->',
 b'<a>&lt;&gt;&amp;&quot;&apos;</a>', b'<a x="&lt;&amp;&quot;&apos;&gt;"/>', b'<a>&#65;&#x42;&#x1F600;&#3585;</a>', b'<a><![CDATA[<b>&amp;</b>]]></a>', b'<a>x<![CDATA[y]]>z</a>', b'<a><![CDATA[]]></a>',
 b'<a>line1\r\nline2\rline3\nline4</a>', b'<a x="t\tn\nr\rcr\r\nend"/>', b'<a x="&#9;&#10;&#13;"/>', b'<a>  <b/>  <c/>  </a>', b'<a><?pi data?>t<?pi2?></a>',
 b'<!DOCTYPE a><a>d</a>', b'<!DOCTYPE a SYSTEM "a.dtd"><a>d</a>', b'<!DOCTYPE a [ <!ELEMENT a (#PCDATA)> ]><a>d</a>', b'<ns:a xmlns:ns="u"><ns:b ns:x="1"/></ns:a>'.replace(b"ns:", b"n_"),
 '<a>ก ข ค \U0001F600</a>'.encode(), '<ก x="ข">ค</ก>'.encode(), b'<a x = "1"  y = "2" />', b'<a><b><c><d><e>deep</e></d></c></b></a>', b'  <a/>  ', b'<a>\n</a>', b'<a x=""/>',
]
for i, d in enumerate(valid): check("valid %d" % i, d)
bad_docs = [
 b'', b'   ', b'text', b'<a>', b'<a></b>', b'<a><b></a></b>', b'<a/><b/>', b'<a/>text', b'<a x=1/>', b'<a x="1" x="2"/>', b'<a x="<"/>', b'<a>&unknown;</a>', b'<a>&amp</a>', b'<a>&#0;</a>', b'<a>&#xD800;</a>', b'<a>&#x110000;</a>',
 b'<a><!-- -- --></a>', b'<a><![CDATA[x</a>', b'<a><!-- x</a>', b'<1a/>', b'<a b/>', b'<a "x"/>', b'<a></a >x', b'< a/>', b'<a/ >', b'</a>', b'<a><b/></a><', b'<?xml version="1.0"?><?xml version="1.0"?><a/>', b'<a x="1"y="2"/>',
 b'<a>\x01</a>', b'<a><b/', b'<a x="1', b'<a>]]></a>', b'<a><</a>', b'<a>&</a>', b'<a x="&"/>', b'<a><b x="1" x="1"/></a>', b'<!DOCTYPE a><a>&e;</a>', b'<a>\xff</a>',
]
for i, d in enumerate(bad_docs):
    n += 1
    a = oracle(d); b = mine(d)
    if a is not None: print("NOTE: expat accepts bad doc", i, repr(d)); n -= 1; continue
    if b is not None: bad += 1; print("FAIL refusal", i, repr(d), "ours:", repr(b)[:100])
rnd = random.Random(20261224)
words = ["a", "b", "item", "x-y", "n.1", "_u", "ก", "ข1", "Ünï", "long_name_here"]
chars = ["a", "b", " ", "&", "<", ">", '"', "'", "\n", "\t", "ก", "ข", "\U0001F600", "é", "x", "1", "]", "]]"]
def rtext(): return "".join(rnd.choice(chars) for _ in range(rnd.randint(0, 12)))
def xesc(t, attr=False):
    t = t.replace("&", "&amp;").replace("<", "&lt;")
    if attr: t = t.replace('"', "&quot;")
    else: t = t.replace(">", "&gt;")
    return t
def rel(depth):
    name = rnd.choice(words); attrs = ""; seen = set()
    for _ in range(rnd.randint(0, 3)):
        k = rnd.choice(words)
        if k in seen: continue
        seen.add(k); attrs += ' %s="%s"' % (k, xesc(rtext(), True).replace("\n", rnd.choice(["\n", "&#10;", "\r\n"])))
    if depth > 3 or rnd.random() < 0.3:
        return "<%s%s/>" % (name, attrs) if rnd.random() < 0.5 else "<%s%s></%s>" % (name, attrs, name)
    body = ""
    for _ in range(rnd.randint(0, 4)):
        c = rnd.random()
        if c < 0.35: body += xesc(rtext())
        elif c < 0.5: body += "<![CDATA[" + rtext().replace("]]>", "]]") + "]]>"
        elif c < 0.6: body += "<!--" + rtext().replace("-", "_") + "-->"
        elif c < 0.65: body += "<?p " + rtext().replace("?", "q") + "?>"
        elif c < 0.7: body += "&#%d;" % rnd.choice([65, 233, 3585, 128512, 10])
        else: body += rel(depth + 1)
    return "<%s%s>%s</%s>" % (name, attrs, body, name)
for i in range(300):
    doc = ("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" if i % 3 == 0 else "") + ("<!-- top -->" if i % 5 == 0 else "") + rel(0) + ("\n" if i % 2 else "")
    check("random %d" % i, doc.encode())
# our own refusals: another encoding, and a reference to an entity of the DOCTYPE (never expanded here)
n += 1
if mine(b'<?xml version="1.0" encoding="ISO-8859-1"?><a/>') is not None: bad += 1; print("FAIL: another encoding is accepted")
n += 1
if mine(b'<!DOCTYPE a [<!ENTITY e "x">]><a>&e;</a>') is not None: bad += 1; print("FAIL: a DOCTYPE entity is expanded")
subprocess.run(["rm", "-r", tmp])
print("PASS %d/%d" % (n - bad, n) if not bad else "FAILED %d of %d" % (bad, n)); sys.exit(1 if bad else 0)
