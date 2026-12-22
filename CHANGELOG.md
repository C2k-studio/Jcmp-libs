# Jcmp-libs changelog (what changed in the libraries, newest first)

## Unreleased
* **Docs (no code change): `cli`, `canvas`, `png`, `tilemap`, `retrieve`, `qr`** got the 7 headings and a lesson; the docscheck baseline is shorter.
* **Tools: `tools/docscheck.py`** (new): every library must have `docs/NAME.md` with the 7 headings, a row in `docs/README.md`, `lessons/NAME.md`, `examples/NAME.jex` and a test; the 139 old gaps are in `tools/docscheck-baseline.txt`, a NEW gap fails `--check`. `tools/check.sh` now runs `stylecheck --check` and `docscheck --check` before the tests, and `tools/add.sh` prints what the added library still lacks. Run `--baseline` after you close old gaps.
* **Docs (no code change): `args`, `ansi`, `glob`, `heap`, `ini`, `ring`, `rng`, `semver`, `url`, `uuid`** got the 7 headings and a lesson (written from the headers and the function lists; `ring` says that `at` throws on a missing place). Still missing: `reports/DOCS-CHECK.md`.
* **Docs (no code change): a check of every library for docs, lessons, examples and tests** (list in `reports/DOCS-CHECK.md`). Fixed for the libraries of this session: `bpe` had no page (`docs/bpe.md`, README row, lesson); `shlex` and `textwrap` got the 7 headings; lessons for `atomics`, `threadpool`, `slab`, `udp`, `collide`, `difflib`, `kmeans`, `metrics`, `shlex`, `textwrap`.

