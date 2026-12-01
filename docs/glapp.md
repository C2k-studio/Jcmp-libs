# `<glapp>` — a game that is a shared library inside an Android app: the app (a GLSurfaceView) owns the screen and the OpenGL ES context

Version 0.2.1 · source: [`libs/glapp.j`](../libs/glapp.j) · license MPL-2.0

## Install and use

```
jex install glapp opengl3 canvas2d glcanvas        # fetch it (once)
jex list                                     # every library; a * marks the ones installed
jex remove glapp         # take it away
```

In your program:

```
#import <opengl3>
#import <canvas2d>
#import <glcanvas>
#import <glapp>
```

Build: `jexcmp program.jex -o program`

It uses: [`<opengl3>`](opengl3.md), [`<canvas2d>`](canvas2d.md), [`<glcanvas>`](glcanvas.md) (installed with the same command above).

## About (the header of the library)

```
glapp 0.2.1 -- a game that is a shared library inside an Android app: the app (a GLSurfaceView) owns the screen and the OpenGL ES context
and calls the game on its GL thread.   #import <glapp>   build: jexcmp game.jex -l -o libgame.so   (makej with  render = "gl"  in manifest.toml does it all)   (license: MPL-2.0)
The game defines four functions (glapp calls them; they are found by name):
void game_init(int w, int h)                   // the surface exists (w x h dots): load pictures, make things
void game_resize(int w, int h)                 // the surface changed (the phone turned)
void game_frame(int ms)                        // draw one frame; ms since the last one. Draw with  Canvas2d^ c = glapp_canvas();  or  glapp_gl()  directly
void game_touch(int action, int x, int y, int id)      // action 1 down, 2 move, 3 up (the same numbers as the Jaric app); x, y in dots of the surface
glapp_gl() is the Gl of the context the app made; glapp_canvas() the Canvas2d on it (<glcanvas>, ES 3 or ES 2); glapp_w() / glapp_h() the size.
Text (0.2.0): glapp_on_key(my_key) in game_init sets a function  void my_key(int ch)  that gets every typed character (its code; 8 is delete, 10 is enter) from the
soft or the hardware keyboard; glapp_keyboard(true) asks the app to show the soft keyboard (false: hide it). A game that sets neither is not changed.
The functions below (Java_com_j2k_gamerun_GameLib_*) are the JNI entry points of the class GameLib that the app has; do not call them.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `glapp_gl()` | `Gl` |  |
| `glapp_canvas()` | `Canvas2d^` |  |
| `glapp_w()` | `i64` |  |
| `glapp_h()` | `i64` |  |
| `glapp_on_key(void(i64)^ f)` | `void` |  |
| `glapp_keyboard(bool on)` | `void` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
