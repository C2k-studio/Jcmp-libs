# `<vision>` — pictures for a program that looks: grey, resize, blur, edges, threshold, integral image and a Haar cascade detector

Version 0.1.0 · source: [`libs/vision.j`](../libs/vision.j) · license MPL-2.0

## Install and use

```
jex install vision        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove vision         # take it away
```

In your program:

```
#import <vision>
```

Build: `jexcmp program.jex -o program`

## What it is

A picture-looking toolbox in the way of OpenCV: a grey picture (`Gray`), resize, blur, edges, threshold, an integral image and a Haar cascade detector that finds faces or any shape a cascade was trained for. It works on dots (`i64` numbers), so it runs on every target. It does not read files: give it the dots of <png> / <jpeg> or of <camera>.

## The first minute

```
#import <vision>
Gray g = Gray::from_rgba(px, w, h);          // px: 4 bytes a dot
Gray e = g.edges();   i64 t = g.otsu();
Cascade c = Cascade::parse(text);            // a cascade in the text format
Rects found = c.detect(@g, 1.2, 3, 24);
```
The example below builds a small cascade by hand and finds the planted block: `found 7 4 10 10`.

## The calls you need

| call | what it gives |
|---|---|
| `Gray::from_rgba(px, w, h)` | the grey picture (Pillow's number) |
| `g.resize(w, h)` / `g.blur(r)` / `g.convolve3(k, div, bias)` | a new picture |
| `g.edges()` / `g.threshold(t)` / `g.otsu()` | Sobel, 0 / 255, the best threshold |
| `g.integral()` then `ii.sum(x, y, w, h)` | the sum of a box in 4 reads |
| `g.histogram()` / `g.mean()` / `g.crop(...)` / `g.draw_box(...)` | counts, mean, a part, a box drawn |
| `Cascade::parse(text)` | a cascade (`c.error` says what is wrong) |
| `c.detect(@g, scale, neighbours, min_size)` | the boxes found (`Rects`: n, x, y, w, h) |
| `Vision::luma`, `Vision::overlaps` | the numbers the library uses |

## Mistakes that people make

* **Passing a `Gray` to your own function by value moves it** (it owns its numbers): use the methods (`g.blur(2)`), and `@g` for `detect`.
* **No cascade is in the repository.** Bring one: `python3 tools/cv_cascade_to_text.py haarcascade_frontalface_default.xml > face.txt` (OpenCV, Apache-2.0 / BSD: check the license of the file you use).
* **`resize` does not average** when the picture gets much smaller: `blur` first.
* A flat window (no change of grey) is never a face: a picture with no light has no answer.

## Memory

A `Gray` holds 8 bytes a dot (`i64`), an `Integral` 8 bytes a dot plus a row and a column. A picture of 640 x 480 is about 2.4 MB, its integral image the same, and `detect` makes two integral images (the sums and the sums of squares). `free()` gives the numbers back.

## Cost

The cascade is the cost: windows of every size (the step is the size / 12) times the stages that a window passes; most windows stop at the first stage. 160 x 120 with a 24 x 24 cascade is fast; do not scan the full resolution of a camera: `resize` first. All the numbers are whole except the detector's division.

## See also

`<camera>` (takes the picture), `<png>` and `<jpeg>` (read a file into dots), `<qr>` (reads QR codes from the same dots), `tools/cv_cascade_to_text.py`, `lessons/vision.md`.

## About (the header of the library)

```
vision 0.1.0 -- pictures for a program that looks: grey, resize, blur, edges, threshold, integral image, and a Haar cascade detector (faces and other shapes, as OpenCV does it).   #import <vision>   (license: MPL-2.0)
  using Vision;   // the short form: then write  grey(px, w, h)  without  Vision::   (the full form Vision::name(...) always works)
  (a Gray owns its numbers: its operations are methods, g.blur(2), so that g is not moved away by a call; give a Gray to detect() with @g)
  Image im = Png::decode(bytes, @ok);                       // <png> or <jpeg>: w, h, px (4 bytes a dot: red green blue alpha)
  Gray g = Gray::from_rgba(im.px, im.w, im.h);              // one number 0..255 for each dot: g.w, g.h, g.d[y * g.w + x]
  Gray s = g.resize(160, 120);   Gray b = g.blur(2);   Gray e = g.edges();   Gray t = g.threshold(g.otsu());
  Integral ii = g.integral();   i64 sum = ii.sum(x, y, w, h);          // the sum of a box in 4 reads
  Cascade c = Cascade::parse(text);                         // a trained cascade (the text format below; tools/cv_cascade_to_text.py makes it from the XML of OpenCV)
  Rects faces = c.detect(@g, 1.2, 3, 24);                    // scale step, how many neighbours, the smallest window: the boxes found
  for i in 0..faces.n { jout << faces.x[i] << " " << faces.y[i] << " " << faces.w[i] << " " << faces.h[i] << "\n"; }
The grey of a dot is (19595 r + 38470 g + 7471 b + 32768) >> 16 (ITU-R BT.601, the number that Pillow gives for convert("L")). The edges are |Sobel x| + |Sobel y| cut to 255. The border of
a picture repeats its last row and column (the same as OpenCV BORDER_REPLICATE). resize: bilinear with the centre of a dot at +0.5 (OpenCV INTER_LINEAR); it does not average when the picture
gets smaller (use blur first for a big reduction).
The cascade text format (one value or one record on each line, numbers parted by blanks; # starts a comment):
  cascade W H                          the size of the window the cascade was trained on (24 24 for a face)
  stage THRESHOLD N                    a stage of N weak classifiers; the stage passes when the sum of their answers is >= THRESHOLD
  weak FEATURE_THRESHOLD LEFT RIGHT R  a weak classifier: R rectangles follow, each as   x y w h weight   on one line; the value of the feature is the sum of weight * (sum of the box)
                                       divided by the area of the window and by the standard deviation of the window; the answer is LEFT when value < FEATURE_THRESHOLD, else RIGHT
A window is a face when it passes every stage. The detector looks at every window of every size (the size grows by `scale` from the size of the cascade up to the picture), with a step
of 1 dot for the smallest windows and a bigger step for the large ones (step = max(1, size / 12)), and keeps the boxes that have at least `neighbours` other boxes that overlap them (merged).
```

## Example

File `examples/vision.jex`; build and run it:

```
jexcmp examples/vision.jex -o vision && ./vision
```

```jex
// look for a pattern in a picture: a cascade written by hand finds a block that is dark on the left and bright on the right
#import <stdlib>
#import <vision>

fnv main() {
    String text = "cascade 8 8\nstage 0.5 1\nweak 0.5 0 1 2\n0 0 4 8 -1\n4 0 4 8 1\n";
    Cascade c = Cascade::parse(text);
    if c.error != "" { jout << c.error << "\n"; return; }
    Gray g = Gray::make(32, 24);
    for i in 0..32 * 24 { g.d[i] = 50; }
    for y in 4..12 { for x in 8..12 { g.d[y * 32 + x] = 10; } for x in 12..16 { g.d[y * 32 + x] = 200; } }
    jout << "otsu threshold " << g.otsu() << ", mean " << g.mean() << "\n";
    Rects found = c.detect(@g, 1.25, 3, 8);
    for i in 0..found.n { jout << "found " << found.x[i] << " " << found.y[i] << " " << found.w[i] << " " << found.h[i] << "\n"; }
    Gray e = g.edges();
    jout << "edge at the middle of the block: " << e.d[8 * 32 + 12] << "\n";
}
```

Output:

```
otsu threshold 50, mean 55
found 7 4 10 10
edge at the middle of the block: 255
```
