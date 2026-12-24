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
| [`<anim>`](anim.md) | 0.9.1 | the animations of the terminal as PURE functions (a frame is a String; nothing is written here) |
| [`<animsfx>`](animsfx.md) | 0.4.0 | the sounds of the animations, made in code (no sound files): a sound is a few tones, sweeps and beeps put together and written as a WAV file |
| [`<ansi>`](ansi.md) | 0.1.2 | colours, the cursor, a progress bar and questions for programs in a terminal |
| [`<app>`](app.md) | 0.1.0 | screens, events, timers and settings for an app |
| [`<args>`](args.md) | 0.1.2 | read the command line of a tool without writing the loop again: flags, options with a value, plain words |
| [`<astar>`](astar.md) | 0.2.1 | the shortest way on a grid of tiles (A*): for characters that walk around walls |
| [`<atomicx>`](atomicx.md) | 0.1.0 | the whole set of atomic operations on a whole number that threads share |
| [`<bigint>`](bigint.md) | 0.1.2 | whole numbers of any length (0 and up): add, subtract, multiply, divide by a small number |
| [`<bitmap>`](bitmap.md) | 0.1.0 | a bit map and aligned first-fit runs for page frames |
| [`<bpe>`](bpe.md) | 0.1.0 | byte pair encoding tokenizer for language models |
| [`<busy>`](busy.md) | 0.3.5 | a spinner for a wait that cannot be drawn by the program itself (it is blocked in a call: the net, a file, a build) |
| [`<canvas>`](canvas.md) | 0.9.191 | drawing with characters, with a depth buffer |
| [`<canvas2d>`](canvas2d.md) | 0.2.0 | one interface for drawing 2D, so that a game is written once and runs on every graphics backend |
| [`<camera>`](camera.md) | 0.1.0 | the camera of the phone for a program: the permission, a picture as dots, and <vision> |
| [`<cbor>`](cbor.md) | 0.1.0 | CBOR (RFC 8949): writer, reader, diagnostic notation |
| [`<cgate>`](cgate.md) | 0.6.7 | libcgate: the way in and out of the machine to the network (the library under the tool cgate; cnf and the others use it too) |
| [`<checksum>`](checksum.md) | 0.1.0 | CRC-32, CRC-32C, CRC-16, Adler-32 and Fletcher-16 checksums |
| [`<cli>`](cli.md) | 0.2.1 | which word was meant when a command line has a wrong word |
| [`<collide>`](collide.md) | 0.1.0 | do two shapes touch: boxes, circles, points, segments and rays, for games |
| [`<complex>`](complex.md) | 0.9.187 | complex numbers |
| [`<compute>`](compute.md) | 0.1.3 | GPU compute that is compiled once and run many times on numbers that stay on the chip |
| [`<config>`](config.md) | 0.1.0 | settings from defaults, a file, the environment and the command line |
| [`<console>`](console.md) | 0.1.1 | text on the console of a machine without an OS (a #target with a console line: a byte register of a UART) |
| [`<cookie>`](cookie.md) | 0.1.0 | HTTP cookies: parse, write, and a jar |
| [`<cpuinfo>`](cpuinfo.md) | 0.1.1 | what CPU the program runs on |
| [`<csvx>`](csvx.md) | 0.1.2 | read and write comma-separated text |
| [`<dataset>`](dataset.md) | 0.1.0 | the table of numbers that a model learns from: CSV, scaling, one-hot, split, batches |
| [`<datetime>`](datetime.md) | 0.1.1 | ISO 8601 dates with fixed UTC offsets |
| [`<deflate>`](deflate.md) | 0.1.2 | CRC-32, DEFLATE and gzip |
| [`<detect>`](detect.md) | 0.1.1 | motion, a colour and edges in a picture of plain pixels |
| [`<dialog>`](dialog.md) | 0.1.1 | conversations with choices, written in a plain text file |
| [`<difflib>`](difflib.md) | 0.1.0 | what changed between two lists of lines: the shortest edit script and a unified diff |
| [`<digest>`](digest.md) | 0.1.0 | MD5 and SHA-1 (old hashes: for file checks, ETags, git object names, the WebSocket handshake; NOT for passwords or secrets) |
| [`<discord>`](discord.md) | 0.2.5 | a bot of Discord in Jex: REST (send, read messages by asking) and the live Gateway (events as they happen) |
| [`<draw2d>`](draw2d.md) | 0.1.2 | more shapes over any Canvas2d (OpenGL, memory, terminal ...): ellipses, rounded boxes, rings, arcs, curves, polygons, gradients, outlines |
| [`<drive>`](drive.md) | 0.1.1 | the drives of Chemora OS (design 44): the letter before the colon, `h:/docs`, `0:/Download`, `:/x` (home), `r:/` |
| [`<ease>`](ease.md) | 0.1.1 | easing curves for animation: how a value moves from 0 to 1 (slow start, slow end, bounce...) |
| [`<elf>`](elf.md) | 0.1.0 | ELF reader for kernel and loader authors |
| [`<errctx>`](errctx.md) | 0.1.0 | error context: wrap, chain, many errors, back off |
| [`<example>`](example.md) | 1.2.0 | a tiny library that shows the format of a library for jex (this file is the whole library) |
| [`<exapi>`](exapi.md) | 0.1.7 | exapi |
| [`<fdt>`](fdt.md) | 0.1.0 | device tree blob (.dtb) reader for a kernel or a loader |
| [`<font>`](font.md) | 0.1.2 | real text for apps: reads a TrueType font file (the fonts of the phone are in /system/fonts: Roboto-Regular.ttf, NotoSansThai-Regular.ttf ...), |
| [`<fuzzy>`](fuzzy.md) | 0.1.0 | edit distance, Jaro-Winkler and "did you mean" for texts |
| [`<gamej>`](gamej.md) | 0.3.0 | Jaric Engine: a small game engine |
| [`<gamelib>`](gamelib.md) | 0.3.7 | JARIC ENGINE, a small game engine for the terminal and the Jaric app |
| [`<geom>`](geom.md) | 0.1.2 | shapes that touch: boxes, circles, segments, rays and polygons (for games, physics, pickers) |
| [`<gguf>`](gguf.md) | 0.2.4 | a reader of GGUF model files (the format of llama.cpp): metadata, the tokens, and the tensors as float32 |
| [`<gamelib>`](gamelib.md) | 0.3.8 | JARIC ENGINE, a small game engine for the terminal and the Jaric app |
| [`<geom>`](geom.md) | 0.1.1 | shapes that touch: boxes, circles, segments, rays and polygons (for games, physics, pickers) |
| [`<gguf>`](gguf.md) | 0.2.5 | a reader of GGUF model files (the format of llama.cpp): metadata, the tokens, and the tensors as float32 |
| [`<glapp>`](glapp.md) | 0.2.1 | a game that is a shared library inside an Android app: the app (a GLSurfaceView) owns the screen and the OpenGL ES context |
| [`<glcanvas>`](glcanvas.md) | 0.2.3 | the Canvas2d interface on OpenGL ES 3 (and on ES 2): every shape of a frame goes into one buffer and is drawn with ONE call |
| [`<glob>`](glob.md) | 0.2.1 | does a name fit a pattern with * (any text), ? (one character) and [abc] / [a-z] (one of)? |
| [`<golden>`](golden.md) | 0.1.0 | golden pictures to compare every drawing backend |
| [`<gpu>`](gpu.md) | 0.2.7 | the graphics chip through the Jaric app |
| [`<graph>`](graph.md) | 0.1.0 | shortest ways, order of tasks, groups and the cheapest tree on a graph |
| [`<heap>`](heap.md) | 0.1.1 | alloc and free on a machine without an OS: blocks of any size from the heap range of a #target, and free one at a time (first fit, neighbours are joined) |
| [`<host>`](host.md) | 0.1.0 | files, links, copy, walk, temp folders and numbers of the machine |
| [`<html>`](html.md) | 0.1.1 | an HTML subset read into a tree (the first stage of the mipo engine) |
| [`<httpserver>`](httpserver.md) | 0.1.0 | a small HTTP/1.1 server: read a request, send an answer |
| [`<imap>`](imap.md) | 0.1.0 | read and manage mail by IMAP (TLS, STARTTLS, LOGIN / XOAUTH2, search, fetch, flags, append) |
| [`<ini>`](ini.md) | 0.1.2 | settings files with [sections] and name = value lines |
| [`<jexask>`](jexask.md) | 0.1.0 | questions of a command-line tool (ask, confirm, choose) in the style of gh |
| [`<jexcli>`](jexcli.md) | 0.1.0 | the command line of a tool described once (the CLI standard as a library) |
| [`<jexgui>`](jexgui.md) | 0.1.0 | the frame of a graphical app: ui widgets on any Canvas2d with the screens, events and timers of app |
| [`<jextui>`](jextui.md) | 0.1.0 | a terminal user interface with windows, widgets and a focus moved by keys |
| [`<jexui>`](jexui.md) | 0.1.0 | widget toolkit: layout, focus, events, drawing on any Canvas2d |
| [`<jobs>`](jobs.md) | 0.1.3 | run many small jobs on several threads |
| [`<jpeg>`](jpeg.md) | 0.1.1 | reads JPEG pictures (baseline and extended sequential Huffman, 8 bits: grey and YCbCr, any subsampling, restart markers) |
| [`<kdf>`](kdf.md) | 0.1.1 | passwords to keys: PBKDF2 (RFC 8018) with HMAC-SHA-256 / 384 / 512 |
| [`<keymap>`](keymap.md) | 0.1.2 | say what a key does by a name, so the player can change the keys |
| [`<kmeans>`](kmeans.md) | 0.1.0 | groups the rows of a table into k clusters (Lloyd's method) |
| [`<kvstore>`](kvstore.md) | 0.1.0 | a small key-value store in one file (an append-only log) |
| [`<lists>`](lists.md) | 0.1.1 | the things done to a list again and again: add up, find, turn round, no doubles, join |
| [`<llama>`](llama.md) | 0.2.4 | runs Llama-style language models from GGUF files on the phone (CPU): the forward pass, a SentencePiece tokenizer, sampling |
| [`<logger>`](logger.md) | 0.1.0 | structured logs: levels, fields, logfmt or JSON, files that turn over |
| [`<mail>`](mail.md) | 0.1.0 | the shared connection of the mail libraries (plain, TLS, STARTTLS, lines, redaction) |
| [`<mathx>`](mathx.md) | 0.1.0 | gcd, primes, modular powers, erf, gamma and the normal distribution |
| [`<menu>`](menu.md) | 0.1.3 | interactive menus for the terminal: a list to choose from (arrows, Enter, a number, Esc), a command palette (type to filter, fuzzy), a list of settings |
| [`<metrics>`](metrics.md) | 0.1.0 | numbers that say how good a model is: accuracy, confusion matrix, F1, errors, R squared |
| [`<mime>`](mime.md) | 0.1.0 | e-mail messages: headers, multipart, codecs, addresses, dates (read and write) |
| [`<mlp>`](mlp.md) | 0.1.4 | train a small network in a few lines (on top of <xtorch>) |
| [`<msgpack>`](msgpack.md) | 0.1.0 | MessagePack: writer, reader, text form |
| [`<multipart>`](multipart.md) | 0.1.0 | multipart/form-data: parser and builder |
| [`<native>`](native.md) | 0.1.6 | call the libraries of the system |
| [`<noise>`](noise.md) | 0.1.1 | smooth random values for worlds, clouds, water and wobble (value noise; the same seed gives the same world on every phone) |
| [`<npu>`](npu.md) | 0.3.1 | the NPU of the phone through NNAPI: layers with FIXED weights: NpuLinear, NpuConv2d, and a whole network as one model (NpuNet) |
| [`<oauth>`](oauth.md) | 0.1.0 | OAuth 2.0 without a browser: device flow, refresh, PKCE, XOAUTH2 |
| [`<obstacle>`](obstacle.md) | 0.1.1 | go, slow or stop from distance readings (a robot car, no hardware) |
| [`<opengl3>`](opengl3.md) | 0.3.3 | OpenGL ES 3.1 / 2.0 on the real driver |
| [`<os>`](os.md) | 0.2.1 | the upper layer of a machine without an operating system (a #target program, docs/BARE.md): Console, Pool and Heap |
| [`<pe>`](pe.md) | 0.1.0 | pe |
| [`<phys2d>`](phys2d.md) | 0.2.1 | a body that falls and walks in a world of tiles, and a camera that follows it |
| [`<png>`](png.md) | 0.1.3 | reads PNG pictures |
| [`<pool>`](pool.md) | 0.1.2 | memory without an OS: blocks taken in a row from a range of addresses, all given back at once (no free of one block) |
| [`<pop3>`](pop3.md) | 0.1.0 | download mail by POP3 (TLS, STLS, USER / PASS, RETR, TOP, DELE) |
| [`<popupcanvas>`](popupcanvas.md) | 0.1.5 | the screen window of cmf as a canvas |
| [`<process>`](process.md) | 0.1.0 | run another program and read its output, errors and exit code |
| [`<profile>`](profile.md) | 0.2.3 | timers by name, for a frame or a function (a start and a stop cost about 0.2 to 0.4 us) |
| [`<qr>`](qr.md) | 0.2.2 | reads QR codes from a picture (a photo from the camera, a screenshot): the dots in, the text out; and makes them: the text in, the dots out (Qr::make) |
| [`<quat>`](quat.md) | 0.9.189 | rotations in 3D (quaternions) |
| [`<retrieve>`](retrieve.md) | 0.2.1 | search in your own texts (BM25): the documents, the READMEs, the examples |
| [`<ring>`](ring.md) | 0.1.2 | a ring of fixed size: new things push out the oldest (the last lines of a log, the last positions of a player) |
| [`<rng>`](rng.md) | 0.1.1 | random numbers that you own: each Rng has its own series, the same seed gives the same series (for games, tests, AI) |
| [`<savedata>`](savedata.md) | 0.1.1 | save and load a game: names with values in a text file that can be read by eye |
| [`<screen>`](screen.md) | 0.9.189 | a picture of colour dots in the terminal |
| [`<semver>`](semver.md) | 0.1.1 | version numbers such as 1.2.3-beta.1 |
| [`<shaders>`](shaders.md) | 0.1.3 | shader source from files: #include, #define from the program, and a check for a changed file (hot reload) |
| [`<simd>`](simd.md) | 0.10.0 | vectors of 2 or 4 numbers in one register (NEON) |
| [`<slab>`](slab.md) | 0.1.0 | memory in blocks of one size: take a block, give it back, take it again |
| [`<smtp>`](smtp.md) | 0.1.0 | send mail by SMTP (TLS, STARTTLS, PLAIN / LOGIN / XOAUTH2) |
| [`<socbt>`](socbt.md) | 0.1.0 | the Bluetooth devices around you: a scan with the name, the address and the strength, and pair / unpair |
| [`<socwifi>`](socwifi.md) | 0.1.0 | the WiFi networks around you: a scan, with the strength, the channel and the kind of security of each |
| [`<shlex>`](shlex.md) | 0.1.0 | split a command line into words the way a POSIX shell does, and quote a word for a shell |
| [`<softcanvas>`](softcanvas.md) | 0.2.2 | a Canvas2d that draws into memory (no screen, no GPU): for tests of screens, for pictures of an interface |
| [`<sprite>`](sprite.md) | 0.1.4 | pictures for games: a Sprite is a picture with see-through dots; draw it, a part of it (a sprite sheet), turned, scaled |
| [`<spritebatch>`](spritebatch.md) | 0.1.3 | many sprites drawn in order: a texture atlas and a batch |
| [`<sqlite>`](sqlite.md) | 0.1.0 | a reader of SQLite 3 database files (stage 1 of the port) |
| [`<stats>`](stats.md) | 0.9.188 | numbers about a list of numbers |
| [`<syncx>`](syncx.md) | 0.1.0 | locks, semaphores, condition variables and barriers for threads |
| [`<sysinfo>`](sysinfo.md) | 0.1.0 | facts about the machine and a way to run programs |
| [`<table>`](table.md) | 0.1.2 | print rows of text in tidy columns (for tools and for the console of a game) |
| [`<tasks>`](tasks.md) | 0.1.3 | a function that runs on its own thread and gives a value (Task), and a queue between threads (Channel<T>) |
| [`<telegram>`](telegram.md) | 0.1.3 | a bot of Telegram in Jex |
| [`<template>`](template.md) | 0.1.2 | fill the {name} places of a text |
| [`<termcanvas>`](termcanvas.md) | 0.1.0 | a Canvas2d for the terminal (half blocks, 24-bit colour) |
| [`<test>`](test.md) | 0.1.1 | count the cases of a test program, print ok / FAIL and the last line PASS n/n |
| [`<textwrap>`](textwrap.md) | 0.1.0 | cut a text into lines of a width, add or remove an indent, shorten a text |
| [`<threadpool>`](threadpool.md) | 0.1.0 | a few threads that stay alive and take jobs from a queue |
| [`<tilemap>`](tilemap.md) | 0.2.2 | the world of a 2D game made of tiles (a Terraria or Stardew kind of world): layers, chunks, changes, saving |
| [`<timer>`](timer.md) | 0.1.1 | a stopwatch and a countdown for games and tools (monotonic time: not changed by the clock of the phone) |
| [`<tween>`](tween.md) | 0.1.1 | a value that moves from one number to another over a time, along an easing curve |
| [`<udp>`](udp.md) | 0.1.0 | UDP datagrams over IPv4: bind, send to an address, receive with a wait limit |
| [`<ui>`](ui.md) | 0.2.2 | the screens of an app: buttons, switches, sliders, progress bars, tabs and lists, with a modern look: rounded corners, soft shadows, |
| [`<url>`](url.md) | 0.1.2 | take an address apart (https://host:8080/path?x=1#top), and the %20 escapes |
| [`<utf8>`](utf8.md) | 0.2.2 | text as characters, not bytes: count, read, cut, change case, and how many columns a text takes on a screen |
| [`<uuid>`](uuid.md) | 0.1.1 | random identifiers (version 4) for saved things that must not clash |
| [`<vision>`](vision.md) | 0.1.0 | pictures for a program that looks: grey, resize, blur, edges, threshold, integral image and a Haar cascade detector |
| [`<viz>`](viz.md) | 0.1.2 | charts of the terminal as PURE functions (they return text; nothing is written here) |
| [`<vulkan>`](vulkan.md) | 0.3.6 | Vulkan on the real driver (first step) |
| [`<wav>`](wav.md) | 0.1.2 | read and write WAV sound files |
| [`<web>`](web.md) | 0.1.3 | an HTTP client for the APIs of the web (any method, headers, a body, the status), over http and https |
| [`<websocket>`](websocket.md) | 0.3.1 | a WebSocket client (RFC 6455) over ws and wss |
| [`<xml>`](xml.md) | 0.1.0 | XML: tree reader and writer |
| [`<xtorch>`](xtorch.md) | 0.7.5 | tensors and small neural networks that train on the phone |
| [`<xtorchgpu>`](xtorchgpu.md) | 0.1.2 | the matrix product of <xtorch> on the GPU (a compute shader, tiles of 16 x 16) |
| [`<zipcore>`](zipcore.md) | 0.1.1 | CRC-32, DEFLATE (inflate and a compressor), the ZIP format and its old password (ZipCrypto). Bytes live in a String |