* **Added: `app` 0.1.0** (the owner asked for a framework for apps that are their own programs, not Electron): `App` with a stack of screens (`push`, `pop`, `replace`, `back`), a queue of events (`post`, `next`), timers (`after`, `every`, `cancel`, `tick`), life (`quit`, `pause`, `resume`) and settings (`set` / `get` of text, number, bool; `load`, `save` in `~/.config/<name>`). No drawing and no clock: the session is driven by `tick` and `post`. `tests/app_test.jex` `PASS 58/58` (whole sessions worked out on paper: event order, timer times, late timers, limits of 1024 events and 64 timers, the screens, the end, settings saved and read again with a new line inside). `App` has `free(self)`; the example is clean under `jexcmp -d`. The drawing part of such a framework is `<ui>` / `<popupcanvas>`; windows, menus and a real event source are still to be written (see IDEAS). `libs/app.j`, `examples/app.jex`, `docs/app.md`, `lessons/app.md`.
* **Added: `process` 0.1.0** (the owner asked for a library that can do "everything of the system"; the std `Proc` can neither capture errors nor give input): `Process::run(cmd, args, env, cwd, input, timeout_s)` gives `Output` (`status`, `out`, `err`, `timed_out`), `Process::sh(line)`, `Process::which(name)`. Both outputs are read at the same time and the input is written at the same time (300000 bytes through `cat`, 1 MB of output). `tests/process_test.jex` `PASS 33/33` (exit codes, both streams, input, environment, folder, arguments with quotes, time limit 137, signals 137 / 143, a missing program 127, a program that closes its input: no crash; run 4 times). `Output` has `free(self)`; the example is clean under `jexcmp -d`. Linux and Android only. `libs/process.j`, `examples/process.jex`, `docs/process.md`, `lessons/process.md`.
* **Added: `host` 0.1.0** (the owner asked for a library of what the machine can do, "tell the system everything"; `os` stays the bare-metal layer, so this is a new library): `info` (`FileInfo`), `is_file`, `is_dir`, `is_link`, `size`, `mode`, `mtime`, `chmod`, `symlink`, `read_link`, `copy`, `walk`, `remove_all`, `temp_dir`, `pid`, `uid`, `gid`, `home`, `cwd`, `hostname`, `kernel`, `cpu_count`, `mem_total_kb`, `mem_available_kb`, `uptime_s`, `disk_free_kb`. `tests/host_test.jex` `PASS 57/57` (hand-worked values in a temp folder, 200000-byte copy, links, a loop that `walk` must not follow, the refusals of `remove_all`) and `tests/host_stat_test.py` `PASS 12/12` against Python `os.stat`. On this phone `/proc/version`, `/proc/uptime` and the hostname file are closed to apps: those answer "" / -1. `libs/host.j`, `examples/host.jex`, `docs/host.md`, `lessons/host.md`.
* **Added: `graph` 0.1.0** (a library that was missing: graph algorithms): `Graph` (`add_edge`, `dijkstra`, `bfs`, `path`, `toposort`, `components`, `kruskal`) and `UnionFind`. `tests/graph_test.jex` `PASS 357/357` against plain Python (heapq Dijkstra, queue BFS, Kahn, union-find) on 60 random graphs (`tests/lb6_graph_gen.py`, `tests/fixtures/graph_cases.txt`), the ways as a property, small cases by hand. The example is clean under `jexcmp -d`. `libs/graph.j`, `examples/graph.jex`, `docs/graph.md`, `lessons/graph.md`.
* **Added: `fuzzy` 0.1.0** (a library that was missing: text likeness): `distance` (Levenshtein), `osa`, `ratio`, `hamming`, `jaro`, `jaro_winkler`, `closest`, in characters (UTF-8). `tests/fuzzy_test.jex` `PASS 954/954` against plain Python versions of the definitions on 135 pairs (fixture `tests/fixtures/fuzzy_cases.txt`: classic pairs, Thai and Japanese text, random pairs), symmetry, `closest`. `libs/fuzzy.j`, `examples/fuzzy.jex`, `docs/fuzzy.md`, `lessons/fuzzy.md`.
* **Added: `checksum` 0.1.0** (a library that was missing: the checksums that files and protocols use): `crc32`, `crc32_update`, `crc32c`, `crc16` (CCITT-FALSE), `crc16_modbus`, `adler32`, `fletcher16`, `hex`. `tests/checksum_test.jex` `PASS 347/347` against Python `zlib.crc32` / `zlib.adler32` and plain Python versions of the others on 48 byte strings (fixture `tests/fixtures/checksum_cases.txt`), the published check values of `"123456789"`, every text cut in two pieces. `libs/checksum.j`, `examples/checksum.jex`, `docs/checksum.md`, `lessons/checksum.md`.
* **Docs (no code change, no version bump): `exapi`, `gpu`, `html`, `popupcanvas`, `vulkan`** now have the 7 headings and a lesson (written from the header and the tests of each library; the ones that need the app or a driver say so). stylecheck: 66 -> 68 of 110 libraries without a problem (the others of the five still have prefixed functions).
* **Docs (no code change, no version bump): `utf8`, `softcanvas`, `spritebatch`, `anim`, `cgate`** now have the 7 headings (What it is, The first minute, The calls you need, Mistakes that people make, Memory, Cost, See also) in `docs/*.md`, a lesson in `lessons/*.md`, and examples `examples/anim.jex`, `cgate.jex` (the pure helpers: no network), `spritebatch.jex` (drawn into a buffer, the dots checked by hand: red under blue on the layers) that run. stylecheck: 61 -> 66 of 110 libraries without a problem. `spritebatch` still leaks under `-d` (no `free` on Atlas / SpriteBatch / Sprite): question Q3.
* **Added: `httpserver` 0.1.0** (owner's list: "HTTP Server"): `Httpserver::listen(port)` gives a `HttpListener` with `port`, `next(seconds)` (a `HttpRequest`: method, path, query, version, body, `header`, `param`), `reply(status, type, body)`, `close`; the pure parts `Httpserver::response`, `parse_request`, `content_length`, `url_decode`, `reason`. Bad requests get a 400 / 408 / 413 / 431 and `next` gives an Error (the server goes on). `tests/httpserver_test.jex` `PASS 64/64` (RFC 9110 / 9112 forms by hand, and real exchanges on 127.0.0.1: GET, POST in two pieces, bad line, body over 1 MB, early close, no client; run 4 times). One thread, no TLS, no keep-alive. Because a struct must be declared before use, the helpers are in `HttpWire` / `HttpParse` and `Httpserver` forwards to them. `libs/httpserver.j`, `examples/httpserver.jex`, `docs/httpserver.md`.
* **Added: `udp` 0.1.0** (owner's list: "UDP, IPv6"; the UDP part): `Udp::bind(port)` gives a `UdpSocket` with `port`, `send_to`, `recv(seconds)`, `from_ip`, `from_port`, `close`. `tests/udp_test.jex` `PASS 34/34` on 127.0.0.1 (byte-exact for all 256 byte values, empty, 1400 and 20000 bytes; one datagram for each send; the sender; the timeout; refused addresses, ports, 65508 bytes and a port in use; run 6 times). **IPv6 is not done**: the std library has no IPv6 socket call (a request for A). A send of 60000 bytes got error 105 (ENOBUFS) on this phone, so the test uses 20000. The struct carrying a `Result` of itself did not compile (the Result is emitted before the struct), so the socket is `UdpSocket` and `Udp` holds `bind`. `libs/udp.j`, `examples/udp.jex`, `docs/udp.md`.
* **Added: `slab` 0.1.0** (owner's list: "Allocator หลายรูปแบบ"; next to the bump `pool`, the first-fit `heap` and the std `Arena`): a fixed-size block allocator: `Slab::make(words, count)`, `take`, `give` (a wrong give is refused), `ptr`, `in_use`, `used`, `left`, `capacity`, `reset`. `tests/slab_test.jex` `PASS 43/43`: 3 scripts of 1960 random takes and gives against a Python model of the policy (the answer of each operation equal), the rules by hand; the mistakes of the caller are in `tests/ml_panic_test.py` (42/42). `libs/slab.j`, `examples/slab.jex`, `docs/slab.md`.
* **Added: `atomics` 0.1.0** (owner's list of what is missing: "Atomic Memory Operations ที่ครบถ้วน"): `load`, `store`, `exchange`, `fetch_add` / `fetch_sub` / `fetch_and` / `fetch_or` / `fetch_xor`, `add`, `sub`, `inc`, `dec`, `min`, `max`, `cas` (bool), `flag_set`, made from the std `Atomic` add / swap / cas. `tests/atomics_test.jex` `PASS 42/42` (every operation by hand on one thread, then 4 threads x 5000 steps on one memory: counters, bits, max, min, xor, a cas counter and a flag won by one thread; run 5 times). `libs/atomics.j`, `examples/atomics.jex`, `docs/atomics.md`.
* **Added: `threadpool` 0.1.0** (owner's list: "Thread Pool"): `Threadpool::make(threads, capacity)`, `submit`, `wait`, `pending`, `close`. `tests/threadpool_test.jex` `PASS 22/22` (1000 jobs, every job once, order on one thread, a queue of 4 places with 500 jobs, close does the waiting jobs, sizes cut, pools one after another; no sleep with a limit; run 4 times). Under `jexcmp -d` the example is clean. A `free(self)` that called `close()` crashed (a segmentation fault when the pool goes out of scope), so `free` only gives the memory back: call `close()` first (written in the header). `libs/threadpool.j`, `examples/threadpool.jex`, `docs/threadpool.md`.
* **Added: `bpe` 0.1.0** (new library, for training a language model such as the Gpt of `xtorch`): byte pair encoding: `Bpe::train(text, merges)`, `encode`, `decode`, `piece`, `vocab_size`, `save` / `load`. `tests/bpe_test.jex` `PASS 1433/1433`: 416 cases against a naive Python version of the method (the merges learned and the ids of the probes), properties (decode of encode is the text for any bytes, save then load gives the same merges), the errors of `load`. The test found that `load` of a word stopped with an exception: fixed. `libs/bpe.j`, `examples/bpe.jex`. **No docs page and no README row yet** (not done: out of time).
* **Added: `metrics` 0.1.0** (new library, owner's word "libraries that are missing: work, games, training AI"; the names are mine, in the style of Python): accuracy, confusion matrix, precision, recall, F1, macro F1, mse, mae, rmse, r2, log loss, argmax of rows (the definitions of scikit-learn). `tests/metrics_test.jex` `PASS 117/117` against numpy; the mistakes of the caller stop the program (`tests/ml_panic_test.py`, 16 cases of metrics, dataset and kmeans). `libs/metrics.j`, `examples/metrics.jex`, `docs/metrics.md`.
* **Added: `dataset` 0.1.0**: CSV of numbers (`from_csv`), `zscore`, `minmax`, `one_hot`, `shuffled`, `split` (a test share rounded up as scikit-learn), `take_rows`, `batch`, `batch_count`. `tests/dataset_test.jex` `PASS 112/112` (numpy, Python float(), properties of the mix and the fairness of the mix over 2000 draws); the test found that `from_csv` left `cols` set after an error: fixed before the first version. `libs/dataset.j`, `examples/dataset.jex`, `docs/dataset.md`, `lessons/dataset.md`.
* **Added: `kmeans` 0.1.0**: k-means with the farthest-first start (no random numbers: the same table gives the same answer), `fit`, `predict_one`, `predict`. `tests/kmeans_test.jex` `PASS 64/64`: 10 tables against a numpy version of the same method (the middles, the labels, the inertia and the number of rounds equal), three blobs found whole. `libs/kmeans.j`, `examples/kmeans.jex`, `docs/kmeans.md`.
* **Added: `collide` 0.1.0** (games): `rect_rect`, `circle_circle`, `circle_rect`, `point_rect`, `point_circle`, `segment_rect`, `segments`, `ray_rect`. `tests/collide_test.jex` `PASS 1874/1874`: 1840 cases against Python with exact fractions, each by another method (`tests/fixtures/collide_cases.txt`), and the rules by hand. `libs/collide.j`, `examples/collide.jex`, `docs/collide.md`.
* **Added: `difflib` 0.1.0** (work): `lines`, `edits` (the shortest script), `distance`, `unified` (GNU format). `tests/difflib_test.jex` `PASS 1218/1218`: the diff of 125 pairs of files is **the same text as GNU `diff -u`** for the contexts 3, 1 and 0, the distance of 80 pairs with many equal lines equals the table of dynamic programming of Python; `tests/difflib_patch_test.py` `PASS 196/196`: GNU `patch` turns a into b with the diff of this library (100 random pairs with equal and moved lines) and the diff has as many changed lines as GNU diff's. `libs/difflib.j`, `examples/difflib.jex`, `docs/difflib.md`.
* **Changed (LB-4): `docs/phys2d.md` (the 7 headings) and `lessons/phys2d.md`** (the struct `Phys2d` made the file longer than 150 lines, so the full form is asked); **`tools/stylecheck-baseline.txt` written again: 265 -> 132 lines** (`python3 tools/stylecheck.py --baseline`; `--check` says ok): the list of old debts only gets shorter.
* **Changed (LB-4, `docs/LIBRARY-STANDARD.md`: a line is at most 200 characters; the owner's standard says the first line is one line): the first lines of `menu`, `phys2d`, `spritebatch`, `web`, `glcanvas`, `vision`** are cut to under 200 characters (the notes that were on the first line moved to the second or are shorter; for `spritebatch` and `glcanvas` a doubled `#import` at the end of the first line, made by the first pass of LB-4, is gone). Comment lines only. `libs/menu.j` ... `docs/README.md`, `index.txt`.
* **Fixed (the standard asks `free(self)` and no `never freed` under `jexcmp -d`): `vision` and `camera`**: `Cascade` has `free(self)` and keeps its weak classifiers in flat lists (a struct with `free` in an array made the compiler write `adr x1, Weak__free` for a function it had dropped: reported to A in `IDEAS.md`), `Frame` has `free(self)`, and the temporaries of `trim() + ""` / `slice(...) + ""` are gone from `Cascade::parse` and `Camera::parse_answer`. `examples/vision.jex` under `-d`: no leak (was 1 block of 48 bytes). `libs/vision.j`, `libs/camera.j`.
* **Changed (tools): `tools/run_tests.sh`**: the three tests that start a fake server (`camera_app_test`, `exapi_app_test`, `web_server_test`) get the 60 s limit of `websocket_test` (they build a program and wait 1 s for the server: 5 s on a quiet phone, over 10 s under load).
* **Added (LB-4): `xtorchgpu` 0.1.2: the struct `Xtorchgpu`** (named like the library: `enable`, `disable`; `XtorchGpu` stays) and `tests/xtorchgpu_test.jex`. `libs/xtorchgpu.j`, `docs/xtorchgpu.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4): `exapi` 0.1.7: the first line and the struct `Exapi`**: the first line is the standard form (`exapi 0.1.7 -- what it is.   #import <exapi>`), the struct `Exapi` (`inside`, `version`, `request`) is named like the library; `Ex` stays. New `tests/exapi_test.jex` `PASS` (the words of a line, the paths, the search on the PATH, outside cmf); the run against the fake app is now `tests/exapi_app_test.sh` (91/91). `libs/exapi.j`, `tests/exapi_test.jex`, `tests/exapi_app_test.sh`, `docs/exapi.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `zipcore` 0.1.1: the struct `Zipcore`**, named like the library, with the calls in the style of the others (crc32, inflate, deflate, read_file); the old names stay. `libs/zipcore.j`, `tests/zipcore_test.jex`, `docs/zipcore.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `phys2d` 0.2.1: the struct `Phys2d`**, named like the library, with the calls in the style of the others (body, camera); the old names stay. `libs/phys2d.j`, `tests/phys2d_test.jex`, `docs/phys2d.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `vulkan` 0.3.6: the struct `Vulkan`**, named like the library, with the calls in the style of the others (result_text); the old names stay. `libs/vulkan.j`, `tests/vulkan_test.jex`, `docs/vulkan.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `shaders` 0.1.3: the struct `Shaders`**, named like the library, with the calls in the style of the others (load); the old names stay. `libs/shaders.j`, `tests/shaders_test.jex`, `docs/shaders.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `gguf` 0.2.5: the struct `Gguf`**, named like the library, with the calls in the style of the others (); the old names stay. `libs/gguf.j`, `tests/gguf_test.jex`, `docs/gguf.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `gamelib` 0.3.8: the struct `Gamelib`**, named like the library, with the calls in the style of the others (open, rgb, overlap); the old names stay. `libs/gamelib.j`, `tests/gamelib_test.jex`, `docs/gamelib.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `tasks` 0.1.3: the struct `Tasks`**, named like the library, with the calls in the style of the others (run); the old names stay. `libs/tasks.j`, `tests/tasks_test.jex`, `docs/tasks.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `timer` 0.1.1: the struct `Timer`**, named like the library, with the calls in the style of the others (stopwatch, countdown, every); the old names stay. `libs/timer.j`, `tests/timer_test.jex`, `docs/timer.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4, the style of `docs/LIBRARY-STYLE.md`): `csvx` 0.1.2: the struct `Csvx`**, named like the library, with the calls in the style of the others (parse_line, write_line, parse); the old names stay. `libs/csvx.j`, `tests/csvx_test.jex`, `docs/csvx.md`, `docs/README.md`, `index.txt`.
* **Added (LB-4): 17 examples** `examples/NAME.jex` that build and run (each prints what the library does; no library changed): `csvx`, `discord`, `drive`, `exapi`, `heap`, `jobs`, `os`, `png` (reads `tests/fixtures/rgba2x2.png`: run it from the root of the repository), `profile`, `shaders`, `tasks`, `telegram`, `viz`, `wav`, `web`, `xtorchgpu`, `zipcore`. The ones that need a network, a token or the app cmf show only what works without them (an address, a header, the answer "this is not cmf").
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `stats` 0.9.188: the first lines of `libs/stats.j`** (comment lines only): `stats 0.9.188 -- what it is.   #import <stats>` and the line `using Stats;` (it said `Stats: ... #import <math>   using math::stats;`, a header without a version). `libs/stats.j`, `docs/stats.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `xtorchgpu` 0.1.1: the using line of `libs/xtorchgpu.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`xtorchgpu 0.1.1 -- what it is.   #import <xtorchgpu>` in one line and the line `using Xtorchgpu;`). `libs/xtorchgpu.j`, `docs/xtorchgpu.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `websocket` 0.3.1: the using line of `libs/websocket.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`websocket 0.3.1 -- what it is.   #import <websocket>` in one line and the line `using Websocket;`). `libs/websocket.j`, `docs/websocket.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `ui` 0.2.2: the first line of `libs/ui.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`ui 0.2.2 -- what it is.   #import <ui>` in one line). `libs/ui.j`, `docs/ui.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `tilemap` 0.2.2: the using line of `libs/tilemap.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`tilemap 0.2.2 -- what it is.   #import <tilemap>` in one line and the line `using Tilemap;`). `libs/tilemap.j`, `docs/tilemap.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `spritebatch` 0.1.3: the first line and the using line of `libs/spritebatch.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`spritebatch 0.1.3 -- what it is.   #import <spritebatch>` in one line and the line `using Spritebatch;`). `libs/spritebatch.j`, `docs/spritebatch.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `sprite` 0.1.4: the first line of `libs/sprite.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`sprite 0.1.4 -- what it is.   #import <sprite>` in one line). `libs/sprite.j`, `docs/sprite.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `softcanvas` 0.2.2: the first line and the using line of `libs/softcanvas.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`softcanvas 0.2.2 -- what it is.   #import <softcanvas>` in one line and the line `using Softcanvas;`). `libs/softcanvas.j`, `docs/softcanvas.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `savedata` 0.1.1: the using line of `libs/savedata.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`savedata 0.1.1 -- what it is.   #import <savedata>` in one line and the line `using Savedata;`). `libs/savedata.j`, `docs/savedata.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `quat` 0.9.189: the first line and the using line of `libs/quat.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`quat 0.9.189 -- what it is.   #import <quat>` in one line and the line `using Quat;`). `libs/quat.j`, `docs/quat.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `popupcanvas` 0.1.5: the using line of `libs/popupcanvas.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`popupcanvas 0.1.5 -- what it is.   #import <popupcanvas>` in one line and the line `using Popupcanvas;`). `libs/popupcanvas.j`, `docs/popupcanvas.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `menu` 0.1.3: the first line of `libs/menu.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`menu 0.1.3 -- what it is.   #import <menu>` in one line). `libs/menu.j`, `docs/menu.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `keymap` 0.1.2: the using line of `libs/keymap.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`keymap 0.1.2 -- what it is.   #import <keymap>` in one line and the line `using Keymap;`). `libs/keymap.j`, `docs/keymap.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `glcanvas` 0.2.3: the first line and the using line of `libs/glcanvas.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`glcanvas 0.2.3 -- what it is.   #import <glcanvas>` in one line and the line `using Glcanvas;`). `libs/glcanvas.j`, `docs/glcanvas.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `font` 0.1.2: the first line of `libs/font.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`font 0.1.2 -- what it is.   #import <font>` in one line). `libs/font.j`, `docs/font.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `datetime` 0.1.1: the using line of `libs/datetime.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`datetime 0.1.1 -- what it is.   #import <datetime>` in one line and the line `using Datetime;`). `libs/datetime.j`, `docs/datetime.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `canvas` 0.9.191: the first line of `libs/canvas.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`canvas 0.9.191 -- what it is.   #import <canvas>` in one line). `libs/canvas.j`, `docs/canvas.md`, `docs/README.md`, `index.txt`.
* **Changed (LB-4, the style of `docs/LIBRARY-STYLE.md`): `bigint` 0.1.2: the using line of `libs/bigint.j`** (comment lines only, no code changed): the standard form that `tools/stylecheck.py` asks for (`bigint 0.1.2 -- what it is.   #import <bigint>` in one line and the line `using Bigint;`). `libs/bigint.j`, `docs/bigint.md`, `docs/README.md`, `index.txt`.
* **Added: `vision` 0.1.0** (new library; the owner asked for "opencv" to scan faces; the name is mine, the owner may change it): `Gray` (grey picture; methods `from_rgba` (the grey of Pillow), `resize` (bilinear), `blur`, `convolve3`, `edges` (Sobel), `threshold`, `histogram`, `otsu`, `integral`, `integral_sq`, `mean`, `crop`, `draw_box`, `to_rgba`), `Integral` (`sum` of a box in 4 reads), `Rects`, and a Haar cascade detector (`Cascade::parse` of a small text format, `detect(@g, scale, neighbours, min_size)` with the windows of every size and the grouping of overlapping boxes). `tools/cv_cascade_to_text.py` turns the XML cascades of OpenCV (stumps, HAAR) into that text. `tests/vision_test.jex` `PASS 109/109` (Pillow for the grey and the enlargement, numpy for blur, correlation, Sobel, histogram, Otsu, integral and 30 boxes, a Python version of the detector on 4 pictures x 4 settings, the errors of the text format), `tests/cv_cascade_test.py` `PASS 11/11`. No cascade file is in the repository. `libs/vision.j`, `examples/vision.jex`, `docs/vision.md`, `lessons/vision.md`, `docs/README.md`, `index.txt`.
* **Added: `camera` 0.1.0** (new library): `Camera::allowed`, `ask`, `list`, `grab(facing, w, h)` (a `Frame` of RGBA dots; `grey()` for <vision>, `dot`, `mirror`) over the app cmf with the words `camera permission | request | list | frame FACING W H` (the protocol is in the header). **The app cmf must still learn the word `camera`** (for window C): the library and a fake app for the tests are done. `tests/camera_test.jex` `PASS 49/49` (the parser of the answer, a frame by hand, outside cmf) and `tests/camera_app_test.sh` (`tests/camera_cases.jex`, `tools/ex_fake.py`) `PASS 64/64`: the permission flow, the parser of the answer, a frame by hand (the dots, the grey, the mirror), the refusals of the app, a file of the wrong size, a missing file, a size over the limit, and outside cmf. `libs/camera.j`, `examples/camera.jex`, `docs/camera.md`, `lessons/camera.md`, `docs/README.md`, `index.txt`.
* **Fixed: `llama` 0.2.4 and `xtorch` 0.7.5: the random numbers of `Llama::next_rand` and `Gpt::next_rand`** (xorshift64, shifts 13, 7, 17): the logical shift right by 7 was cut with the mask 2^56 - 1 (72057594037927935), which is the mask of a shift by 8; a shift by 7 needs 2^57 - 1 (144115188075855871). The first 7 numbers of the seed 88172645463325252 were right and the 8th was 1221033143 instead of 1489468599 (Marsaglia, "Xorshift RNGs", 2003, worked in Python). Found by `llama_test` (1 case of 58). **The draws of a sampled text with a given seed are not the same as before** (a sampling with temperature 0 or top_k 1 is not changed). `libs/llama.j`, `libs/xtorch.j`, `docs/llama.md`, `docs/xtorch.md`, `docs/README.md`, `index.txt`.
* **Added: `vulkan` 0.3.5: five more result names in `vk_result_text` / `Vk::result_text`** (the enumeration `VkResult` of the Vulkan specification): 3 `VK_EVENT_SET`, 4 `VK_EVENT_RESET`, 5 `VK_INCOMPLETE` (the answer of every `vkEnumerate*` call when the list was cut: before it was written `VkResult 5`), -12 `VK_ERROR_FRAGMENTED_POOL`, -13 `VK_ERROR_UNKNOWN`. Found by `vulkan_test` (5 cases failed, 18/23 -> 23/23). `libs/vulkan.j`, `docs/vulkan.md`, `docs/README.md`, `index.txt`.
* **Tested (LB-2 batch 10, so far):** `qr_test` 202/202 (matrices against Python `qrcode`, every mask), `web_test` 198/198 (a fake server on 127.0.0.1: web 84, telegram 36, discord REST 34, Gateway 44), `xtorch_test` 299/299 (numpy, numerical derivatives), `xtorch_gpt_test` 30/30, `exapi_test` 91/91 (a fake app on a unix socket), `native_test` 53/53, `vulkan_test` 23/23. New tools for the tests: `tools/web_fake.py`, `tools/ex_fake.py`; `tools/ws_fake.py` got the `/gateway` routes. No other library changed by the tests.
* **Fixed: `screen` 0.9.189: `Screen::glow` was not symmetric.** The second round of the blur (pass 1, along x) read `tmp` while it wrote `tmp` in the same loop, so each dot was mixed with already-changed left neighbours: for one white dot at (10,10) of a 21 x 22 picture the row 10 read 6:2 7:3 8:3 9:4 | 11:3 12:3 13:2 14:1 (left of the dot brighter than right: 9:4 against 11:3). It now reads the copy of the first round (`out`): 6:2 7:2 8:3 9:4 | 11:4 12:3 13:2 14:2, the same on both sides and in the column (the values are the hand count of the box of 7 in whole numbers). Also: the first line of `libs/screen.j` is now the standard line (name, version, `#import <screen>`, license; it had no version and said `#import <gfx>   using gfx::screen`, a name that does not exist) and the page version is 0.9.189. Found by `screen_test` (the symmetry case). `libs/screen.j`, `docs/screen.md`, `docs/README.md`, `index.txt`.
* **Tested (LB-2 batch 7, 9 so far):** `font_test` 138/138 (two hand-made TrueType files), `dialog_test` 58/58, `shaders_test` 37/37, `screen_test` 121/121. No other library changed by the tests.
* **Fixed: `os` 0.2.1: `Pool::take` of a negative size** (the same bug as `pool` 0.1.2: `take(-16)` made `used` -8 and `left()` 72 of 64); it returns null now and changes nothing. Found by `os_test` (2 checks failed, 56/58 -> 58/58). `libs/os.j`, `index.txt`, docs rows.
* **Tested (LB-2 batch 5, 6, 7 so far):** `zipcore_test` 90/90, `mlp_test` 53/53, `gguf_test` 233/233, `retrieve_test` 75/75, `phys2d_test` 72/72, `simd_test` 48/48, `profile_test` 46/46, `os_test` 58/58 (Heap and Pool; the text of Console needs the simulator). No library changed by these tests alone.
* **Added: `textwrap` 0.1.0** (new library; the name follows Python `textwrap`): `Textwrap::wrap(text, width)`, `fill`, `indent(text, prefix)`, `dedent(text)`, `shorten(text, width)` (rules of Python with expand_tabs False and break_on_hyphens False, written in the header). Not in the standard library. `tests/textwrap_test.jex` `PASS 482/482`: 366 wrap, 8 indent, 15 dedent, 81 shorten cases from Python `textwrap` (`tests/lb5_textwrap_gen.py` -> `tests/fixtures/textwrap_cases.txt`). `libs/textwrap.j`, `examples/textwrap.jex`, `docs/textwrap.md`, `docs/README.md`, `index.txt`.
* **Added: `shlex` 0.1.0** (new library, owner's word 2026-12-22 "find libraries that are missing and add them"; the name follows Python `shlex`, the owner may change it): `Shlex::split(line, @ok)` (POSIX rules: `'..'`, `".."` with `\"` and `\\`, `\` outside quotes, empty words), `Shlex::quote(word)`, `Shlex::join(words)`. Not in the standard library (`Str`, `Regex` have no shell-style split). `tests/shlex_test.jex` `PASS 386/386`: 153 split, 20 quote, 100 join cases from Python `shlex` (`tests/lb5_shlex_gen.py` -> `tests/fixtures/shlex_cases.txt`), the examples of the header, a round trip of 200 lists. `libs/shlex.j`, `examples/shlex.jex`, `docs/shlex.md`, `docs/README.md`, `index.txt`.
* **Fixed: `pool` 0.1.2: `take` of a negative size** (`p.take(-16)` on a fresh pool): `n = (-16+7)/8*8 = -8` made `used` -8 and `left()` 72 of a 64 byte pool; now `take(bytes < 0)` returns null and changes nothing (`used` -8 -> 0). Found by `pool_test` (`KNOWN BUG` case, 44/45); now normal cases plus 2 new ones. `libs/pool.j`, `docs/pool.md`, `docs/README.md`, `index.txt`.
* **Fixed: `wav` 0.1.2: 64 bit float WAV files** were read as all zeros (`wav_decode`, the `bits == 64` branch was `v = 0.0`); now the IEEE 754 double (sign, 11 bit exponent, 52 bit fraction, denormals, 0 for inf/nan as for 32 bit) is read: 0.5, -0.25, 1.0 (was 0.0, 0.0, 0.0). Found by `wav_test` (3 `KNOWN BUG` checks, 134/137). `libs/wav.j`, `docs/wav.md`, `docs/README.md`, `index.txt`.
* **Tested (LB-2 batch 2 and 4):** `pool_test`, `timer_test` 40/40, `tasks_test` 34/34, `jobs_test` 22/22, `deflate_test` 70/70, `wav_test`, `png_test` 119/119; the data of the batch 4 comes from `tests/lb2_batch4_gen.py` (Python zlib, gzip, wave, struct, Pillow). No library changed by the tests alone.
* **Fixed: `draw2d` 0.1.2: `draw_gradient_h` / `draw_gradient_v` and `draw_polygon`.** (1) The last strip of a gradient is no longer 0.5 dot wider than its step: the gradient painted half a dot right of (below) its box (dot (5,1) of a box (1,0,4,2): 0xFF808010 -> untouched black) and a box 0.4 wide got coverage 0.9 (red 0x73 -> 0x33). (2) `draw_polygon`: the old code turned the far point of each triangle round the first point to make the triangles overlap, which also moved the outer edge: for the square (2,2)-(8,8) the right column read 198 170 170 113 198 (should be 255) and the dot (6,8) outside the square read 28. Now the fan is plain (no turn) and an opaque polygon covers each diagonal with a line 1.6 wide, cut short by 1.3 dots at both ends so that it stays inside: the dots of the square are 255 except the two corner dots on the diagonal (244), the dots outside are 0. Found by `draw2d_test` (5 `KNOWN BUG` cases); they are normal cases now plus 4 new ones, 92/92 -> 95/95. `libs/draw2d.j`, `docs/draw2d.md`, `docs/README.md`, `index.txt`.
* **Fixed: `softcanvas` 0.2.1: `save_ppm` of a picture wider than 4096** returned false but had already opened the file and written the header, so a file with only the header (`P6\n4097 1\n255\n`) was left; the width is now tested before the file is opened (`Fs::exists(path)` after the call: true -> false). Found by `softcanvas_test` (`KNOWN BUG save_ppm ...`); now a normal case, 98/98. `libs/softcanvas.j`, `docs/softcanvas.md`, `docs/README.md`, `index.txt`.
* **Fixed: `tilemap` 0.2.1: a tile above 65535** (`TileMap::set(l, x, y, 65536)`): the number is now cut to `tile & 65535` first (before it was cut only when stored), so `set(.., 65536)` into a chunk that does not exist is the empty tile 0 and makes no chunk (`used_chunks()` 1 -> 0), and `set(.., 65541)` over a 5 is not a change (was marked dirty). Found by `tilemap_test` (`KNOWN BUG 65536 ...`: got 1 want 0); now a normal case plus 2 new cases, 64/64 -> 66/66. `libs/tilemap.j`, `docs/tilemap.md`, `docs/README.md`, `index.txt`.
* **Fixed: `keymap` 0.1.1: the comma key** was lost by `text()` then `load()` (`text()` wrote `x = ,` and `load()` splits the list on commas, so the key was never bound again). The comma now has the key name `comma` (`KeyMap::code("comma")` = 44, `KeyMap::name_of(44)` = "comma", listed in the header). Found by `keymap_test` (got [] want [x]); the case is a normal case now, the save/load property covers 94 printable keys (was 93), 56/56 -> 59/59. `libs/keymap.j`, `docs/keymap.md`, `docs/README.md`, `index.txt`.
* **Fixed: `csvx` 0.1.1: `csv_write_line` of one empty field** (`String[] f = [""]`) returned `` (nothing), so the written line was a blank line that a reader sees as no row; it now returns `""` (two quote marks), as Python `csv` does, and `csv_parse_line("\"\"")` gives the one empty field back. Found by `csvx_test` (`write: <>`: got [] want [""]); the case is now a normal case and the round-trip property of 3620 cases now also takes the lone empty field (3620 -> 4000 cases, 37/37). `libs/csvx.j` first line, `docs/csvx.md`, `docs/README.md`, `index.txt` (`tools/add.sh csvx 0.1.1`).
* **Tested (LB-2 batch 8): four new test files, no library changed.** `tests/canvas_test.jex` `PASS 52/52` (plot/line/depth/text/frame worked by hand on a 10 x 6 grid, ball by shape and ramp order), `tests/canvas2d_test.jex` `PASS 42/42` (`Color::rgb`/`rgba` by hand, `canvas_text` through a recording `impl Canvas2d`: the glyphs I, L, T, H, '-', '.', space, x after each letter, a small letter = its capital, an unknown byte = '?'), `tests/softcanvas_test.jex` `FAILED 1 of 98` (blends, `rect` coverage 1/2 and 1/4, `tri` with 3 x 3 samples 1/9 and 8/9, `line` ends, `circle` coverage 0.9505, `image` 1:1 and 2x, `save_ppm` bytes; the case `KNOWN BUG save_ppm that returns false because of the width leaves no file behind` fails: `save_ppm` on a picture wider than 4096 writes the header, then returns false and leaves the file), `tests/draw2d_test.jex` `FAILED 5 of 92` (`draw_mix`, `draw_sides`, stroke, gradients, ellipse, ring, rrect, arc, bezier, polygon, radial gradient: three `KNOWN BUG` cases for `draw_gradient_h` (the last strip is 0.5 dot too wide: it paints 0.5 dot right of its box, a box 0.4 wide gets coverage 0.9 instead of 0.4) and two for `draw_polygon` (a square (2,2)-(8,8): the dots (7,7) 0xC8 and (7,5) 0xAA instead of 0xFF, and the dot (6,8) outside the square is lit 0x1C)). New file count: 49 -> 53 lines in `sh tools/run_tests.sh`.
* **Tested (LB-2 batch 3): four new test files and one fixture, no library changed.** `tests/tilemap_test.jex` `FAILED 1 of 64` (hand-worked chunk counts, bounds, dirty marks, fill, save text, and 3000 random sets against a flat array; the case `KNOWN BUG 65536 into an empty chunk ...` fails: `TileMap::set(0, x, y, 65536)` into a chunk that does not exist allocates the chunk (`used_chunks()` 0 -> 1) but stores `65536 & 65535 = 0`), `tests/savedata_test.jex` `PASS 62/62` (the escapes `\n` `\\` `\e`, `get_int` limits (18 digits), remove, parse edge lines, save/load through `$TMPDIR`, 500 round trips), `tests/sprite_test.jex` `PASS 56/56` (alpha blends worked by hand, clipping on all four sides, flip, part, scale, cut, 121 places against a plain loop; new fixture `tests/fixtures/rgba2x2.png` made by Python `zlib` + `struct`, command in the test head), `tests/spritebatch_test.jex` `PASS 51/51` (atlas packing row by row, layer order and clamping, `view` edges, flip, 40 rounds of 30 sprites against a plain painter). `sh tools/run_tests.sh`: 4 new lines.
* **Fixed (test, LB-1b): `tests/pe_test.jex` stands alone.** New fixture `tests/fixtures/hello42.exe` (1536 bytes, made by `python3 -I ~/fwork/simu86/tests/make_pe.py tests/fixtures/hello42.exe "hello from jex test\n" 42`, command in the head of the test); `main` opens it when there is no argument (an argument still wins); `pe_out.exe` goes to `$TMPDIR` (was the current folder); a missing fixture prints one line `FAIL fixture hello42.exe not found (make it with: ...)` and `FAILED 1 of 1` (was 6 lines); the last line is `FAILED k of n` (was `FAIL a/b`). Added 3 cases: truncated to 100 bytes is not ok, one changed byte of `PE\0\0` is not ok, the fixture's signature is at `e_lfanew`, and a re-parse of the good file after the bad ones. `pe_test`: `FAIL 2/8` (no argument) -> `PASS 12/12`.
* **Tested (LB-2 batch 1): four new test files, no library changed.** `tests/noise_test.jex` `PASS 27/27` (lattice, fade, at, at1, fbm against a Python reference; 5 property checks over 400 points), `tests/geom_test.jex` `PASS 79/79` (every public function of `Geom` with hand-worked cases, plus rect_hit against a brute-force walk over 1296 pairs and point_in_polygon over 441 points), `tests/csvx_test.jex` `FAILED 1 of 37` (36 cases from the Python `csv` module and a 3620-case write/parse round trip pass; the case `write: <> KNOWN BUG` fails: `csv_write_line([""])` gives `` (empty) where Python gives `""`), `tests/keymap_test.jex` `FAILED 1 of 56` (the case `KNOWN BUG a key that is the comma ...` fails: `text()` writes `x = ,` and `load()` loses the key). `sh tools/run_tests.sh`: 44 passed, 1 failed -> 46 passed, 3 failed (the two KNOWN BUG files and `pe_test`); 45 -> 49 lines.
* **Fixed (tests): `tests/csv_test.jex` line 2 `#import <csv>` -> `#import <csvx>`** (the library was renamed; build error "library not found 'csv'" -> `PASS 20/20`). **`tests/kvstore_test.jex` `main`: the folder is `Env::get("TMPDIR").or("/tmp") + "/kvstore_test_"`** instead of a fixed `/tmp/...` (`FAIL cannot make the temp folder` -> `PASS 40/40`). `sh tools/run_tests.sh`: 42 passed, 3 failed -> 44 passed, 1 failed (`pe_test`, sent to A).
* **Added: `tools/run_tests.sh`** (new, LB-1): builds every `tests/*_test.jex` into a folder under `$TMPDIR` and runs it (`timeout 10`; 60 for `websocket_test`), runs `tests/*_test.py` with `python3 -I` (the helpers `busy_demo` and `sfx_play` are built for them) and `tests/websocket_test.sh`; prints one line per test (`PASS name n/n`, `FAIL name (reason)`, `SKIP name (reason)`) and `tests: N passed, M failed, K skipped`; exit 1 when M > 0. A last line `n / n passed` or `n/n passed` counts as a pass only when both numbers are equal (`cli_test`, `drive_test`, `menu_test`, `viz_test`, `anim_test`, `animsfx_test`, `cgate_test` print that form). Today: 45 lines for 46 files (`websocket_test.jex` runs through its `.sh`), 42 passed, 3 failed (`csv_test`: library `csv` not found; `kvstore_test`: makes its folder under `/tmp`; `pe_test`: `FAIL 2/8`), 0 skipped; about 90 s. `tools/check.sh` now calls it after "the index is good" (exit 1 while a test fails). No library changed.
* **cgate 0.6.7: the radar and the spinner are off** (owner, 2026-12-22: "only the [ ] bar"): `Cgate::look("radar")` sets no scene (same as `none`), `Cgate::scene(on)` sets none, the spinner (`Anim::spinner("braille")`) in front of the file that is coming is gone from the lines of `Cgate::get_many` (two places); `docs/cgate.md`, `docs/anim.md`, `docs/README.md` say so. Tests: `cgate_test` 32 / 32, `anim_test` 203 / 203 (the library anim itself keeps its radar for airc, compass and busy).

## 2026-12-21 (o): web 0.1.4 and telegram 0.1.4 need jexcmp 1.2.49.10
* **Changed: `web` 0.1.4 no longer has its own `HttpResponse`**: the type is in `<net>` since jexcmp 1.2.49.10 (the same fields: `status`, `head`, `body`, `header(name)`; and `ok()` and `free(self)`); the header says so (`needs jexcmp 1.2.49.10 or newer`). **A program that uses `web` needs that compiler.** Tested with the released compiler: `t545_web_client` (web) and `t546_telegram` pass; `discord` uses `web` the same way (its tests t547 and t550 passed in the whole suite of the compiler).
* **Changed: `telegram` 0.1.4 takes the answer from a call** (`HttpResponse resp = rr.unwrap();`): a value that frees itself can only be moved out of a call or a local variable, not out of the name of a `switch`.

## 2026-12-21 (n): new libraries socwifi and socbt (the owner's names); the pages of docs/ are written again
* **Added: `socwifi` 0.1.0** (`libs/socwifi.j`, `tests/socwifi_test.jex` `PASS 35/35`, `examples/socwifi.jex`, `docs/socwifi.md`): the WiFi networks around: `Socwifi::scan()`, `count`, `ssid`, `bssid`, `dbm`, `mhz`, `channel` (the numbering of IEEE 802.11 for 2.4, 5 and 6 GHz), `security` (open / WEP / WPA / WPA2 / WPA3), `caps`, `strongest`, `ok`, `why`. Two ways, tried in this order: the app cmf (`Ex::ask1("wifi")`: lines `SSID|BSSID|dBm|MHz|SECURITY`) and `nmcli` (Linux). The reading of each answer is its own function (`parse_app`, `parse_nmcli`: the signal of nmcli is a percent, 0..100 % = -100..-50 dBm; its colons inside an address are written `\:`) so that the test uses fixed texts (a radio is not needed). When no way works, `ok()` is false and `why()` says what is needed (checked on this phone, outside cmf: "a WiFi scan needs the app cmf ... or nmcli ...; neither is here"). The code comes from the tool `airc` (`airc scan wifi`), which is to use the library later (not done yet).
* **Added: `socbt` 0.1.0** (`libs/socbt.j`, `tests/socbt_test.jex` `PASS 18/18`, `examples/socbt.jex`, `docs/socbt.md`): the Bluetooth devices around: `Socbt::scan()`, `count`, `name`, `address`, `dbm`, `state`, `strongest`, `ok`, `why`, and `Socbt::pair(address)` / `unpair(address)` (the app: `Ex::request(["btpair", address])`; Linux: `bluetoothctl pair|remove`). Ways: the app cmf (lines `NAME|ADDRESS|dBm|STATE`) and `bluetoothctl devices` on Linux (the devices that the system knows, with no strength). Tested with fixed texts, the same way.
* **Checked, not done:** neither library was tried with a real radio (this phone has no permission outside the app cmf and no nmcli / bluetoothctl): the reading of the answers is tested, the call of the app and of the programs is only built. Joining a network and the Bluetooth scan outside the app, and a board with a radio (ESP32), are not there yet (plan: docs/plan-libs-new.md of the project).
* **The structs are named by the rule** (`Socwifi`, `Socbt`: the CamelCase of the name of the library; `stylecheck` found `SocWifi` and `SocBt` that did not follow it).
* **Changed: the pages of `docs/` are written again by `tools/gendocs.py`** (49 pages and `docs/README.md`: 11 more pages were put back because the generator would have taken sections from them: `datetime`, `font`, `jpeg`, `qr`, `retrieve`, `wav`, `zipcore` (6 headings of the standard each), `csvx`, `phys2d`, `tilemap`, `softcanvas`): the version, the first line and the example output of each library are those of today (`ansi` 0.1.2, `utf8` 0.2.2 ...); the pages of 9 libraries are written by hand and **are not touched** (`anim`, `animsfx`, `busy`, `cgate`, `kvstore`, `menu`, `pe`, `test`, `viz`: `gendocs.py` would have overwritten them with less: their version lines are older than the code).

## 2026-12-21 (m): bigint 0.1.1 and its test
* **Added: `tests/bigint_test.jex`** (`PASS 183/183`): `parse` and `text` of 11 numbers (0, 1, 9 digits, a group boundary, 2^64, 10^40, 3^100, 2^200 + 12345), `digits`, `is_zero`, and for 30 pairs `add`, `mul`, `sub` (0 when the second is larger), `compare`; `div_small` with the rest for 5 divisors (1, 7, 10, 999999937, 10^9) and 3 big numbers; the expected values come from the whole numbers of Python. No wrong answer found.
* **Changed:** the header shows `using BigInt;` (the rule of the one calling form). Version 0.1.0 -> 0.1.1, checksum in `index.txt`; stylecheck: the libraries without the `using` line 39 -> 38.
* **Found, NOT fixed (the leak stays): `struct BigInt` has no `free(self)`** (`-Wstruct-no-free`). Adding it was tried and **reverted the same hour**: the methods take a second `BigInt` by value (`add(self, BigInt o)`), a struct with `free(self)` frees its copy when the function ends, and the copy shares the array with the caller's number (`panic: the dynamic array is null`, `-Wmoved`). The right change needs the second argument as a pointer (`BigInt^ o`) or a copy that copies the array: an API change; to be done with a new version of the library and its callers (listed in docs/plan-parts.md).

## 2026-12-21 (l): test for complex
* **Added: `tests/complex_test.jex`** (`PASS 77/77`): `add`, `sub`, `mul`, `div`, `abs`, `arg`, `conj`, `exp`, `powi(3)` for 5 pairs of complex numbers (including zero, a pure imaginary, and a number with itself) and `from_polar`; the expected values come from the complex numbers of Python and `cmath`, tolerance 1e-9 (relative for big values). No bug found. The header is still in the old module style (`#import <math> using math::complex;`, no version line).

## 2026-12-21 (k): utf8 0.2.2 and its test
* **Added: `tests/utf8_test.jex`** (`PASS 61/61`): `len`, `text_width` (the width by the Unicode data: marks 0, wide characters 2), `reverse`, `slice`, `at` (first and last character) for 9 texts (ASCII, Thai, Chinese, Latin-1, Greek, Cyrillic, an emoji of 4 bytes, empty, one letter), `upper` and `lower` of Latin-1, Greek and Cyrillic, and `encode` of 5 code points; the expected values come from Python (`len`, `ord`, `str.upper`, `unicodedata`), not from the library.
* **Fixed: `Utf8::lower` never lowered an ASCII capital** (`lower("Abc")` gave `Abc`): `upper` treated the characters under 128, `lower` copied them as they were. Now `lower` lowers them too. Version 0.2.1 -> 0.2.2, checksum in `index.txt`.

## 2026-12-21 (j): ansi 0.1.2 and its test
* **Added: `tests/ansi_test.jex`** (`PASS 20/20`): `reset`, 7 colours, `bold`, `dim`, `under`, `rgb`, `back`, `clear`, `move`, `hide_cursor`, `show_cursor` (the sequences of ECMA-48 / xterm, written by hand) and `bar` (37 of 100, empty, full). `yes` and `choose` read the keyboard and are not tested here.
* **Fixed: `Ansi::bar` did not keep the percent 3 wide**, as the example in the header shows (`]  37%`): it wrote `] 37%` and `] 0%`, so a bar moved by one or two characters when the number went from 9 to 10 or from 99 to 100. The percent is now padded to 3 (`]   0%`, `]  37%`, ` 100%`). Version 0.1.1 -> 0.1.2, checksum in `index.txt`; the lines of the output in `docs/ansi.md` are written again (not by `gendocs.py`, which rebuilds every page: the 5 lines `0%` .. `75%` by hand).

## 2026-12-21 (i): tests for ease and tween
* **Added: `tests/ease_test.jex`** (`PASS 112/112`): 12 curves (`linear`, `in_`/`out_`/`in_out_` of `quad`, `cubic`, `sine`, and `out_bounce`, `in_bounce`) at 9 values of t (0, 0.1, 0.25, 0.5, 0.75, 0.9, 1, and -1 and 2, which are cut to 0..1), plus `lerp`, `mix` and `clamp01`; the expected values are made by the formulas of easings.net in Python, not by the library. (`in_back`/`out_back` and the elastic curves are not tested: their constants differ between sources.)
* **Added: `tests/tween_test.jex`** (`PASS 14/14`): the start, half way, the end and `done`, staying at the end after more time, `restart`, another range, a falling range, and the curves 1, 2 and 3. Written by hand from the header. **Found (a note, not a bug):** the curves 1, 2 and 3 are cubic (`in_cubic`, `out_cubic`, `in_out_cubic`: 12.5, 87.5 and 50 half way); the header says only "slow start / slow end / both" — it should name the curves in its next version.

## 2026-12-21 (h): cgate 0.6.6
* **Fixed: `Cgate::release_hold` leaves the screen clean.** The process that keeps a picture turning (the radar of `cnf` while it works) always rests with the cursor at the top of its picture; when `release_hold` ends it, the last frame it drew stayed on the screen. Now `release_hold` writes `ESC[J` (clear from the cursor down) after it has ended the process. Version 0.6.5 -> 0.6.6, checksum in `index.txt`. Found with the simulated terminal test of `cnf update` (see the changelog of cnf).

## 2026-12-21 (g): tests for stats and ring; ring 0.1.2
* **Added: `tests/stats_test.jex`** (`PASS 37/37`): `sum`, `mean`, `min`, `max`, `variance`, `stddev`, `median` over 5 sets (odd and even sizes, one value, negative numbers, equal numbers) and the empty list; the expected values come from the `statistics` module of Python (`pvariance`, `pstdev`, `median`; the library divides by n), tolerance 1e-6.
* **Added: `tests/ring_test.jex`** (`PASS 14/14`): empty, `push`, `at(0)` oldest, `newest`, `full`, the oldest pushed out when full, more pushes, `clear` and push again; written by hand from the rules in the header.
* **Fixed: `ring` leaked its array** (`-Wstruct-no-free`): `struct Ring<T>` has `void free(self)`; version 0.1.1 -> 0.1.2, checksum in `index.txt`.
* **Found:** `stats` has a header in the old module style (`#import <math> using math::stats;`) and no version line; it is one of the 2 libraries that the `using` check skips.

## 2026-12-21 (f): tests for uuid and template; template 0.1.2
* **Added: `tests/uuid_test.jex`** (`PASS 14/14`): the shape of a version 4 id (36 characters, dashes at 8/13/18/23, the digit `4`, the variant 8/9/a/b), two ids differ, `from_seed` is repeatable and differs for another seed, `valid` accepts a known id and rejects an empty, a short and a non-hex text.
* **Added: `tests/template_test.jex`** (`PASS 9/9`): places, an unknown place stays, a doubled brace gives one, a place twice, `missing`, `set` again replaces; the texts are written by hand from the rules in the header (a template given in code writes its places as `{{name}}`).
* **Fixed: `template` leaked what it holds** (the warning `-Wstruct-no-free`): `struct Template` has `void free(self)` that frees `key` and `val`; version 0.1.1 -> 0.1.2, checksum in `index.txt`.

## 2026-12-21 (e): ini 0.1.2
* **Fixed: `ini` leaked what it holds** (the warning `-Wstruct-no-free` found in (d)): `struct Ini` has `void free(self)` that frees `sec`, `key` and `val`. The warning is gone; `tests/ini_test.jex` still `PASS 13/13`. Version 0.1.1 -> 0.1.2, checksum in `index.txt`.

## 2026-12-21 (d): tests for glob and ini
* **Added: `tests/glob_test.jex`** (`PASS 24/24`): 24 patterns against names (`*`, `?`, `[a-c]`, `[0-9]`, `*.tar.gz`, case, empty name); the expected values are made by `fnmatch.fnmatchcase` of Python, not by the library.
* **Added: `tests/ini_test.jex`** (`PASS 13/13`): parse of `[sections]`, a name before a section, notes `#` and `;`, `get` with a default, `get_int`, `get_bool`, `set` on an old and on a new section, and a round trip `parse(text())`; expected values written by hand from the rules in the header.
* **Found (not fixed):** building `ini` gives the warning `Ini holds a String or an array but has no free(self)` (`-Wstruct-no-free`): the library leaks what it holds; it needs `void free(self)` (next step, with its test).

## 2026-12-21 (c): drawing guide
* **Added: `docs/DRAWING.md`** ("Drawing in Jex"): the layers of the drawing libraries (canvas2d, softcanvas, glcanvas, popupcanvas, draw2d, font, sprite, spritebatch, ui, menu, screen, canvas, ansi, viz), a table "I want to ... use ...", and three rules. Says that `canvas` (characters) is not `canvas2d`. Linked from `README.md`.

## 2026-12-21 (b): 54 libraries show the short form `using Name;` in the header
* **Changed: the header of 54 libraries has a new line 2 `//   using Name;   // the short form ...`** (no code changed; each version goes up by one patch because the file changed, and its checksum in `index.txt`): anim 0.9.1, ansi 0.1.1, args 0.1.2, astar 0.2.1, busy 0.3.5, canvas 0.9.190, cgate 0.6.5, cli 0.2.1, console 0.1.1, cpuinfo 0.1.1, deflate 0.1.2, detect 0.1.1, dialog 0.1.1, discord 0.2.5, drive 0.1.1, ease 0.1.1, font 0.1.1, geom 0.1.1, glob 0.2.1, gpu 0.2.7, heap 0.1.1, html 0.1.1, ini 0.1.1, jobs 0.1.3, jpeg 0.1.1, lists 0.1.1, llama 0.2.3, menu 0.1.2, mlp 0.1.4, native 0.1.6, noise 0.1.1, npu 0.3.1, obstacle 0.1.1, png 0.1.3, pool 0.1.1, profile 0.2.3, qr 0.2.2, retrieve 0.2.1, ring 0.1.1, rng 0.1.1, semver 0.1.1, sprite 0.1.3, table 0.1.2, telegram 0.1.3, template 0.1.1, test 0.1.1, tween 0.1.1, ui 0.2.1, url 0.1.2, utf8 0.2.1, uuid 0.1.1, viz 0.1.2, wav 0.1.1, web 0.1.3.
* **Measured:** `stylecheck` libraries without the `using` line: 93 -> 39 (`python3 tools/stylecheck.py`); the baseline `tools/stylecheck-baseline.txt` regenerated (330 -> 277 lines); `tools/check.sh` good; `stylecheck --check` ok. A build of `#import <name>` for each of the 53 changed libraries: 36 build; 17 do not build in this plain test (console, discord, font, geom, gpu, heap, jobs, jpeg, llama, mlp, profile, qr, retrieve, rng, telegram, ui, wav: they need other imports or a target), and the 5 tried fail the same way on the version before this change (rng, wav, ui, console, jobs): not caused by it.
* **Left (39):** `screen`, `stats` (no version in line 1) and the 35 libraries that have no struct named like the library (animsfx, bigint, canvas2d, ... zipcore): they need a struct first, together with the new names (docs/plan-lib-names.md, waits for the owner).

## 2026-12-21: the one rule of calling a library; example 1.2.0, kdf 0.1.1
* **Changed: `docs/LIBRARY-STYLE.md` has a new section 0, "THE ONE RULE"** (owner: the way to call a library must be teachable and memorable, with the short `using` form to cut code): (1) `#import <name>`; (2) call `Name::function(...)` (the struct named like the library in CamelCase); (3) the short form `using Name;` and then `function(...)` without `Name::` (`using name;` does the same). When two libraries in `using` have the same function name the compiler stops and asks for `Module::name` (tested: `parse` of `semver` and `url`: "the name is in several modules that are in use (Semver and Url): write Module::name"). The header of every library must show these lines.
* **Changed: `tools/stylecheck.py` has a new check `no-using-line`**: the first 16 lines of the header must show `using Name;`. **94 libraries do not show it yet** (the debt, written to `tools/stylecheck-baseline.txt`; `--check` fails when a library gets a problem that is not in the baseline, so no library can get worse). `kdf` and `example` pass.
* **Fixed: the model library `example` taught the old way** (`example_greeting` prefixed functions, and `CONTRIBUTING.md` step 3 said "begin the names with the name of the library"). `libs/example.j` 1.2.0 is now the model of the rule: `struct Example` with `static greeting` and `static twice`, the header with the three lines, and the version 1 functions `example_greeting` and `example_twice` kept as aliases (an old program still builds). New `examples/example.jex` (the full and the short form) and `tests/example_test.jex` (`PASS 6/6`: the full form, the short form inside a function, and the old names). `CONTRIBUTING.md` step 3 states the one rule.
* **kdf 0.1.1:** the header shows `using Kdf;` (the file changed, so its version and its checksum in `index.txt`). No change of code; `tests/kdf_test.jex` still `PASS 11/11`.

## 2026-12-21: kdf 0.1.0 (new)
* **Added: the library `kdf`** (`libs/kdf.j`, a struct `Kdf` with static functions): **PBKDF2** (RFC 8018) with HMAC-SHA-256, -384 and -512: `Kdf::pbkdf2(alg, password, salt, iterations, dklen)` gives the key as a String of bytes, `Kdf::pbkdf2_hex(...)` the same as hex text. A wrong argument (alg that is not 256, 384 or 512; iterations < 1; a length < 1 or > 1,000,000) gives an empty String. It uses `Crypto::hmac` of the compiler (nothing is copied); the memory it takes is freed (the test run with `-d` reports no block never freed).
* **Added: `tests/kdf_test.jex`**: 11 checks (SHA-256 with 1, 2 and 4096 rounds, a key of 40 bytes from long inputs, a key of 64 bytes (two blocks), SHA-384, SHA-512 with 1 and 100 rounds and a key of 100 bytes (two blocks), and three wrong arguments); the expected keys are made by `hashlib.pbkdf2_hmac` of Python, not by the library; it prints `PASS 11/11`. **`examples/kdf.jex`** (a key from a password, checked against Python too).
* Not here (planned): scrypt and Argon2 (memory hard), HKDF is in `crypto` of the compiler already. `index.txt`: the line of `kdf`.

## 2026-12-15: busy 0.3.0, menu 0.1.1, anim 0.7.2
* **busy 0.3.0: `Busy::start_radar(label)`** (a PAGE: the radar sweeps over twelve lines with the label under it until `Busy::done()`; for the checks that wait for a server). **menu 0.1.1: the title, the help line and the typed words are cut to the width of the screen.** **anim 0.7.2: a blip may have a one-letter label drawn instead of the dot** (`"5 -2 g 3"`: the number of the network in a list).

## 2026-12-15: anim 0.7.1
* **Changed: the satellite sends messages that can be seen and the station receives them**: a packet is four letters wide with its bits inside (`▐01▌`), the station says `◂RX ✦` when one lands, and its answer (ACK `↑`) rises beside the beam.

## 2026-12-15: anim 0.7.0, cgate 0.5.1
* **Added: `Anim::satellite_ready`** (the page that prepares the satellite while a tool waits for a y: the panels unfold, the dish warms up and turns, the beam is laid dot by dot, then `READY: press y`). The satellite that sends is bigger (panels `══╪[◉]╪══`). **cgate 0.5.1: `Cgate::look(name)` takes any scene of the library anim by its name** (rocket, orbit, fireworks, ecg ...).

## 2026-12-15: anim 0.6.2
* **Changed: three scenes look better**: `ecg` is a real heartbeat (a bump, the spike, a dip, a round bump, joined by lines), `orbit` has dotted paths, a planet with a ring and moons with tails, `fireworks` has rockets with a trail and bursts of sixteen sparks that fall.

## 2026-12-15: exapi 0.1.3
* **Added: `Ex::wifi()`** (the WiFi networks around: the command `wifi` of the app cmf 0.1.185).

## 2026-12-15: anim 0.6.1
* **Changed: the satellite sends the data better**: a satellite with solar panels `═╪[◉]╪═` and signal arcs, a beam whose edges come together at the ground station, bits (01 / 10) that run down it (more of them when the download is fast), a dish and a flash `✦` when a packet lands.

## 2026-12-15: anim 0.6.0
* **Added: the scenes `ecg orbit starfield ripple helix rocket signal hourglass bounce fireworks battery` and `Anim::scene(name, ...)` / `Anim::scenes()`** (seventeen names with the ones before). Tests 139.

## 2026-12-15: anim 0.5.0, cgate 0.5.0
* **Added: the looks of a download: `Anim::satellite`, `Anim::stream` (and `Anim::wave`)** and **`Cgate::look(name)`** (satellite, wave, stream, radar, none) that draws the chosen one over the bars of `get_many`; the line of the total is cut to the screen.

## 2026-12-15: anim 0.4.2
* **Added: `Anim::scanup_fit`, `Anim::fit`, `Anim::letters`**: the picture of a scan with NO line wider than the screen (a wrapped line made the picture taller than the tool counted and the frames piled up on a phone). Tests 73.

## 2026-12-19: exapi 0.1.5
* **A request to the app watches the terminal too**: when the session dies (the terminal is closed) a program that waits for the app ends with "the terminal is gone" instead of hanging for ever (the read of the answer had no end; found with a pretend app that never answers and a program that ignores SIGHUP; the test fails on exapi 0.1.4).

## 2026-12-19: cgate 0.6.2
* **The trail of the sliding bar is `#`** (owner: "# that follows is better than grey"): five `#` behind `<>`, each in its own colour from bright cyan to purple (never grey); a finished file is a full green `[##########]`.

## 2026-12-19: cgate 0.6.1
* **The picture over the bars (the radar combo) asks the app cmf for no glow** while it is drawn (`Anim::glow_off`, back when it is gone).

## 2026-12-19: cgate 0.6.0
* **Changed: the bar of a download is a sliding marker `[   <>   ]`** (owner: plain, "a little depth"): `<>` goes to one end and back, a shaded trail (`▒` `░`, dim cyan) behind it on a screen with colour; the NUMBER (percent, size, speed, time left) says how far it is; a finished file is a full green bar. Without colour (a pipe, NO_COLOR) only `<>`. `Cgate::slide`, `Cgate::full`, `Cgate::bar_look`, `Cgate::vlen` and `Cgate::cut_visible` (a line with colour codes is measured and cut by the letters that are seen). The old `Cgate::bar` stays for tools that draw their own.

## 2026-12-19: index fixes
* **Fixed: `index.txt` said `ui 0.1.0` while the file is 0.2.0** (now 0.2.0), **and still listed `jai`, which was renamed `mlp`** (the file is gone: a `cnf install jai` could only fail). Found by `cnf-pkg/tools/check_consistency.py`.

## 2026-12-19: anim 0.9.0, busy 0.3.4
* **Added: `Anim::glow_off()` / `Anim::glow_on()`** for the app cmf: while a picture is drawn over itself (the radar, a loader) the glow on new letters made it hazy and white; the program says `OSC 7777;glow;off` at every frame (the app takes it back after 2.5 s) and `glow;on` when the picture is gone. Outside the app nothing is written. busy 0.3.4 says it for its radar page.

## 2026-12-19: cgate 0.5.2
* **Changed: a spinner turns in front of the file that is coming** (the bars of `Cgate::get_many` and `Cgate::get` on a screen). The picture over the bars is `none` by default in the tools (the satellite is not the default of a download any more; it is still there: `Cgate::look("satellite")`).

## 2026-12-19: exapi 0.1.4, animsfx 0.4.0
* **animsfx 0.4.0: a sound is heard outside the app cmf too** (Termux and other terminals): the first player found in PATH plays the WAV in a process of its own (paplay, aplay, afplay, play, mpv, ffplay, termux-media-player); with none, the bell. `Sfx::real()` says whether a sound can really be heard. **exapi 0.1.4: the hints say `cnf`** (they said the old name `ex`). A tool must not keep its own copy of exapi.j: it clashes with the library (exai, alarm, jvp4 had one).

## 2026-12-19: anim 0.8.3, busy 0.3.3
* **Fixed: three scenes were wider than the width asked on a narrow screen** (radar fixed at 23, stream at 34, battery at 18: a line that is wider than the screen wraps and the frames pile up). Now every scene of the library is checked at the widths 12 to 40 (a test for each scene). **busy: the label of the spinner is cut to the screen.**

## 2026-12-15: anim 0.8.2
* **Fixed: the radar of the scan picture is never wider than the screen.** Zoomed in a long way the screen has 10 to 14 columns; the radar of 23 columns wrapped, the page grew, the next frame wrote over the wrong lines and the status was left as "ugr". The radar narrows to the screen (an empty block of the same height when even that is too narrow). 40 checks for screens of 10 to 29 columns.

## 2026-12-15: anim 0.8.1
* **Fixed: the status of the picture of a scan was cut at half of the screen** (`cnf upgrade` showed "urg", "turn slowly: dots go to the signal" showed "turn slow"; on a wider screen, or zoomed out, more of it came back). The status now takes the width it needs and the bar gets what is left. Found from the two pictures of the owner (cmf1.jpg, cmf2.jpg).

## 2026-12-15: anim 0.8.0, busy 0.3.2
* **Added: the speed of the animations is a setting** (`Anim::speed()` reads the environment `ANIM_SPEED`, in percent: 25 to 400, 100 is normal; the app cmf gives it from `cmf set speed N`). The radar turns by it, and `Anim::turn_ms()` is the time of one turn (the radar tick of busy follows it).

## 2026-12-15: animsfx 0.3.1
* **Changed: `radar_tick` is twice as loud.** The volume of all the sounds of the tools is set in the app: `cmf set sound 0..100`.

## 2026-12-15: popupcanvas 0.1.4, websocket 0.3.0
* **Fixed: the checksums of popupcanvas and websocket in index.txt did not match the files** (the same cause as gamelib: the rename changed the files); `tools/check.sh` now says the index is good.

## 2026-12-15: gamelib 0.3.7
* **Fixed: the checksum of gamelib in index.txt did not match the file** (the rename exshell to cmf changed the file and the line stayed); the version is 0.3.7 so that the new checksum is a new version.

## 2026-12-15: animsfx 0.3.0, busy 0.3.1
* **Added: the sound `radar_tick`** (one quiet blip each turn of the sweep, for a radar page that stays up); **busy 0.3.1** plays it in the radar page of `Busy::start_radar`.

## 2026-12-15: animsfx 0.2.0
* **Changed: `radar_ping` is richer** (a ringing body tone, an octave below, a bright overtone, a click at the start and three echoes; 1.5 s). Only this library changes: the app is not updated for a new sound.

## 2026-12-15: cgate 0.4.1, animsfx 0.1.1
* **Fixed (cgate 0.4.1): the leftover lines of a block of four lines** (after the block became a single line at the end of a download the old lines stayed under it and were overwritten by the next text); every frame ends with a clear of what is below. **animsfx 0.1.1: `radar_ping` is a real ping** (a bright tone with an overtone, 420 ms ring, and two echoes that come back weaker and lower; 1 s).

## 2026-12-15: anim 0.4.1
* **Added: the blip colours `r` (red: stuck, obsolete or with a bug) and `w` (white: normal)**; g green is new, y yellow an older version to update, n grey absent.

## 2026-12-15: anim 0.4.0, cgate 0.4.0
* **Added to anim: `download_block`, `multi`, `audio`, `data`, `wave`, `size`** (the looks of the owner list: Download Progress, Multi process, Audio Processing, Data Processing, Wave Loading). Tests 68. **cgate 0.4.0: the block of four lines** (File / bar / Downloaded / Speed) for one or two downloads, a line for each file for more (`Cgate::style(1)`: always lines).

## 2026-12-15: animsfx 0.1.0
* **Added: `animsfx`** (the sounds of the animations, made in code: radar_ping radar_sweep sonar_ping scanner_sweep target_lock target_acquired target_lost proximity_alert biometric_scan signal_detected; `Sfx::wav / file / play / found`). Tests 45, `docs/animsfx.md`, `lessons/animsfx.md`, `examples/animsfx_demo.jex`.

## 2026-12-15: discord 0.2.4
* **Fixed: `discord` did not compile with the compiler 1.2.49.5** (`g.ws = w` moved a WebSocket out of a `switch`; it is `r.take()` now). The other libraries were compiled one by one with the current compiler: all pass (console, os, heap, glapp need a `#target` / their own functions: they are for the machine without an OS and the game, not for a stub).

## 2026-12-15: cgate 0.3.0, anim 0.3.1
* **Added: the scene "combo"** (`Cgate::scene(true)`: the radar over the bars of `get_many`) and `Anim::dot(name, colour)` (where a dot goes); the four names (radar, bars, spin, combo) are in `docs/anim.md`.

## 2026-12-15: anim 0.3.0, cgate 0.2.2
* **Added: `Anim::scanup` and `Anim::scanup_lines`** (the animation named scanup: the radar, a status line and the log under it; for looking at things before doing something to them). **cgate 0.2.2: the lines of `get_many` fit a narrow screen** (they wrapped on a phone).

## 2026-12-15: busy 0.2.0
* **Changed: `busy` 0.2.0: a helper draws, the program is not split** (0.1.0 split the program in two and could be used once; now `Busy::start` / `Busy::done` can be used again and again, and a program that ends without `done` leaves nothing behind). The test draws twice and checks that.

## 2026-12-15: busy 0.1.0
* **Added: `busy`** (a spinner for a wait: `Busy::start(label)` / `Busy::done()`; the program splits in two on a terminal: one works, one draws; the same exit status; nothing on a pipe or with NO_COLOR). `tests/busy_test.py` (pty), `examples/busy_demo.jex`, `docs/busy.md`.

## 2026-12-15: anim 0.2.0
* **Added: `Anim::radar_color`** (the radar in ANSI colour: the trail of the sweep in greens, the rings dim grey, the blips as green dots that flash bright when the sweep passes; a blip may have a colour word: `5 -2 y` yellow, `n` grey) and **the blips are drawn** (`radar` ignored them before); `Anim::sin1000`, `Anim::cos1000`. Tests 49.

## 2026-12-15: anim 0.1.1, viz 0.1.0, menu 0.1.0
* **Added: `viz`** (spark, gauge, level, columns), **`menu`** (choose, palette, settings; docs/menu.md, lessons/menu.md), **`anim`** spinners circle and moon (12 styles), docs for anim and viz.

## 2026-12-14: cgate 0.2.0 (the index still says 0.1.0 on GitHub until pushed)
* **Added (cgate 0.2.0):** `Cgate::get_many` (parallel downloads with the bars of a terminal), `Cgate::check_many` (HEAD requests at once), `bar`, `size_text`, `speed_text`, `eta_text`, `head`; 22 tests.

## 2026-12-14: cgate 0.1.0
* **Added (cgate):** libcgate (`#import <cgate>`): `Cgate::get`, `text`, `fresh`, `raw`, `name_of`; mirrors with the last good one first; a cached index fetched only when old. Test `tests/cgate_test.jex`, docs/cgate.md.

## 2026-12-08 (not released): html 0.1.0
* **Added (html):** `Html::parse` reads an HTML subset into a tree (the first stage of the mipo engine); forgiving about broken markup; functions take a pointer (`Html::attr(@d, n, "href")`), the struct has `free(self)` and is clean under `-d`. Tests: 37 cases, a random-input run, nesting of 100000, 20000 paragraphs (0.12 s).

## 2026-12-08 (not released): cpuinfo 0.1.0, detect 0.1.0, obstacle 0.1.0
* **Added (cpuinfo):** `Cpuinfo::read()` / `parse(text)`: architecture, vendor, model, processors, features, ARM core numbers and `Cpuinfo::arm_name` (Cortex-A53 .. X2; the codes are those of the Linux file `cputype.h`). Tested on x86-64 (WSL) and on an ARM64 phone (Cortex-A55 read from the real file).
* **Added (detect):** `Detect::motion`, `Detect::blob`, `Detect::edges` on plain pixel arrays; speed not measured, no real camera picture tried.
* **Added (obstacle):** `Obstacle` (median of the last readings, hysteresis, bad readings counted), `us_to_cm`, `steer`; the median makes the answer lag by design; not tried on hardware.

## 2026-12-08 (not released): csv 0.1.0, semver 0.1.0, five examples
* **Added (examples):** `examples/tilemap.jex`, `phys2d.jex`, `retrieve.jex`, `qr.jex`, `pool.jex` (written on an x86-64 PC, run on ARM64 with the same output; the QR code was not scanned).
* **Added (csv):** `csv_parse(text)` (many lines, quoted fields with commas, doubled quotes and new lines, `\r\n`), `csv_parse_line`, `csv_write_line`. The standard library has `Csv::split_line` / `join_line` for one line; this library adds the many-lines reader. Written by a contributor (on an x86-64 PC) and read and run by the maintainers; tests in `tests/csv_test.jex` (20 cases).
* **Added (semver):** `Semver::parse`, `Semver::compare`, `Semver::text` by the rules of semantic versioning 2.0.0; tests in `tests/semver_test.jex` (27 cases).

## 2026-12-08: os 0.2.0, popupcanvas 0.1.4
* **Added (os):** `Console::get()`: the next byte from the input line of a `#target` machine (it waits; -1 when the target has no `input` line). Needs `input ADDRESS;` in the `#target` block and a compiler that defines `TARGET_INPUT` (the next jexcmp after 1.2.46). Test t723 in the compiler repository, `examples/get.jex` in simu86.
* **Added (popupcanvas):** `win.set_back(n)` and `e.is_back()`: a program with a menu of its own tells the app how many steps back it has; while it is above 0 the back key of the phone reaches the program as an event instead of folding the window (exshell 0.1.157.167 or newer).

## 2026-12-06: popupcanvas 0.1.3
* **Added:** an event of kind 7: another message of the app (`e.msg`, `e.is_message()`), for example the reply to a question the program asked (used by the window of the song in jvp4).

## 2026-12-06: utf8 0.2.0
* **Added:** `Utf8::count`, `Utf8::chars`, `Utf8::text_at`, `Utf8::cols` (option ก of the language: a String stays UTF-8 bytes, the helpers read characters). Test t711 in the compiler repository.

## 2026-12-06: qr 0.2.0
* **Added:** `Qr::make(text, level)`, `Qr::dark(x, y)`, `Qr::mask()`: makes a QR code (versions 1 to 40, numeric / alphanumeric / bytes, the four strengths, the mask with the lowest penalty). The dots are those of the python module `qrcode`.

## 2026-12-02: gamelib 0.3.4
* **Changed:** in exshell a game opens in the screen window by itself and leaves the terminal as it is; `-popup` is not needed (still taken). `GAMEJ_TERM=1` draws in the terminal.

## 2026-12-01: exapi 0.2.0
* **Added:** `Ex::popup(command)`: a new session in a floating window (exshell 0.1.113 or newer).

## 2026-12-01: gamelib 0.3.3
* **Fixed:** with `-popup` the terminal behind the screen window went black: it is left as it is now.

## 2026-12-01: gamelib 0.3.2
* **Added:** `./game -popup` in exshell (app 0.1.112 or newer): the picture goes to the screen window over the terminal.
* **Fixed:** `#import <gamelib>` alone did not compile (it now imports what it uses).

## 2026-12-01: one import is enough
* **Fixed:** `#import <png>` (and sprite, spritebatch, phys2d, draw2d, glcanvas, compute, canvas, quat, jobs, tasks) did not compile alone: the library did not import what it uses. `jex install NAME` now also fetches what it needs.

## 2026-12-01: documents and names
* **Docs:** every library page now has: how to install it (`jex install NAME`, `jex list`, `jex remove NAME`), what it needs, a guide where one is written, a runnable example with what it prints (25 new examples), and the types, fields, methods and functions.
* **Changed:** the commands in all documents are `jex ...` (libraries) and `ex ...` (tools); the compiler is `jexcmp`; the examples are `.jex` files.
* Library headers name `jexcmp` (new patch versions of the libraries that changed).

## vulkan 0.3.3
* The message when the Vulkan driver cannot be loaded names the compiler `jexcmp`.

## 2026-12-01: six general libraries; astar and glob faster
* **Added:** `lists` (sum, find, reverse, shuffle, unique, search, join), `ini` (settings files), `template` (fill `{name}` places), `bigint` (whole numbers of any length), `ring` (the newest N things), `uuid` (version 4), all 0.1.0. Test t684 of the compiler.
* **Faster:** `astar` 0.2.0 keeps the waiting places in a binary heap (five ways across a 200 x 200 map: 219 ms -> 16 ms, the same ways); `glob` 0.2.0 walks the name once instead of calling itself (a pattern with six `*` against a 41-character name: 52 ms -> under 1 ms).

## 2026-12-01: fourteen small libraries (0.1.0)
* **Added:** `ease` (easing curves), `astar` (shortest way on a grid), `url` (parse and escape addresses), `args` (command line of a tool), `timer` (Stopwatch, Countdown, Every), `table` (tidy columns), `digest` (MD5, SHA-1), `noise` (value noise, fbm), `glob` (shell patterns). And for games: `savedata`, `keymap`, `tween`, `dialog`, `ansi`. See docs/utility-libs.md. Tested by t681 of the compiler.
* Found while writing `digest`: a compiler bug in the peephole (a repeated load `[xB, xI, lsl #3]` was dropped although the index register was changed in between): fixed in Jexcmp 1.2.41.9 (t680). `digest` needs 1.2.41.9 or newer; it is in the index since that release (2026-12-01).

## 2026-11-30: gamelib
* **Changed:** the engine `<gamej>` is now `<gamelib>` (0.3.0, the same code): the name says what it is. `<gamej>` stays as a thin library that imports `<gamelib>`, so old projects still build.

## npu 0.3.0 and native 0.1.2 (2026-11-30)
* **Added:** `<npu>`: a convolution (`NpuConv2d`) and a whole network as one model on the NPU (`NpuNet`: convolution, one filter per channel, the largest of 2 x 2, twice as large, adding, relu, sigmoid).
* **Fixed:** `<native>` works on its own (`#import <native>`); the manual keeps handles in `i64` (an `int` cuts them).

## Libraries brought up to Jexcmp 1.2.41 (2026-11-27)
* **Added:** `console` `draw2d` `geom` `heap` `os` `pool` `rng` `utf8` 0.1.0 and `softcanvas` 0.1.0 in the index.
* **Changed:** `profile` 0.2.0 (a start and a stop cost much less).
* **Fixed:** `str(x)`, which stops working in jcmp 1.2.42, is written `stg(x)`: discord 0.2.2, gamej 0.2.4, gguf 0.2.2, gpu 0.2.2, llama 0.2.2, mlp 0.1.2, neuron 0.7.3, opengl3 0.3.1, shaders 0.1.1, telegram 0.1.1, tilemap 0.1.1, vulkan 0.3.2, web 0.1.2; `qr` 0.1.1 did not compile (it used `alloc`).

## exapi 0.1.0 (2026-11-27)
* **Added:** `<exapi>`: ask the app exshell (0.1.89 or newer) from a program: `Ex::notify`, clipboard, open and share files, pick, sound, battery, torch, vibrate, sessions, settings, `Ex::system`, `Ex::send("tool args")`.
* **Fixed:** none.

## ui 0.1.0 (2026-11-04)
* **Added:** `<ui>`: the parts of the screens of an app, in immediate mode, over `<canvas2d>`: `title`, `label`, `button`, `toggle`, `slider`, `cols(n)` / `end_cols`, `spacer`, and a theme (`u.th`). A tap clicks a button when the finger goes down and up inside its box. Text is the 3 x 5 font of `canvas_text` for now (capitals, digits, signs).
* **Fixed:** none.

## npu 0.1.0, glapp 0.2.0 (2026-11-03)
* **Added:** `<npu>`: a layer with fixed weights on the NPU of the phone through NNAPI (`NpuLinear`, `Npu::available`). `<glapp>` 0.2.0: text input for apps of pages: `glapp_on_key(f)` gets every typed character (8 delete, 10 enter) from the soft or a hardware keyboard, `glapp_keyboard(true)` shows the soft keyboard (makej 0.11.0 has the Java side).
* **Fixed:** none.

## mlp 0.1.0, vulkan 0.3.0 (2026-10-30)
* **Added:** `<mlp>`: a network in a few lines on top of `neuron` (`Mlp::make(sizes, activation, seed)`, `fit` for numbers, `fit_classes` for classes, `predict`, `accuracy`, `loss_on`, `save` / `load`; fields `batch`, `decay`, `clip`, `every`, `cosine`). `<vulkan>` 0.3.0: a logical device and queue, buffers shared by the CPU and the GPU, a compute pipeline from SPIR-V words, `VkShaders::vector_add()`, the names of the `VkResult`s.
* **Fixed:** none.

## retrieve 0.1.0 (2026-10-30)
* **Added:** `<retrieve>`: BM25 search over passages of text (`add`, `build`, `search`), English and Thai (pairs of characters for text without spaces). The tool `ask` is built on it.
* **Fixed:** none.

## neurongpu 0.1.0, neuron 0.7.1 (2026-10-30)
* **Added:** `<neurongpu>`: `NeuronGpu::enable(min_work)` sends the products of `Tensor32.matmul` (so `Graph.matmul`, `Linear`, `Gpt`) with `m * k * n >= min_work` to the GPU (a compute shader, any shape); without a GPU it returns false and nothing changes. On a Kirin 990 it is 1.5 times faster at 256 x 256 and 2.4 times at 512 x 512; below 128 the CPU is as fast or faster. `neuron` has the hook for it (`nt_gpu_fn`).
* **Fixed:** none.

## simd 0.10.0, gguf 0.2.0, llama 0.2.0 (2026-10-30)
* **Added:** `i8x16` (sixteen `i8` lanes in one register) with `a.dot(b)`: four sums of four products in one instruction (`sdot`), used by `llama` and `neuron`. `gguf` keeps Q8_0 / Q4_0 weights as int8 plus scales (`QMat`, `load_mat`); `llama` multiplies them with `i8x16.dot` and precomputes the RoPE tables: a 15M q4 model runs at about 120 tokens per second (82 before) in 55 MB.
* **Fixed:** none.

## neuron 0.7.0 (2026-10-30)
* **Added:** `Gpt`, a GPT you train on the phone (`Gpt::make`, `step` on a batch, `loss_on`, `write`, `save`/`load`, byte level) with `examples/train_gpt.jk`; the tool `neuron gpt train` is built on it (part of `neuron`). `Graph.acc_add` / `acc_apply` (gradients of a batch), `Tensor32.matmul` 3-4 times faster for small tables (NEON, no packing), fast `exp` / `tanh` (about 15 multiplications instead of 100 ns), attention with NEON kernels (7 ms to 3 ms for a layer of 64 x 64).
* **Fixed:** none.

## neuron 0.6.0 (2026-10-30)
* **Added:** `Graph.conv2d` (window, stride, padding, channels) and `Graph.maxpool`, with gradients checked numerically; a conv network learns to tell three kinds of pictures apart.
* **Fixed:** none.

## llama 0.1.1 (2026-10-30)
* **Added:** the matrix-vector product uses NEON (four numbers at a time, two sums): `stories15M-q4_0` goes from 11 to 82 tokens per second on a Kirin 990 with the same text.
* **Fixed:** none.

## llama 0.1.0 (2026-10-30)
* **Added:** `llama`: runs Llama-style GGUF models: forward pass (RMS norm, RoPE, grouped-query attention, SwiGLU, KV cache), a SentencePiece tokenizer, greedy / temperature / top-k / top-p sampling. `stories15M-q4_0` writes coherent stories at about 11 tokens per second on a phone.
* **Fixed:** none.

## gguf 0.1.0 (2026-10-30)
* **Added:** `gguf`: reads GGUF model files: metadata, the vocabulary, merges and token scores, the list of tensors, and F32 / F16 / BF16 / Q8_0 / Q4_0 tensors as float32 `Tensor32`. First step of running real models on the phone.
* **Fixed:** none.

## neuron 0.5.0 (2026-10-29)
* **Added:** layers for text on the `Graph`: `embed`, `gelu`, `silu`, `layer_norm`, `rms_norm`, causal multi-head `attention` (all with gradients checked numerically); `examples/nano_gpt.jk`, a one-block GPT that trains on a phone in seconds and writes text.
* **Fixed:** none.

## neuron 0.4.0 (2026-10-29)
* **Added:** the training kit: `Graph.linear` / `apply` (a layer), `adamw(lr, decay)`, `clip(max_norm)`, `save(path)` / `load(path)` of the parameters, `Tensor32.gather(idx)` (a mini-batch), `shuffled(n, seed)`, `Sched::cosine` (warm-up and cosine fall). Tested on a two-rings problem; save/load restores the same answers.
* **Fixed:** none.

## neuron 0.3.0 (2026-10-29)
* **Added:** `Tensor32` (float32, up to 4 dimensions, fast threaded matmul: 3.2 GFLOPS at 128, 5.2 at 256) and `Graph` (autograd with a tape: matmul, add with bias, mul, relu, tanh, sigmoid, mse, softmax_ce, backward, sgd). Gradients checked against numeric differences; XOR and a 3-class problem train.
* **Fixed:** none.

## discord 0.2.0 and websocket 0.2.0 (2026-10-29)
* **Added:** `discord`: the live Gateway: `Gw::connect(token, Gw::intents())`, `gw.next(wait_ms)` gives events as they happen (READY, MESSAGE_CREATE with channel/author/bot flag/text, any other event with its JSON, CLOSED, RECONNECT, INVALID_SESSION); the identify and the heartbeats are done by `next`. `websocket`: `ws.recv_wait(ms)` (waits at most ms, kind 0 when nothing came) and `ws.fd()`. Tested against a pretend Gateway.
* **Fixed:** none.

## websocket 0.1.0 (2026-10-29)
* **Added:** `websocket`: a WebSocket client over ws and wss: handshake, masked text and binary frames of any size, ping answered, fragments joined, close frame. Tested against a pretend server.
* **Fixed:** none.

## discord 0.1.0 (2026-10-29)
* **Added:** `discord`: a bot of Discord over REST: `send(channel, text)`, `messages(channel, after, limit)` (oldest first, the id of the newest as `last`, the bot flag); Discord's own words in the errors. The live Gateway (WebSocket) comes later. Tested against a pretend server.
* **Fixed:** none.

## web 0.1.0 and telegram 0.1.0 (2026-10-29)
* **Added:** `web`: an HTTP client for APIs (any method, headers, body, status, redirects, chunked answers, https). `telegram`: a bot of Telegram (me, poll with offsets and long polling, send with the right JSON escapes; errors carry the words of Telegram). Tested against a pretend server. Example `examples/telegram_echo.jk`.
* **Fixed:** none.

## neuron 0.2.0 (2026-10-29)
* **Added:** `Tensor.matmul_fast(o)`: the product of two big tables 5-7 times faster than `matmul` (float32 inside, NEON dot products, 4 threads; 128x128: 2.5 GFLOPS, 256x256: 4.7 GFLOPS on a Kirin 990, `matmul`: 0.5). Small tables use the plain loop. `Dense` (the layers of `Network`) uses it, so networks with big layers train faster.
* **Needs:** the library `simd` now (`jc lib install simd`); `cpu` comes with the compiler. **Fixed:** none.

## gamej 0.2.1 (2026-10-23)
* **Added (permissions):** `Game::allowed("audio")` says whether the program has a permission when `jc` started it (`JC_PERMS`, names with commas; a program started another way has all of them). `game.sound(...)` makes no sound and says so on the error output when the program has no `audio`. The other libraries do not check permissions yet.

## 2026-10-23
* **gpu 0.1.1:** the files of a game are found through `JC_ASSETS` (the new name; `JEC_ASSETS` of the old `.jec` packages is still read). **Fixed:** the checksum of `gpu` in `index.txt` did not match the file, so `jget -li install gpu` would have been refused; it matches now (`tools/check.sh` says OK).
* Documents: `docs/NAME.md` for every library (each function with a short text and a running example), `examples/*.jk`, `tools/gendocs.py`.
* **New in the index since 1.2.0.0 of the compiler:** `native` (call the libraries of the system: dlopen/dlsym from memory), `opengl3` (OpenGL ES 2.0/3.1 with compute shaders), `vulkan` (Vulkan 1.1: device info), `gpu` (the graphics chip through the Jaric app), `gamej` (Jaric Engine), `deflate` (gzip, CRC-32, zip), `neuron` (Tensor, Dense, Network; `.jw` text files). They need `jcmp -dyn` where they call the system (native, opengl3, vulkan).
* Not here: the *program* `neuron` (train and run language models, the assistant `xr`) is a tool of Jcmp-Tools: `jget tool neuron`. This repository has the *library* `<neuron>` for your own J2K programs.

## 0.1.1
* Added `Viz::spark_to(series, width, top)` and `Viz::columns_to(series, h, least)`: a chart with a fixed ceiling, so that a steady value stays steady (used by task).
