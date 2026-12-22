# `<vulkan>` — Vulkan on the real driver (first step)

Version 0.3.6 · source: [`libs/vulkan.j`](../libs/vulkan.j) · license MPL-2.0

## Install and use

```
jex install vulkan native        # fetch it (once)
jex list                   # every library; a * marks the ones installed
jex remove vulkan         # take it away
```

In your program:

```
#import <native>
#import <vulkan>
```

Build: `jexcmp -dyn program.jex -o program`  (it must be a dynamic program: `-dyn`).

It uses: [`<native>`](native.md) (installed with the same command above).

An instance and the first chip: name, version, memory and queues; the rest of Vulkan is built with `native`; build with `jexcmp -dyn`.

## About (the header of the library)

```
vulkan 0.3.4 -- the first step of Vulkan from Jex, on the real driver (no app needed).   #import <vulkan>   (needs  jexcmp -dyn  and the library native)
Vk vk = Vk::open();                              // makes an instance and looks at the first graphics chip
if !vk.ok { jout << vk.log << "\n"; return; }
jout << vk.device_name << " " << vk.api_text() << " memory " << vk.memory_mb << " MB compute " << vk.has_compute << "\n";
vk.close();
0.2.0: a logical device and a queue (`vk.make_device()`), buffers in memory the CPU and the GPU both see (`VkBuf b = vk.make_buffer(bytes)`, `b.upload(float^ p, n)`,
`b.download(float^ p, n)`), and the text of every VkResult (`vk_result_text(rc)`).
0.3.0: a compute pipeline from SPIR-V words: `Compute c = vk.make_compute(spirv, 3)` (the shader reads the storage buffers 0, 1, 2 of set 0), `c.bind(0, buf0)` ..., `c.run(gx, gy, gz)`
(waits until the GPU is done). `VkShaders::vector_add()` is a SPIR-V shader that makes c[i] = a[i] + b[i] (local size 64).
It shows how every Vulkan call is made: a structure built in memory (Vk::struct_* helpers), a function found by name (vk.fn("vkName")),
and Native::call1 .. call8. The next steps (device, queue, buffer, compute pipeline, swapchain) are written the same way.
```

## Example

File `examples/vulkan.jex`; build and run it:

```
jexcmp -dyn examples/vulkan.jex -o vulkan && ./vulkan
```

```jex
#import <stdlib>
#import <vulkan>
i64 main() {
    Vk vk = Vk::open();
    if !vk.ok { cout << vk.log << "\n"; return 1; }
    cout << vk.device_name << " Vulkan " << vk.api_text() << " memory " << vk.memory_mb << " MB compute " << vk.has_compute << " queues " << vk.queue_families << "\n";
    vk.close();
    return 0;
}
```

What it prints:

