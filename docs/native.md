# `<native>` — call the libraries of the system

Version 0.1.6 · source: [`libs/native.j`](../libs/native.j) · license MPL-2.0

## Install and use

```
jex install native        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove native         # take it away
```

In your program:

```
#import <native>
```

Build: `jexcmp -dyn program.jex -o program`  (it must be a dynamic program: `-dyn`).

`dlopen`, `dlsym` and calls of C functions from J2K; the program must be built with `jexcmp -dyn`.

## About (the header of the library)

```
native 0.1.6 -- call the libraries of the system (Vulkan, OpenGL ES, OpenCL, libc ...) from Jex.   #import <native>   (needs jexcmp 1.1.1 or newer; license: MPL-2.0)
using Native;   // the short form: then write the calls without Native::   (the full form Native::name(...) always works)
i64 lib = Native::open("libvulkan.so");              // 0 when it is not there (a handle or an address needs i64: int has 32 bits)
i64 fn = Native::sym(lib, "vkEnumerateInstanceVersion");
i64 rc = Native::call1(fn, (i64)@version);                     // call1 .. call9: integer and pointer arguments, the result in x0
It works in a program built with  jexcmp -dyn  (a dynamic executable: the loader of Android gives it libdl.so and libc.so) and in a
shared library (-l) that Android loads. A static program (the default) has no libdl: Native::open gives 0 there.
How: the memory of libdl.so is read (the maps of the process and its ELF tables) to find dlopen and dlsym, then they are called
through function pointers. Floating point arguments: callf1 .. callf4 (float arguments), callfd (double). Memory: peek / poke.
```

## Example

File `examples/native.jex`; build and run it:

```
jexcmp -dyn examples/native.jex -o native && ./native
```

```jex
#import <stdlib>
#import <native>
i64 main() {
    i64 lib = Native::open("libvulkan.so");         // build with:  jexcmp -dyn native.jex -o native
    if lib == 0 { cout << "no libvulkan (build with jexcmp -dyn)\n"; return 1; }
    i64 fn = Native::sym(lib, "vkEnumerateInstanceVersion");
    char out[16];
    out[0] = 0; out[1] = 0; out[2] = 0; out[3] = 0;
    Native::call1(fn, (i64)@out);
    i64 v = Native::peek32((i64)@out);
    cout << "Vulkan " << (v >> 22) << "." << ((v >> 12) & 1023) << "\n";
    return 0;
}
```

What it prints:

```
Vulkan 1.1
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Native`

| call | gives | what it does |
|---|---|---|
| `Native::open(String lib)` | `i64` | the handle of a library (`libvulkan.so` ...), 0 if it is not there or the program was not built with `-dyn` |
| `Native::sym(i64 handle, String name)` | `i64` | the address of a function of a library, 0 if none |
| `Native::call0(i64 fn)` | `i64` | call a C function (an address) with no argument |
| `Native::call1(i64 fn, i64 a)` | `i64` | ... with 1 whole number or pointer |
| `Native::call2(i64 fn, i64 a, i64 b)` | `i64` | ... with 2 |
| `Native::call3(i64 fn, i64 a, i64 b, i64 c)` | `i64` | ... with 3 |
| `Native::call4(i64 fn, i64 a, i64 b, i64 c, i64 d)` | `i64` | ... with 4 |
| `Native::call5(i64 fn, i64 a, i64 b, i64 c, i64 d, i64 e)` | `i64` | ... with 5 |
| `Native::call6(i64 fn, i64 a, i64 b, i64 c, i64 d, i64 e, i64 g)` | `i64` | ... with 6 |
| `Native::call7(i64 fn, i64 a, i64 b, i64 c, i64 d, i64 e, i64 g, i64 h)` | `i64` | ... with 7 |
| `Native::call8(i64 fn, i64 a, i64 b, i64 c, i64 d, i64 e, i64 g, i64 h, i64 i)` | `i64` | ... with 8 (the result is what the function returns in x0) |
| `Native::call9(i64 fn, i64 a, i64 b, i64 c, i64 d, i64 e, i64 g, i64 h, i64 i, i64 j)` | `i64` | nine integer or pointer arguments (glTexImage2D, glTexSubImage2D) |
| `Native::callf1(i64 fn, float a)` | `void` | call with 1 float argument |
| `Native::callf2(i64 fn, float a, float b)` | `void` | with 2 floats |
| `Native::callf3(i64 fn, float a, float b, float c)` | `void` | with 3 floats |
| `Native::callf4(i64 fn, float a, float b, float c, float d)` | `void` | with 4 floats (glClearColor) |
| `Native::calli_f1(i64 fn, i64 a, float x)` | `void` | a whole number first, then 1 float (glUniform1f) |
| `Native::calli_f2(i64 fn, i64 a, float x, float y)` | `void` | ... then 2 floats |
| `Native::calli_f3(i64 fn, i64 a, float x, float y, float z)` | `void` | ... then 3 floats |
| `Native::calli_f4(i64 fn, i64 a, float x, float y, float z, float w)` | `void` | ... then 4 floats |
| `Native::text(i64 a)` | `String` | a String from the C text (ending with 0) at an address |
| `Native::peek8(i64 a)` | `i64` | read 1 byte of memory |
| `Native::peek32(i64 a)` | `i64` | read 32 bits |
| `Native::peek64(i64 a)` | `i64` | read 64 bits |
| `Native::poke32(i64 a, i64 v)` | `void` | write 32 bits |
| `Native::poke64(i64 a, i64 v)` | `void` | write 64 bits |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `native_rd8(i64 a)` | `i64` |  |
| `native_rd16(i64 a)` | `i64` |  |
| `native_rd32(i64 a)` | `i64` |  |
| `native_rd64(i64 a)` | `i64` |  |
| `native_name_is(i64 a, String s)` | `bool` |  |
| `native_base_of(String lib)` | `i64` | the base address of a library in the maps of this process; 0 when it is not loaded |
| `native_sym_in(i64 base, String name)` | `i64` | the address of a function that a loaded library exports (its dynamic section and symbol table are read from memory) |
| `native_start()` | `bool` |  |
| `native_fbits(float x)` | `i64` | the 32 bits of a float (Jex keeps the bits in an integer register, but a float cannot be given to a parameter of a naked function) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
