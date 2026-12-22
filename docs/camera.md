# `<camera>` — the camera of the phone for a program: the permission, a picture as dots, and <vision>

Version 0.1.0 · source: [`libs/camera.j`](../libs/camera.j) · license MPL-2.0

## Install and use

```
jex install camera        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove camera         # take it away
```

In your program:

```
#import <camera>
```

Build: `jexcmp program.jex -o program`

## What it is

The camera of the phone for a program. The camera belongs to the app cmf, so this library asks the app: the permission, the list of cameras and one picture as dots. The picture comes as a `Frame` (RGBA dots) and gives a `Gray` for <vision>.

## The first minute

```
#import <camera>
if !Camera::allowed() { Camera::ask(); }
Result<Frame, Error> r = Camera::grab("back", 320, 240);
```
Outside the app cmf every call says so (`Camera::allowed()` is false). **The app must know the word `camera` (not yet: see the header)**; the library, the protocol and a fake app for the tests are done.

## The calls you need

| call | what it gives |
|---|---|
| `Camera::allowed()` | true when the person said yes before |
| `Camera::ask()` | asks the person; true on yes |
| `Camera::list()` | `back 640x480` lines |
| `Camera::grab("back" or "front", w, h)` | `Result<Frame, Error>`; w, h up to 1920 x 1080 |
| `f.grey()` / `f.dot(x, y)` / `f.mirror()` | a `Gray`, a packed dot, the picture as in a mirror |

## Mistakes that people make

* Asking for the picture before the permission: ask first (`allowed`, then `ask`).
* A **front camera is not mirrored** by the app: call `f.mirror()` if you show it like a mirror.
* Asking for a bigger size than the camera has: the app gives the nearest, and the answer says the real size (`f.w`, `f.h`).

## Memory

A frame of w x h dots is w * h * 4 bytes in a `String`; the file of the app is read at once and is kept by the app only until the next frame.

## Cost

One request to the app and one file read: tens of milliseconds for a small picture, mostly the camera itself. A big size costs the time of the file (8 MB for 1920 x 1080).

## See also

`<exapi>` (the way to the app), `<vision>` (what to do with the dots), `<qr>` (a QR code in the picture).

## About (the header of the library)

```
camera 0.1.0 -- the camera of the phone for a program: ask for the permission, take a picture as dots, and give it to <vision>.   #import <camera>   (needs <exapi>, <vision>; license: MPL-2.0)
  using Camera;   // the short form: then write the calls without Camera::   (the full form Camera::name(...) always works)
  if !Camera::allowed() { if !Camera::ask() { jout << "the camera is not allowed\n"; return 1; } }      // the app shows its question once
  Frame f = Camera::grab("back", 320, 240)?;          // "back" or "front"; the size in dots (at most 1920 x 1080): a picture of f.w x f.h dots, 4 bytes a dot (red green blue alpha)
  Gray g = f.grey();                                  // for <vision>:  Rects faces = cascade.detect(@g, 1.2, 3, 24);
  String where = Camera::list();                      // "back 640x480" and "front 640x480", one a line
WHAT THE APP MUST DO. A program cannot reach the camera by itself (Android gives it only to an app with the permission), so this library asks the app cmf, in the way of <exapi>:
  camera permission                 answers 0 granted (the person said yes before) or 1 denied
  camera request                    shows the question of Android to the person and answers 0 granted or 1 denied
  camera list                       answers 0 and the lines  back WxH  and  front WxH
  camera frame FACING W H           takes a picture (FACING back or front; the app makes it W x H, as near as the camera can), writes its dots to a file as W * H * 4 bytes
                                    (red green blue alpha, row by row from the top, a front camera NOT mirrored) in the cache folder of the app, and answers 0 and the text  PATH W H
  (an answer that starts with 1 is a refusal; its text says why). A file is kept until the next frame is asked for: read it at once.
This library, the protocol and the fake app of the tests are in place; the app cmf must still learn the word `camera` (it does not know it yet). Outside cmf every call says so.
```

## Example

File `examples/camera.jex`; build and run it:

```
jexcmp examples/camera.jex -o camera && ./camera
```

```jex
// take a picture with the camera of the phone (inside the app cmf) and say how bright it is
#import <stdlib>
#import <camera>

fnv main() {
    if !Ex::inside() { jout << "this needs the app cmf (the camera belongs to the app)\n"; return; }
    if !Camera::allowed() {
        if !Camera::ask() { jout << "the camera is not allowed\n"; return; }
    }
    Result<Frame, Error> r = Camera::grab("back", 160, 120);
    switch r {
        Result::Ok(f): {
            Gray g = f.grey();
            jout << "picture " << f.w << " x " << f.h << ", mean grey " << g.mean() << ", otsu " << g.otsu() << "\n";
        }
        Result::Err(e): { jout << e.message << "\n"; }
    }
}
```

Output:

```
this needs the app cmf (the camera belongs to the app)
```
