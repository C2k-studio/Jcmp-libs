# The libraries of Jcmp-libs: how to use them

```
jex list                 # every library; a * marks the ones installed
jex install png sprite   # fetch libraries (one or several)
jex installed            # the ones here
jex remove png           # take one away
jex lib update           # fetch newer versions
```
Then write `#import <name>` in your program and build it with `jexcmp program.jex -o program`.
Each page has: how to install it, a guide where one is written, an example that runs (with what it prints) and the list of its types and functions.
A short tour of the small libraries for games and tools: [utility-libs.md](utility-libs.md).

| library | version | what it is |
|---|---|---|
| [`<ansi>`](ansi.md) | 0.1.0 | colours, the cursor, a progress bar and questions for programs in a terminal |
| [`<args>`](args.md) | 0.1.1 | read the command line of a tool without writing the loop again: flags, options with a value, plain words |
| [`<astar>`](astar.md) | 0.2.0 | the shortest way on a grid of tiles (A*): for characters that walk around walls |
| [`<bigint>`](bigint.md) | 0.1.0 | whole numbers of any length (0 and up): add, subtract, multiply, divide by a small number |
| [`<canvas>`](canvas.md) | 0.9.189 | drawing with characters, with a depth buffer |
| [`<canvas2d>`](canvas2d.md) | 0.2.0 | one interface for drawing 2D, so that a game is written once and runs on every graphics backend |
| [`<cli>`](cli.md) | 0.2.0 | which word was meant when a command line has a wrong word |
| [`<drive>`](drive.md) | 0.1.0 | the drives of Chemora OS: `h:/docs` to a real path, the reserved names, the name of a new drive |
| [`<complex>`](complex.md) | 0.9.187 | complex numbers |
| [`<compute>`](compute.md) | 0.1.3 | GPU compute that is compiled once and run many times on numbers that stay on the chip |
| [`<console>`](console.md) | 0.1.0 | text on the console of a machine without an OS (a #target with a console line: a byte register of a UART) |
| [`<cpuinfo>`](cpuinfo.md) | 0.1.0 | what CPU the program runs on |
| [`<jpeg>`](jpeg.md) | 0.1.0 | reads JPEG pictures |
| [`<wav>`](wav.md) | 0.1.0 | read and write WAV sound files |
| [`<zipcore>`](zipcore.md) | 0.1.0 | CRC-32, DEFLATE, ZIP and its old password |
| [`<csvx>`](csvx.md) | 0.1.0 | comma-separated text: read and write |
| [`<datetime>`](datetime.md) | 0.1.0 | ISO 8601 dates with fixed UTC offsets |
| [`<deflate>`](deflate.md) | 0.1.1 | CRC-32, DEFLATE and gzip |
| [`<detect>`](detect.md) | 0.1.0 | motion, a colour and edges in a picture of plain pixels |
| [`<dialog>`](dialog.md) | 0.1.0 | conversations with choices, written in a plain text file |
| [`<digest>`](digest.md) | 0.1.0 | MD5 and SHA-1 (old hashes: for file checks, ETags, git object names, the WebSocket handshake; NOT for passwords or secrets) |
| [`<discord>`](discord.md) | 0.2.3 | a bot of Discord in Jex: REST (send, read messages by asking) and the live Gateway (events as they happen) |
| [`<draw2d>`](draw2d.md) | 0.1.1 | more shapes over any Canvas2d (OpenGL, memory, terminal ...): ellipses, rounded boxes, rings, arcs, curves, polygons, gradients, outlines |
| [`<ease>`](ease.md) | 0.1.0 | easing curves for animation: how a value moves from 0 to 1 (slow start, slow end, bounce...) |
| [`<example>`](example.md) | 1.1 | example |
| [`<exapi>`](exapi.md) | 0.1.2 | exapi |
| [`<gamej>`](gamej.md) | 0.3.0 | Jaric Engine: a small game engine |
| [`<gamelib>`](gamelib.md) | 0.3.6 | JARIC ENGINE, a small game engine for the terminal and the Jaric app |
| [`<geom>`](geom.md) | 0.1.0 | shapes that touch: boxes, circles, segments, rays and polygons (for games, physics, pickers) |
| [`<gguf>`](gguf.md) | 0.2.4 | a reader of GGUF model files (the format of llama.cpp): metadata, the tokens, and the tensors as float32 |
| [`<glapp>`](glapp.md) | 0.2.1 | a game that is a shared library inside an Android app: the app (a GLSurfaceView) owns the screen and the OpenGL ES context |
| [`<glcanvas>`](glcanvas.md) | 0.2.2 | the Canvas2d interface on OpenGL ES 3 (and on ES 2): every shape of a frame goes into one buffer and is drawn with ONE call |
| [`<glob>`](glob.md) | 0.2.0 | does a name fit a pattern with * (any text), ? (one character) and [abc] / [a-z] (one of)? |
| [`<gpu>`](gpu.md) | 0.2.6 | the graphics chip through the Jaric app |
| [`<heap>`](heap.md) | 0.1.0 | alloc and free on a machine without an OS: blocks of any size from the heap range of a #target, and free one at a time (first fit, neighbours are joined) |
| [`<html>`](html.md) | 0.1.0 | an HTML subset read into a tree (the first stage of the mipo engine) |
| [`<ini>`](ini.md) | 0.1.0 | settings files with [sections] and name = value lines |
| [`<jobs>`](jobs.md) | 0.1.2 | run many small jobs on several threads |
| [`<keymap>`](keymap.md) | 0.1.0 | say what a key does by a name, so the player can change the keys |
| [`<kvstore>`](kvstore.md) | 0.1.0 | a small key-value store in one file (an append-only log) |
| [`<lists>`](lists.md) | 0.1.0 | the things done to a list again and again: add up, find, turn round, no doubles, join |
| [`<llama>`](llama.md) | 0.2.2 | runs Llama-style language models from GGUF files on the phone (CPU): the forward pass, a SentencePiece tokenizer, sampling |
| [`<mlp>`](mlp.md) | 0.1.3 | train a small network in a few lines (on top of <xtorch>) |
| [`<native>`](native.md) | 0.1.4 | call the libraries of the system |
| [`<noise>`](noise.md) | 0.1.0 | smooth random values for worlds, clouds, water and wobble (value noise; the same seed gives the same world on every phone) |
| [`<npu>`](npu.md) | 0.3.0 | the NPU of the phone through NNAPI: layers with FIXED weights: NpuLinear, NpuConv2d, and a whole network as one model (NpuNet) |
| [`<obstacle>`](obstacle.md) | 0.1.0 | go, slow or stop from distance readings (a robot car, no hardware) |
| [`<opengl3>`](opengl3.md) | 0.3.3 | OpenGL ES 3.1 / 2.0 on the real driver |
| [`<os>`](os.md) | 0.2.0 | the upper layer of a machine without an operating system (a #target program, docs/BARE.md): Console, Pool and Heap |
| [`<pe>`](pe.md) | 0.1.0 | pe |
| [`<phys2d>`](phys2d.md) | 0.2.0 | a body that falls and walks in a world of tiles, and a camera that follows it |
| [`<png>`](png.md) | 0.1.2 | reads PNG pictures |
| [`<pool>`](pool.md) | 0.1.0 | memory without an OS: blocks taken in a row from a range of addresses, all given back at once (no free of one block) |
| [`<popupcanvas>`](popupcanvas.md) | 0.1.4 | the screen window of cmf as a canvas |
| [`<profile>`](profile.md) | 0.2.2 | timers by name, for a frame or a function (a start and a stop cost about 0.2 to 0.4 us) |
| [`<qr>`](qr.md) | 0.2.1 | reads QR codes from a picture (a photo from the camera, a screenshot): the dots in, the text out; and makes them: the text in, the dots out (Qr::make) |
| [`<quat>`](quat.md) | 0.9.188 | rotations in 3D (quaternions) |
| [`<retrieve>`](retrieve.md) | 0.2.0 | search in your own texts (BM25): the documents, the READMEs, the examples |
| [`<ring>`](ring.md) | 0.1.0 | a ring of fixed size: new things push out the oldest (the last lines of a log, the last positions of a player) |
| [`<rng>`](rng.md) | 0.1.0 | random numbers that you own: each Rng has its own series, the same seed gives the same series (for games, tests, AI) |
| [`<savedata>`](savedata.md) | 0.1.0 | save and load a game: names with values in a text file that can be read by eye |
| [`<screen>`](screen.md) | 0.9.188 | a picture of colour dots in the terminal |
| [`<semver>`](semver.md) | 0.1.0 | version numbers such as 1.2.3-beta.1 |
| [`<shaders>`](shaders.md) | 0.1.2 | shader source from files: #include, #define from the program, and a check for a changed file (hot reload) |
| [`<simd>`](simd.md) | 0.10.0 | vectors of 2 or 4 numbers in one register (NEON) |
| [`<softcanvas>`](softcanvas.md) | 0.2.0 | a Canvas2d that draws into memory (no screen, no GPU): for tests of screens, for pictures of an interface |
| [`<sprite>`](sprite.md) | 0.1.2 | pictures for games: a Sprite is a picture with see-through dots; draw it, a part of it (a sprite sheet), turned, scaled |
| [`<spritebatch>`](spritebatch.md) | 0.1.2 | many sprites drawn in order: a texture atlas and a batch |
| [`<stats>`](stats.md) | 0.9.187 | numbers about a list of numbers |
| [`<table>`](table.md) | 0.1.1 | print rows of text in tidy columns (for tools and for the console of a game) |
| [`<tasks>`](tasks.md) | 0.1.2 | a function that runs on its own thread and gives a value (Task), and a queue between threads (Channel<T>) |
| [`<telegram>`](telegram.md) | 0.1.2 | a bot of Telegram in Jex |
| [`<template>`](template.md) | 0.1.0 | fill the {name} places of a text |
| [`<test>`](test.md) | 0.1.0 | count the cases of a test program, print ok / FAIL and the last line PASS n/n |
| [`<tilemap>`](tilemap.md) | 0.2.0 | the world of a 2D game made of tiles (a Terraria or Stardew kind of world): layers, chunks, changes, saving |
| [`<timer>`](timer.md) | 0.1.0 | a stopwatch and a countdown for games and tools (monotonic time: not changed by the clock of the phone) |
| [`<tween>`](tween.md) | 0.1.0 | a value that moves from one number to another over a time, along an easing curve |
| [`<ui>`](ui.md) | 0.1.0 | the screens of an app: buttons, switches, sliders, progress bars, tabs and lists, with a modern look: rounded corners, soft shadows, |
| [`<url>`](url.md) | 0.1.1 | take an address apart (https://host:8080/path?x=1#top), and the %20 escapes |
| [`<utf8>`](utf8.md) | 0.2.0 | text as characters, not bytes: count, read, cut, change case, and how many columns a text takes on a screen |
| [`<uuid>`](uuid.md) | 0.1.0 | random identifiers (version 4) for saved things that must not clash |
| [`<vulkan>`](vulkan.md) | 0.3.4 | Vulkan on the real driver (first step) |
| [`<web>`](web.md) | 0.1.2 | an HTTP client for the APIs of the web (any method, headers, a body, the status), over http and https |
| [`<websocket>`](websocket.md) | 0.2.0 | a WebSocket client (RFC 6455) over ws and wss |
| [`<xtorch>`](xtorch.md) | 0.7.4 | tensors and small neural networks that train on the phone |
| [`<xtorchgpu>`](xtorchgpu.md) | 0.1.0 | the matrix product of <xtorch> on the GPU (a compute shader, tiles of 16 x 16) |
