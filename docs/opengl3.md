# `<opengl3>` — OpenGL ES 3.1 / 2.0 on the real driver

Version 0.3.2 · source: [`libs/opengl3.j`](../libs/opengl3.j) · license MPL-2.0

## Install and use

```
jex install opengl3 native        # fetch it (once)
jex list                    # every library; a * marks the ones installed
jex remove opengl3         # take it away
```

In your program:

```
#import <native>
#import <opengl3>
```

Build: `jexcmp -dyn program.jex -o program`  (it must be a dynamic program: `-dyn`).

It uses: [`<native>`](native.md) (installed with the same command above).

Off-screen drawing with shaders (GLSL), triangles, reading pixels and compute shaders on the graphics chip; build with `jexcmp -dyn`.

## About (the header of the library)

```
opengl3 0.3.2 -- OpenGL ES 3.1 (and 2.0) from J2K, on the real driver of the phone: no app is needed.   #import <opengl3>
(needs jexcmp 1.2.3 for the automatic dynamic build, or jexcmp -dyn before; the library native; license: MPL-2.0)
0.2.0: textures (make_texture, make_target_texture), framebuffers (render to a texture), vertex arrays, indices (Ints, draw_elements), instancing, additive blending; native 0.1.1 has call9 (glTexImage2D).
0.3.0: Gl::attach(w, h) uses the OpenGL ES context that an app made current (the game is a .so loaded by a GLSurfaceView); a program that imports <opengl3> needs no -dyn.
Gl gl = Gl::open(256, 256, 3, 1);               // an off-screen context (EGL pbuffer): width, height, ES version 3.1 (or 2, 0)
gl.clear_color(0.1, 0.2, 0.4, 1.0);   gl.clear_color_buffer();
int prog = gl.program(vertex_source, fragment_source);        // 0 and gl.log when a shader does not compile
gl.use(prog);   gl.draw_triangles(vertices (a Floats), 3);
String rgba = gl.read_pixels(0, 0, 256, 256);   // 4 bytes per pixel, the first row is the bottom
gl.compute(source, 64, 1, 1);                    // OpenGL ES 3.1: a compute shader (GLSL) on the graphics chip
The functions are the ones of the OpenGL ES API in a J2K spelling (gl.gen_buffer = glGenBuffers ...); `gl.fn("glName")` gives any other
function of the library (call it with Native::call1 .. call8). The picture can be shown through the app with  gfx  (the pixels).
```

## Example

File `examples/opengl3.jex`; build and run it:

```
jexcmp -dyn examples/opengl3.jex -o opengl3 && ./opengl3
```

```jex
#import <stdlib>
#import <opengl3>
i64 main() {
    Gl gl = Gl::open(64, 64, 3, 1);
    if !gl.ok { cout << "no GL: " << gl.log << "\n"; return 1; }
    cout << "renderer " << gl.renderer << "\n";
    String vs = "#version 300 es\nlayout(location = 0) in vec2 pos;\nvoid main() { gl_Position = vec4(pos, 0.0, 1.0); }\n";
    String fs = "#version 300 es\nprecision mediump float;\nout vec4 color;\nvoid main() { color = vec4(1.0, 0.5, 0.0, 1.0); }\n";
    i64 prog = gl.program(vs, fs);
    if prog == 0 { cout << "shader: " << gl.log << "\n"; return 1; }
    gl.clear_color(0.0, 0.0, 0.0, 1.0);
    gl.clear_color_buffer();
    gl.use(prog);
    Floats tri = Floats::make(6);
    tri.set(0, -1.0); tri.set(1, -1.0); tri.set(2, 1.0); tri.set(3, -1.0); tri.set(4, 0.0); tri.set(5, 1.0);
    gl.draw_triangles(tri, 3);
    String px = gl.read_pixels(32, 20, 1, 1);
    cout << "triangle pixel " << (px[0] & 255) << " " << (px[1] & 255) << " " << (px[2] & 255) << " " << (px[3] & 255) << "\n";
    String out = gl.read_pixels(1, 62, 1, 1);
    cout << "corner pixel   " << (out[0] & 255) << " " << (out[1] & 255) << " " << (out[2] & 255) << "\n";
    // a compute shader: v[i] = v[i] * 2 + 1
    String cs = "#version 310 es\nlayout(local_size_x = 8) in;\nlayout(std430, binding = 0) buffer Data { float v[]; };\nvoid main() { uint i = gl_GlobalInvocationID.x; v[i] = v[i] * 2.0 + 1.0; }\n";
    Floats data = Floats::make(16);
    for i in 0..16 { data.set(i, (float)i); }
    Floats res = gl.compute(cs, data, 2, 1, 1);
    if gl.log.len > 0 { cout << "log: " << gl.log << "\n"; }
    cout << "compute: " << res.get(0) << " " << res.get(1) << " " << res.get(5) << " " << res.get(15) << "\n";
    return 0;
}
```

