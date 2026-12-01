# `<shaders>` — shader source from files: #include, #define from the program, and a check for a changed file (hot reload)

Version 0.1.2 · source: [`libs/shaders.j`](../libs/shaders.j) · license MPL-2.0

## Install and use

```
jex install shaders        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove shaders         # take it away
```

In your program:

```
#import <shaders>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
shaders 0.1.2 -- shader source from files: #include, #define from the program, and a check for a changed file (hot reload).   #import <shaders>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
ShaderFile fs = ShaderFile::make("shaders/water.frag");     // reads the file; every line   #include "common.glsl"   is replaced by that file (looked up beside it)
fs.define("TILE", "16");  fs.define("USE_FOG", "1");        // becomes   #define TILE 16   after the #version line (if the text has one) or at the top
int prog = gl.program(vs.text(), fs.text());                // <opengl3>; the text is plain GLSL
if fs.changed() { fs.reload(); prog = gl.program(vs.text(), fs.text()); }     // call it once a second while developing: true when a file (or an include) changed
fs.ok (false when a file could not be read), fs.error (the reason), fs.text().
An include loop (a file that includes itself) stops at depth 8 with an error. The library needs no graphics chip: it only makes text.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `ShaderFile`

| field | type | what it is |
|---|---|---|
| `path` | `String` |  |
| `src` | `String` | after the includes |
| `names` | `String[]` | the files that were read |
| `contents` | `String[]` | what they held (to see a change) |
| `def_names` | `String[]` |  |
| `def_values` | `String[]` |  |
| `ok` | `bool` |  |
| `error` | `String` |  |

| call | gives | what it does |
|---|---|---|
| `ShaderFile::make(String path)` | `ShaderFile` |  |
| `x.reload()` | `void` |  |
| `x.changed()` | `bool` | true when a file of this shader holds other text than at the last reload |
| `x.define(String name, String value)` | `void` |  |
| `x.text()` | `String` | the GLSL text with the #define lines after the #version line |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `shader_dir(String path)` | `String` |  |
| `shader_expand(String path, i64 depth, String[] names, String[] err)` | `String` | the text of a file with the includes written in; err collects the first problem; names collects every file that was read |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
