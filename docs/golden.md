# `<golden>` — the same pictures for every drawing backend, and a way to compare them with a reference

Version 0.1.0 · source: [`libs/golden.j`](../libs/golden.j) · license MPL-2.0

## Install and use

```
jex install golden        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove golden         # take it away
```

In your program:

```
#import <golden>
```

Build: `jexcmp program.jex -o program`

## What it is

Three scenes (shapes, text, alpha) that can be drawn on any `Canvas2d` backend, and the helpers to compare what a backend drew with a reference picture: `diff` (dots that differ by more than a tolerance), `to_ppm` and `from_ppm`. The reference pictures are in `tests/golden/`.

## The first minute

```
#import <golden>
SoftCanvas sc;  sc.make(64, 48);
Golden::draw(@sc, 0, 64, 48);
i64 bad = Golden::diff(sc.px, reference_dots, 0);
```

## The calls you need

| call | what it does |
|---|---|
| `Golden::scenes()` `scene_name(k)` | how many scenes and their names |
| `Golden::draw(c, scene, w, h)` | draws a scene on any `Canvas2d^` (begin and end are inside) |
| `Golden::diff(a, b, tol)` | dots that differ by more than `tol` in a channel; -1 for different sizes |
| `Golden::to_ppm(px, w, h)` `Golden::from_ppm(text, @w, @h)` | a picture file and back |

## Mistakes that people make

* A reference picture is a record of what the picture looked like when somebody found it right, not a proof: `tests/golden_places_test.py` checks places by hand calculation.
* Read a reference with `Fs::read_bytes`, not `read_text`: a picture holds zero bytes.
* Only SoftCanvas is tested headless. `GlCanvas` and `AppCanvas` need a device and are not covered yet; a terminal backend does not exist as a `Canvas2d` yet.
* When you change how a backend draws on purpose, remake the references (`tests/golden_make.jex`) and look at them.

## Memory

Lists of `w * h` numbers.

## Cost

Linear in the number of dots.

## See also

`<softcanvas>`, `<canvas2d>`, `<glcanvas>`, `<gpu>`, `<ui>`.

## About (the header of the library)

```
golden 0.1.0 -- the same pictures for every drawing backend, and the way to compare what a backend drew with a reference picture (a golden test).   #import <golden>   (license: MPL-2.0)
  using Golden;   // the short form: then write the calls without Golden::   (the full form Golden::name(...) always works)
  Golden::draw(c, 0, 64, 48);                       // scene 0 ("shapes") drawn on any Canvas2d^ c whose surface is 64 x 48 dots: begin ... end are called inside; the sizes of the shapes follow w and h
  i64 n = Golden::diff(pixels_a, pixels_b, 2);      // how many pixels differ by more than 2 in a colour channel (the pixels are i64 0xAARRGGBB, w * h of them, row by row)
  String ppm = Golden::to_ppm(pixels, 64, 48);      // a picture file (binary P6) to keep as the reference; Golden::from_ppm(ppm, @w, @h) reads one back (an empty list when it is not a P6 of up to 4096 x 4096)
Scenes: Golden::scenes() of them, named by Golden::scene_name(k): 0 shapes (a box, a see-through circle, a thick line, a triangle), 1 text (the 3 x 5 font), 2 alpha (boxes that overlap, with 25 / 50 / 75 percent colour).
The test of a backend draws every scene, reads the dots it made, and compares them with the reference file of the scene (tests/golden/NAME_WxH.ppm): the reference of a backend that is not a dot picture (a terminal)
is the same picture at the size of its own cells. A reference is a record of what the picture looked like when somebody looked at it and found it right (tests/golden_places_test.py checks the exact places by hand).
```

## Example

File `examples/golden.jex`; build and run it:

```
jexcmp examples/golden.jex -o golden && ./golden
```

```jex
// draw a scene of <golden> on a backend and compare it with the reference picture
#import <stdlib>
#import <softcanvas>
#import <golden>

fnv main() {
    SoftCanvas sc;
    sc.make(64, 48);
    Golden::draw(@sc, 0, 64, 48);
    Result<String, Error> r = Fs::read_bytes("tests/golden/shapes_64x48.ppm");
    i64 w = 0;
    i64 h = 0;
    i64[] ref = Golden::from_ppm(r.take(), @w, @h);
    jout << "scene " << Golden::scene_name(0) << ", reference " << w << "x" << h << ", dots that differ: " << Golden::diff(sc.px, ref, 0) << "\n";
    sc.free();
}
```

Output:

```
scene shapes, reference 64x48, dots that differ: 0
```
