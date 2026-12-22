#!/usr/bin/env python3
"""Turns a Haar cascade of OpenCV (the XML of opencv/data/haarcascades, the new format with <stages> and <features>) into the text format of the library <vision>.
Usage: python3 -I tools/cv_cascade_to_text.py haarcascade_frontalface_default.xml > face.txt
Only the stumps of the HAAR kind are converted (one internal node a weak classifier, which is what the cascades of face, eyes and bodies of OpenCV use); a tree of more nodes, a
tilted feature (<tilted>1</tilted>) or a LBP / HOG cascade gives an error text and exit code 1: the library does not read them.
The meaning (OpenCV, cascadedetect): a weak classifier is  internalNodes = "left right featureIndex threshold",  leafValues = "a b";  the answer is a when the feature value is under
threshold * (the standard deviation of the window * its area), else b; the stage passes when the sum of the answers is >= stageThreshold."""
import sys, xml.etree.ElementTree as ET
def convert(text):
    root = ET.fromstring(text)
    c = root.find("cascade") if root.tag != "cascade" else root
    if c is None: raise ValueError("no <cascade> element")
    ft = c.findtext("featureType", "HAAR").strip()
    if ft != "HAAR": raise ValueError("featureType %s is not read (HAAR only)" % ft)
    w = int(c.findtext("width")); h = int(c.findtext("height"))
    feats = []
    for f in c.find("features"):
        if (f.findtext("tilted") or "0").strip() not in ("0", ""): raise ValueError("a tilted feature is not read")
        feats.append([[float(v.rstrip(".")) if i == 4 else int(v) for i, v in enumerate(r.text.split())] for r in f.find("rects")])
    out = ["cascade %d %d" % (w, h)]
    for st in c.find("stages"):
        weaks = st.find("weakClassifiers")
        out.append("stage %r %d" % (float(st.findtext("stageThreshold")), len(weaks)))
        for wk in weaks:
            nodes = wk.findtext("internalNodes").split(); leaves = wk.findtext("leafValues").split()
            if len(nodes) != 4 or len(leaves) != 2: raise ValueError("a weak classifier that is not a stump (%d numbers) is not read" % len(nodes))
            fi = int(nodes[2]); rects = feats[fi]
            out.append("weak %r %r %r %d" % (float(nodes[3]), float(leaves[0]), float(leaves[1]), len(rects)))
            for r in rects: out.append("%d %d %d %d %r" % (r[0], r[1], r[2], r[3], float(r[4])))
    return "\n".join(out) + "\n"
if __name__ == "__main__":
    if len(sys.argv) != 2: sys.exit("usage: cv_cascade_to_text.py FILE.xml")
    try: sys.stdout.write(convert(open(sys.argv[1]).read()))
    except Exception as e: sys.exit("cv_cascade_to_text: %s" % e)
