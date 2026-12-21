# Drawing in Jex: which library for which job

The drawing libraries are layers. A drawing function is written **once** for the interface `Canvas2d`; the backend decides where the picture goes.

```
INTERFACE   canvas2d      the one interface for drawing 2D          [docs/canvas2d.md]
BACKENDS    softcanvas    into memory (no screen, no GPU): tests, pictures (PPM), bitmaps   [docs/softcanvas.md]
            glcanvas      on the GPU with OpenGL ES 3 (and 2)        [docs/glcanvas.md]
            popupcanvas   the screen window of the app cmf           [docs/popupcanvas.md]
HELPERS     draw2d        ellipses, rounded boxes, rings, arcs ...   [docs/draw2d.md]
            font          real text from a TrueType file, any size   [docs/font.md]
            sprite, spritebatch   pictures and atlases               [docs/sprite.md, docs/spritebatch.md]
WIDGETS     ui            buttons, switches, sliders, tabs, lists    [docs/ui.md]
            menu          a menu in the terminal                     [docs/menu.md]
TERMINAL    screen        colour dots in a terminal (two dots in one character cell)   [docs/screen.md]
            canvas        a grid of CHARACTERS with a depth buffer: not a Canvas2d     [docs/canvas.md]
            ansi, viz     colours and escape codes, charts as text   [docs/ansi.md, docs/viz.md]
```

## Which one do I use?
| I want to ... | Use |
|---|---|
| draw shapes that run on every backend | `canvas2d` + one backend |
| test a screen without a screen, or save a picture | `softcanvas` (`save_ppm`) |
| a window with the GPU in an app | `glcanvas` (or `popupcanvas` inside cmf) |
| text at any size | `font` on a `Canvas2d` |
| buttons and lists | `ui` (immediate mode: you draw it again every frame) |
| a picture in the terminal | `screen` |
| a 3D-looking scene made of characters | `canvas` (not the same thing as `canvas2d`) |

## Rules
1. A drawing function takes a `Canvas2d^` and nothing else: `void draw_scene(Canvas2d^ c) { ... }`. It must not know the backend.
2. A backend implements the interface and adds only what the interface cannot say (a method of the backend, e.g. `GlCanvas::image_rot`, is not portable).
3. The same scene drawn on two backends must look the same (a golden test that compares `softcanvas` with the others is planned).

*Not done yet:* a terminal backend of `Canvas2d` over `screen`, and the renames that would make the names plainer (`canvas` -> a name that says "characters"): they wait for the owner's choice of names.