What it prints:

```
renderer Mali-G76
triangle pixel 255 128 0 255
corner pixel   0 0 0
compute: 1.000000 3.000000 11.000000 31.000000
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Floats`

| field | type | what it is |
|---|---|---|
| `ptr` | `i64` | the memory (4 bytes per number) |
| `n` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Floats::make(i64 count)` | `Floats` | memory for `count` numbers of 32 bits (what the chip reads) |
| `x.set(i64 i, float v)` | `void` | put a number |
| `x.get(i64 i)` | `float` | read a number |

### struct `Ints`

whole numbers of 4 bytes, for the indices of a mesh

| field | type | what it is |
|---|---|---|
| `ptr` | `i64` |  |
| `n` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Ints::make(i64 count)` | `Ints` |  |
| `x.set(i64 i, i64 v)` | `void` |  |

### struct `Gl`

| field | type | what it is |
|---|---|---|
| `egl` | `i64` | the handle of libEGL.so |
| `gles` | `i64` | the handle of libGLESv3.so |
| `dpy` | `i64` |  |
| `ctx` | `i64` |  |
| `surf` | `i64` |  |
| `w` | `i64` |  |
| `h` | `i64` |  |
| `major` | `i64` |  |
| `minor` | `i64` |  |
| `ok` | `bool` |  |
| `log` | `String` |  |
| `renderer` | `String` |  |
| `fns` | `i64[]` | a cache: the addresses of the functions by name |
| `names` | `String[]` |  |

