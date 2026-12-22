#!/usr/bin/env python3
"""tools/cv_cascade_to_text.py: an XML in the layout of the cascades of OpenCV (written here by hand from that layout: width, height, stages with stageThreshold and weakClassifiers
(internalNodes "0 -1 index threshold", leafValues), features with rects "x y w h weight." ) must give the text format of <vision>: the same cascade as tests/vision_test.jex uses.
Run: python3 -I tests/cv_cascade_test.py   (the last line is PASS n/n)"""
import os, sys, subprocess
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(here, "..", "tools"))
import cv_cascade_to_text as cv
XML = """<?xml version="1.0"?>
<opencv_storage>
<cascade type_id="opencv-cascade-classifier"><stageType>BOOST</stageType>
  <featureType>HAAR</featureType>
  <height>8</height>
  <width>8</width>
  <stageParams><maxWeakCount>2</maxWeakCount></stageParams>
  <featureParams><maxCatCount>0</maxCatCount></featureParams>
  <stageNum>2</stageNum>
  <stages>
    <_>
      <maxWeakCount>1</maxWeakCount>
      <stageThreshold>5.0000000000000000e-01</stageThreshold>
      <weakClassifiers>
        <_>
          <internalNodes>0 -1 0 5.0000000000000000e-01</internalNodes>
          <leafValues>0. 1.</leafValues></_></weakClassifiers></_>
    <_>
      <maxWeakCount>2</maxWeakCount>
      <stageThreshold>5.0000000000000000e-01</stageThreshold>
      <weakClassifiers>
        <_>
          <internalNodes>0 -1 1 3.0000000000000000e-01</internalNodes>
          <leafValues>1. 0.</leafValues></_>
        <_>
          <internalNodes>0 -1 2 0.</internalNodes>
          <leafValues>2.0000000000000001e-01 2.0000000000000001e-01</leafValues></_></weakClassifiers></_></stages>
  <features>
    <_>
      <rects>
        <_>0 0 4 8 -1.</_>
        <_>4 0 4 8 1.</_></rects></_>
    <_>
      <rects>
        <_>0 0 8 4 1.</_>
        <_>0 4 8 4 -1.</_></rects></_>
    <_>
      <rects>
        <_>0 0 8 8 1.</_></rects></_></features></cascade>
</opencv_storage>
"""
WANT = """cascade 8 8
stage 0.5 1
weak 0.5 0.0 1.0 2
0 0 4 8 -1.0
4 0 4 8 1.0
stage 0.5 2
weak 0.3 1.0 0.0 2
0 0 8 4 1.0
0 4 8 4 -1.0
weak 0.0 0.2 0.2 1
0 0 8 8 1.0
"""
n = bad = 0
def check(name, ok):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", name)
got = cv.convert(XML)
check("the XML of OpenCV gives the text of vision (every line)", got == WANT)
check("the first line has the size of the window", got.split("\n")[0] == "cascade 8 8")
check("3 weak classifiers", got.count("weak ") == 3)
check("the rectangle weights keep their sign", "0 0 4 8 -1.0" in got and "4 0 4 8 1.0" in got)
for name, xml, word in (("an LBP cascade is refused", XML.replace("<featureType>HAAR", "<featureType>LBP"), "LBP"),
                        ("a tilted feature is refused", XML.replace("<rects>\n        <_>0 0 8 8 1.</_></rects>", "<rects>\n        <_>0 0 8 8 1.</_></rects><tilted>1</tilted>"), "tilted"),
                        ("a tree of 2 nodes is refused", XML.replace("0 -1 0 5.0000000000000000e-01", "1 -1 0 5.0000000000000000e-01 1 -1 0 0.1"), "stump"),
                        ("a file without <cascade> is refused", "<a/>", "cascade")):
    try: cv.convert(xml); check(name, False)
    except ValueError as e: check(name + " (message has '" + word + "')", word in str(e))
# the command line: a file in, the text out, exit code 1 with a message for a bad file
import tempfile
d = tempfile.mkdtemp(); p = os.path.join(d, "c.xml"); open(p, "w").write(XML)
r = subprocess.run([sys.executable, "-I", os.path.join(here, "..", "tools", "cv_cascade_to_text.py"), p], capture_output=True, text=True)
check("the command line gives the same text", r.returncode == 0 and r.stdout == WANT)
open(p, "w").write("<a/>")
r = subprocess.run([sys.executable, "-I", os.path.join(here, "..", "tools", "cv_cascade_to_text.py"), p], capture_output=True, text=True)
check("a bad file: exit code 1 and a message", r.returncode == 1 and "cv_cascade_to_text" in r.stderr)
r = subprocess.run([sys.executable, "-I", os.path.join(here, "..", "tools", "cv_cascade_to_text.py")], capture_output=True, text=True)
check("no argument: a usage message", r.returncode != 0 and "usage" in r.stderr)
print("PASS %d/%d" % (n, n) if bad == 0 else "FAILED %d of %d" % (bad, n))
sys.exit(1 if bad else 0)