```
Mali-G76 Vulkan 1.1.97 memory 7460 MB compute true queues 1
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `VkBuf`

| field | type | what it is |
|---|---|---|
| `ok` | `bool` | no String inside: a VkBuf can be passed by value (bind) and used afterwards |
| `device` | `i64` |  |
| `buffer` | `i64` |  |
| `memory` | `i64` |  |
| `ptr` | `i64` | the memory as the CPU sees it |
| `size` | `i64` | bytes |
| `free_buffer` | `i64` |  |
| `free_memory` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `x.upload(float^ src, i64 n)` | `void` |  |
| `x.download(float^ dst, i64 n)` | `void` |  |
| `x.destroy()` | `void` |  |

### struct `VkShaders`

| call | gives | what it does |
|---|---|---|
| `VkShaders::vector_add()` | `i64[]` | SPIR-V of: layout(local_size_x = 64) buffer A { float a[]; } ... c[i] = a[i] + b[i]  (made by hand; bindings 0, 1, 2 of set 0) |

### struct `Compute`

| field | type | what it is |
|---|---|---|
| `ok` | `bool` |  |
| `error` | `String` |  |
| `device` | `i64` |  |
| `nbuf` | `i64` |  |
| `layout` | `i64` |  |
| `pipeline` | `i64` |  |
| `dset` | `i64` |  |
| `cmd` | `i64` |  |
| `queue` | `i64` |  |
| `fn_update` | `i64` |  |
| `fn_submit` | `i64` |  |
| `fn_wait` | `i64` |  |
| `fn_begin` | `i64` |  |
| `fn_end` | `i64` |  |
| `fn_bindp` | `i64` |  |
| `fn_binds` | `i64` |  |
| `fn_dispatch` | `i64` |  |
| `module` | `i64` |  |
| `setlayout` | `i64` |  |
| `pool` | `i64` |  |
| `cpool` | `i64` |  |
| `d_pipeline` | `i64` |  |
| `d_playout` | `i64` |  |
| `d_slayout` | `i64` |  |
| `d_pool` | `i64` |  |
| `d_cpool` | `i64` |  |
| `d_module` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `x.bind(i64 binding, VkBuf b)` | `void` | b is copied: a struct that has a method called free would be freed at the end of the call |
| `x.destroy()` | `void` | destroy what make_compute made (call it before vk.close()) |
| `x.run(i64 gx, i64 gy, i64 gz)` | `bool` | one run: gx * gy * gz groups; it returns when the GPU is done (false and `error` when a call fails) |

### struct `Vk`

| field | type | what it is |
|---|---|---|
| `lib` | `i64` |  |
| `instance` | `i64` |  |
| `phys` | `i64` |  |
| `ok` | `bool` |  |
| `log` | `String` |  |
| `device_name` | `String` |  |
| `api_version` | `i64` |  |
| `vendor_id` | `i64` |  |
| `device_type` | `i64` | 0 other, 1 integrated, 2 discrete, 3 virtual, 4 cpu |
| `memory_mb` | `i64` |  |
| `has_compute` | `bool` |  |
| `queue_families` | `i64` |  |
| `family` | `i64` | the queue family that does compute |
| `device` | `i64` | the logical device (0 until make_device) |
| `queue` | `i64` |  |
| `mem_props` | `i64` | a copy of VkPhysicalDeviceMemoryProperties |

| call | gives | what it does |
|---|---|---|
| `x.fn(String name)` | `i64` | the address of a Vulkan function by name |
| `x.api_text()` | `String` | the Vulkan version as text |
| `Vk::open()` | `Vk` | make an instance and look at the first chip: `device_name`, `api_version`, `memory_mb`, `has_compute`, `queue_families`; `ok` and `log` |
| `Vk::result_text(i64 rc)` | `String` |  |
| `x.make_device()` | `bool` | the logical device with one queue of the compute family |
| `x.make_compute(i64[] spirv, i64 nbuf)` | `Compute` | a compute pipeline from SPIR-V words (the entry point is called main); the shader uses the storage buffers 0 .. nbuf - 1 of set 0 |
| `x.memory_type(i64 bits, i64 flags)` | `i64` | the index of a memory type that is in the bits and has all the flags (bit 0 device local, 1 host visible, 2 host coherent), or -1 |
| `x.make_buffer(i64 bytes)` | `VkBuf` | a buffer of this many bytes (for storage and for copies) in memory that both the CPU and the GPU see (host visible and coherent, device local when there is such a type); the CPU reads and writes it through b.ptr |
| `x.close()` | `void` | destroy the instance |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `vk_result_text(i64 rc)` | `String` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

The first step of Vulkan from Jex, on the real driver (no app needed): an instance, the first graphics chip, a logical device, buffers both CPU and GPU see, and a compute pipeline (vector add as the first one). Needs `jexcmp -dyn` and `<native>`.

## The first minute

```
#import <vulkan>
Vk vk = Vk::open();
if !vk.ok { jout << vk.log << "\n"; return; }
jout << vk.device_name << " " << vk.api_text() << "\n";
vk.close();
```

## The calls you need

| call | what it does |
|---|---|
| `Vk::open()` `vk.ok` `vk.log` | the instance and the chip |
| `vk.make_device()` | a logical device and a queue |
| `vk.make_buffer(bytes)` `b.upload` `b.download` | memory for numbers |
| `vk.make_compute(spirv, nbuf)` `bind` `run(gx, gy, gz)` | a compute job |
| `Vulkan::result_text(rc)` | the text of a VkResult |
| `vk.close()` | end |

## Mistakes that people make

* No driver means `vk.ok` is false: read `vk.log`.
* Build with `jexcmp -dyn`.
* Destroy buffers and pipelines before `vk.close()`.

## Memory

Buffers are device-visible memory of the size you ask.

## Cost

Making a device and a pipeline costs milliseconds; do it once.