| call | gives | what it does |
|---|---|---|
| `x.fn(String name)` | `i64` | the address of any OpenGL function by name (call it with Native::call1 .. call8) |
| `Gl::open(i64 w, i64 h, i64 major, i64 minor)` | `Gl` | an off-screen context: width, height, OpenGL ES version (3, 1 or 2, 0); `gl.ok`, `gl.log`, `gl.renderer` |
| `Gl::attach(i64 w, i64 h)` | `Gl` | Use the OpenGL ES context that is already current in this thread (an Android app made it: GLSurfaceView calls the game on its GL thread). Nothing is created here; close() does not destroy anything. Give the size of the surface with resize(). |
| `x.resize(i64 w, i64 h)` | `void` |  |
| `x.close()` | `void` | release the context |
| `x.viewport(i64 x, i64 y, i64 w, i64 h)` | `void` | glViewport |
| `x.clear_color(double r, double g, double b, double a)` | `void` | glClearColor (red, green, blue, alpha from 0.0 to 1.0) |
| `x.clear_color_buffer()` | `void` | paint the whole picture with the clear colour |
| `x.clear_all()` | `void` | clear colour and depth |
| `x.enable(i64 cap)` | `void` | glEnable |
| `x.disable(i64 cap)` | `void` | glDisable |
| `x.blend_alpha()` | `void` | turn on the blending of transparent colours |
| `x.finish()` | `void` | wait until the chip has finished |
| `x.error()` | `i64` | glGetError (0 = no error) |
| `x.shader(i64 kind, String src)` | `i64` | compile one shader (35633 vertex, 35632 fragment, 37305 compute); 0 and `gl.log` on a mistake |
| `x.program(String vs, String fs)` | `i64` | compile a vertex and a fragment shader and link them; 0 and `gl.log` on a mistake |
| `x.use(i64 prog)` | `void` | make a program the one that draws |
| `x.uniform(i64 prog, String name)` | `i64` | the place of a uniform variable of a program |
| `x.attrib(i64 prog, String name)` | `i64` | the place of an input variable |
| `x.uniform1f(i64 loc, double x)` | `void` | set a float uniform |
| `x.uniform2f(i64 loc, double x, double y)` | `void` | set a vec2 |
| `x.uniform3f(i64 loc, double x, double y, double z)` | `void` | set a vec3 |
| `x.uniform4f(i64 loc, double x, double y, double z, double w)` | `void` | set a vec4 |
| `x.uniform1i(i64 loc, i64 v)` | `void` | set an int uniform (a texture unit) |
| `x.uniform_matrix4(i64 loc, Floats m)` | `void` | set a 4 x 4 matrix (16 floats) |
| `x.gen_buffer()` | `i64` | a new buffer |
| `x.bind_buffer(i64 target, i64 buf)` | `void` | make a buffer the one in use (34962 array) |
| `x.buffer_data(i64 target, Floats data, i64 usage)` | `void` | send the numbers of a Floats to the buffer in use |
| `x.vertex_attrib(i64 index, i64 size, i64 stride_floats, i64 offset_floats)` | `void` | how the input variable `index` reads the buffer: size, stride and offset in floats |
| `x.draw_arrays(i64 mode, i64 first, i64 count)` | `void` | draw (4 = triangles) |
| `x.draw_triangles(Floats v, i64 count)` | `void` | send the corners (2 floats each) and draw triangles with the input 0 |
| `x.gen_texture()` | `i64` | ---- textures, targets to draw into, vertex arrays, indices, instances |
| `x.bind_texture(i64 unit, i64 tex)` | `void` | unit 0, 1, 2 ... (the shader reads  uniform sampler2D  with uniform1i(loc, unit)) |
| `x.texture_params(bool linear, bool repeat)` | `void` |  |
| `x.make_texture(i64 w, i64 h, String rgba, bool linear)` | `i64` | a texture from the bytes red, green, blue, alpha of w x h dots (the first row is the bottom row of the texture: v = 0) |
| `x.make_target_texture(i64 w, i64 h, bool linear)` | `i64` | an empty texture that can be drawn into (see make_framebuffer) |
| `x.gen_framebuffer()` | `i64` |  |
| `x.bind_framebuffer(i64 fbo)` | `void` | 0 is the default framebuffer |
| `x.make_framebuffer(i64 tex)` | `i64` | a framebuffer whose colour is the texture; 0 when it is not complete |
| `x.gen_vertex_array()` | `i64` |  |
| `x.bind_vertex_array(i64 vao)` | `void` |  |
| `x.buffer_data_ints(i64 target, Ints data, i64 usage)` | `void` | indices: the buffer bound to 34963 (element array) before draw_elements |
| `x.draw_elements(i64 mode, i64 count)` | `void` |  |
| `x.vertex_divisor(i64 index, i64 d)` | `void` | an attribute that changes once per instance (d = 1) instead of once per vertex |
| `x.draw_arrays_instanced(i64 mode, i64 first, i64 count, i64 instances)` | `void` |  |
| `x.blend_additive()` | `void` | light adds up (fire, glow, bloom) |
| `x.read_pixels(i64 x, i64 y, i64 w, i64 h)` | `String` | the pixels of a rectangle as bytes red, green, blue, alpha; the first row is the bottom |
| `x.compute(String src, Floats data, i64 gx, i64 gy, i64 gz)` | `Floats` | run a compute shader (GLSL, OpenGL ES 3.1) on the numbers of a Floats in groups gx, gy, gz; gives the changed numbers |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
