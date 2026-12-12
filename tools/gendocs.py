#!/usr/bin/env python3
"""gendocs.py: writes docs/NAME.md for every library of libs/ from its header comment, its functions and examples/NAME.jex (+ the output of the example).
Run it from the root of the repository:  python3 tools/gendocs.py  [--jcmp path-to-jcmp]"""
import os, re, subprocess, sys
jcmp = sys.argv[sys.argv.index("--jcmp") + 1] if "--jcmp" in sys.argv else "jexcmp"
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
libs = os.path.join(root, "libs")
env = dict(os.environ, J2K_PATH=libs)
TMP = os.environ.get("TMPDIR", "/tmp")
DYN = {"native", "opengl3", "vulkan"}
ABOUT = {
 "cli": ("which word was meant when a command line has a wrong word", "The wrong-word part of the command line standard: `Cli::cost` and `Cli::nearest` find the word that was meant (at most 2 letters away), `Cli::wrong` prints the message of one level (command, subcommand, flag, value) with the marks under the word, the near word and the valid ones, and returns the exit code 2."),
 "simd": ("vectors of 2 or 4 numbers in one register (NEON)", "Several numbers are worked on by one instruction. The lanes are named x y z w."),
 "csv": ("comma-separated text: read and write", "`csv_parse` reads a whole text into rows of fields (quoted fields may hold commas, doubled quotes and new lines), `csv_parse_line` one line, `csv_write_line` writes a line back, quoting a field only when it needs it. The standard library has `Csv` for one line; this one also reads many lines."),
 "semver": ("version numbers such as 1.2.3-beta.1", "Reads, compares and writes version numbers by the rules of semantic versioning 2.0.0 (the order of pre-release parts included); a bad text gives `ok = false`."),
 "datetime": ("ISO 8601 dates with fixed UTC offsets", "Parses, formats, and calculates dates with a fixed offset from UTC using the standard Date calendar. No time-zone database or daylight-saving rules."),
 "cpuinfo": ("what CPU the program runs on", "Reads `/proc/cpuinfo` (Linux, WSL, Android) into a struct: the architecture, the vendor, the model, the number of processors, the features, and for ARM the core numbers with a name for the common cores. `Cpuinfo::parse(text)` works on any text, so it can be tested anywhere."),
 "detect": ("motion, a colour and edges in a picture of plain pixels", "Works on pictures as `i64[]` of `0xRRGGBB` values: what changed between two pictures, where a colour is (count, box, centre) and the Sobel strength of the edges. No camera is needed: any picture a program has can be looked at."),
 "obstacle": ("go, slow or stop from distance readings (a robot car, no hardware)", "Turns distance readings into a decision: the median of the last few readings, with a hysteresis so the answer does not flicker, bad readings ignored and counted, the echo time of an HC-SR04 to centimetres, and the freer side to steer to."),
 "html": ("an HTML subset read into a tree (the first stage of the mipo engine)", "Reads a page into a tree of nodes (document, element, text, comment) with the attributes, forgiving about broken markup: unclosed paragraphs and list items are closed by the next one, a stray end tag is ignored, nothing crashes on any input, and a nesting limit of 256 is reported in `too_deep`. A subset, not the HTML standard: no implied html/head/body, only a few entities."),
 "quat": ("rotations in 3D (quaternions)", "A quaternion turns a vector about an axis without the problems of angles."),
 "complex": ("complex numbers", "A number `re + im i` with the operators `+ - * /` and `abs`."),
 "stats": ("numbers about a list of numbers", "Sum, mean, minimum, maximum, variance, deviation and median of a `double[]`."),
 "canvas": ("drawing with characters, with a depth buffer", "A grid of characters; the nearest thing drawn in a place wins."),
 "screen": ("a picture of colour dots in the terminal", "Two dots share one character cell (half blocks), 24-bit colour."),
 "xtorch": ("tensors and small neural networks that train on the phone", "A `Tensor` is a table of numbers; a `Network` is layers of neurons that learn with `fit`, answer with `predict` and keep their weights in a `.jw` text file."),
 "deflate": ("CRC-32, DEFLATE and gzip", "Compress and decompress data in memory, make and open `.gz` data."),
 "gamej": ("Jaric Engine: a small game engine", "The loop, input, time, 2D drawing, text, pictures made of letters, collision, sound and touch; in a terminal or on a surface in the Jaric app."),
 "gpu": ("the graphics chip through the Jaric app", "Commands for triangles, rectangles, lines, textures and tints are sent in one batch per picture; the app draws them with OpenGL ES."),
 "native": ("call the libraries of the system", "`dlopen`, `dlsym` and calls of C functions from J2K; the program must be built with `jexcmp -dyn`."),
 "opengl3": ("OpenGL ES 3.1 / 2.0 on the real driver", "Off-screen drawing with shaders (GLSL), triangles, reading pixels and compute shaders on the graphics chip; build with `jexcmp -dyn`."),
 "vulkan": ("Vulkan on the real driver (first step)", "An instance and the first chip: name, version, memory and queues; the rest of Vulkan is built with `native`; build with `jexcmp -dyn`."),
 "popupcanvas": ("the screen window of exshell as a canvas", "Draw with any code written for `<canvas2d>` and `<draw2d>` (rectangles, lines, circles, ellipses, text, pictures) into a window of the app; `present()` shows the picture, `poll()` brings the touches and the keys. The drawing is done by `<softcanvas>`; this library only opens the window, sends the picture and reads what the person does."),
}

D = {
 # datetime
 "Dt.parse": "parse a strict ISO 8601 timestamp with Z or a fixed numeric offset",
 "Dt.from_unix": "make a date and time from Unix seconds at a fixed offset",
 "DateTime.to_unix": "convert the date and offset to Unix seconds",
 "DateTime.format_iso": "write the canonical ISO 8601 timestamp",
 "DateTime.format": "format using the supported strftime-like codes",
 "Dt.add_days": "move by calendar days at the same fixed offset",
 "Dt.add_seconds": "move by elapsed seconds at the same fixed offset",
 "DateTime.weekday": "weekday, 0 Sunday through 6 Saturday",
 "DateTime.is_leap": "whether a year is a Gregorian leap year",
 # canvas
 "Canvas.make": "a canvas of w x h characters (a character is about twice as high as wide)",
 "Canvas.free": "give the memory of the canvas back",
 "Canvas.clear": "empty the canvas: spaces, and the depth buffer reset",
 "Canvas.put": "put one character at (x, y)",
 "Canvas.get": "the character at (x, y)",
 "Canvas.text": "write a text from (x, y) to the right",
 "Canvas.plot": "draw a point p of 3D (vec3) with the character c; a nearer point wins",
 "Canvas.line": "a line between two points of 3D",
 "Canvas.ball": "a ball: the middle p, the radius r, shaded with the characters of `ramp` from dark to light",
 "Canvas.ball_lit": "the same, lit from the direction `to_light`",
 "Canvas.frame": "the picture as one String (lines separated by new lines)",
 "Canvas.clear_screen": "clear the terminal and move the cursor home",
 "Canvas.show": "print the picture on the terminal",
 # complex
 "cplx.make": "the number re + im i",
 "cplx.from_polar": "a number from its length r and its angle theta",
 "cplx.conj": "the conjugate: re - im i",
 "cplx.abs": "the length",
 "cplx.arg": "the angle",
 "cplx.exp": "e to the power of the number",
 "cplx.powi": "the number to the power of a whole number n",
 # deflate
 "Crc32.of": "the CRC-32 of the bytes of a String (the check number zip and gzip use)",
 "Deflate.compress": "compress the bytes of a String (raw DEFLATE, RFC 1951)",
 "Deflate.decompress": "open DEFLATE data; `ok[0]` is false when the data is damaged (pass `@ok`)",
 "Gzip.pack": "a .gz (RFC 1952) of the bytes of a String: header, DEFLATE, CRC-32, length",
 "Gzip.unpack": "open a .gz; the CRC and the length are checked; `ok` (pass `@ok`) is false when the data is bad",
 # gamej
 "Key.up": "the code of the arrow up (for `held` and `hit`)", "Key.down": "the code of the arrow down", "Key.right": "the code of the arrow right", "Key.left": "the code of the arrow left", "Key.space": "the code of the space key", "Key.enter": "the code of Enter", "Key.esc": "the code of Esc (it also ends the game)",
 # popupcanvas
 "Semver.parse": "read a version text (a leading v is allowed; build metadata is checked and dropped); `ok` is false when the text is bad",
 "Semver.compare": "-1, 0 or 1 by semantic versioning 2.0.0 (a pre-release is lower than the same version without one)",
 "Semver.text": "the version as text again (1.2.3-beta.1)",
 "PopupCanvas.available": "true in the terminal of exshell (the app answers the messages of the window there)",
 "PopupCanvas.open": "open the window (at most 1920 x 1080 dots) and put the terminal in raw mode; `ok` is false, with the reason in `why`, when this is not exshell",
 "PopupCanvas.present": "the picture drawn in `sc` goes to the window",
 "PopupCanvas.poll": "the next touch, key or end, waiting at most `ms` milliseconds (-1: until it happens); kind 0 means nothing came",
 "PopupCanvas.set_back": "tell the app how many steps back the program can take in its own menu: while it is above 0 the back key of the phone comes as an event (`is_back`) instead of folding the window; call it again with the new number",
 "PopupCanvas.close": "close the window and give the terminal back as it was",
 "PopupEvent.is_down": "a finger went down (x, y in dots of the picture, id 0 or 1)",
 "PopupEvent.is_move": "a finger moved",
 "PopupEvent.is_up": "a finger was lifted",
 "PopupEvent.is_key": "a key: `key` is the letter, or 1001 up, 1002 down, 1003 right, 1004 left",
 "PopupEvent.is_closed": "the window was closed with its cross",
 "PopupEvent.is_back": "the back key of the phone, when `set_back` said there is a step to go back: take one step back in your menu",
 "PopupEvent.is_quit": "the person asked to end: Esc, q, Ctrl-C or Ctrl-D",
 "Game.rgb": "a colour from red, green, blue (0 to 255 each) as 0xRRGGBB",
 "Game.open": "start the game: the whole terminal is the screen (a surface of 160 x 90 pixels in the Jaric app)",
 "Game.running": "true until the game is ended (Esc, Ctrl-C, `quit`, the back key)",
 "Game.quit": "end the game after this turn",
 "Game.set_fps": "turns per second (default 60)",
 "Game.close": "give the terminal back (call it at the end)",
 "Game.note_key": "(internal) record that a key was seen",
 "Game.begin": "start a turn: read the keys and touches, measure `g.dt` (seconds since the last turn)",
 "Game.touching": "true while a finger is on the screen (the Jaric app); `g.touch_x`, `g.touch_y` say where",
 "Game.tapped": "true in the turn when a finger touched the screen",
 "Game.hit": "true if the key was pressed since the last turn (once for each press)",
 "Game.held": "true if the key was pressed lately (0.18 s): a terminal sends no key release",
 "Game.clear": "fill the picture with one colour",
 "Game.pixel": "set one pixel",
 "Game.get": "the colour of a pixel (0 outside the picture)",
 "Game.rect": "a filled rectangle: x, y, width, height, colour",
 "Game.frame_rect": "the outline of a rectangle",
 "Game.line": "a line between two points",
 "Game.circle": "a filled circle: the middle and the radius",
 "Game.text": "write a text in the small 3 x 5 font (capitals, digits, signs); gives the x after the last letter",
 "Game.text_scaled": "the same, each dot `scale` pixels big",
 "Game.art": "a picture made of letters: rows separated by new lines, a legend `<letter>#RRGGBB` repeated; '.' and ' ' are empty",
 "Game.overlap": "true if two boxes (x, y, width, height) touch",
 "Game.sound": "play a sound file (the Jaric app)",
 "Game.end": "finish the turn: draw the picture (only what changed) and wait for the next turn",
 "Game.present": "(internal) draw the picture now",
 # gpu
 "Gpu.rgb": "an opaque colour 0xFFRRGGBB", "Gpu.rgba": "a colour with an alpha (0 clear, 255 solid)",
 "Gpu.open": "open a picture of w x h logical pixels (scaled to the screen); `ok()` is false when there is no app",
 "Gpu.ok": "true when the graphics chip can be used", "Gpu.running": "true until the game is ended", "Gpu.quit": "end after this turn", "Gpu.set_fps": "turns per second",
 "Gpu.load": "a png / jpeg file becomes the texture `id` (files of the game are found through JC_ASSETS)",
 "Gpu.clear": "clear the picture", "Gpu.tri": "a triangle with one colour", "Gpu.rect": "a rectangle", "Gpu.tri_colors": "a triangle with a colour at each corner (blended)",
 "Gpu.image": "draw a texture in a rectangle; `tint` multiplies the colours (white = as it is)", "Gpu.image_part": "draw a part of a texture (u0 v0 u1 v1 in millionths)",
 "Gpu.line": "a line of a width", "Gpu.circle": "a circle (made of triangles)",
 "Gpu.note_key": "(internal)", "Gpu.hit": "a key pressed since the last turn", "Gpu.held": "a key pressed lately", "Gpu.touching": "a finger is on the screen", "Gpu.tapped": "a finger touched the screen in this turn",
 "Gpu.begin": "start a turn: touches, keys, `dt`", "Gpu.end": "send the commands of the turn to the chip and wait for the next turn", "Gpu.close": "close the picture",
 # native
 "Native.open": "the handle of a library (`libvulkan.so` ...), 0 if it is not there or the program was not built with `-dyn`",
 "Native.sym": "the address of a function of a library, 0 if none",
 "Native.call0": "call a C function (an address) with no argument", "Native.call1": "... with 1 whole number or pointer", "Native.call2": "... with 2", "Native.call3": "... with 3", "Native.call4": "... with 4", "Native.call5": "... with 5", "Native.call6": "... with 6", "Native.call7": "... with 7", "Native.call8": "... with 8 (the result is what the function returns in x0)",
 "Native.callf1": "call with 1 float argument", "Native.callf2": "with 2 floats", "Native.callf3": "with 3 floats", "Native.callf4": "with 4 floats (glClearColor)",
 "Native.calli_f1": "a whole number first, then 1 float (glUniform1f)", "Native.calli_f2": "... then 2 floats", "Native.calli_f3": "... then 3 floats", "Native.calli_f4": "... then 4 floats",
 "Native.text": "a String from the C text (ending with 0) at an address",
 "Native.peek8": "read 1 byte of memory", "Native.peek32": "read 32 bits", "Native.peek64": "read 64 bits", "Native.poke32": "write 32 bits", "Native.poke64": "write 64 bits",
 # xtorch
 "Tensor.zeros": "a table of rows x cols numbers, all 0",
 "Tensor.get": "the number at row r, column c", "Tensor.set": "put a number at row r, column c",
 "Tensor.matmul": "the matrix product with another tensor", "Tensor.add": "add another tensor (one row is added to every row: the bias)",
 "Tensor.transpose": "rows and columns exchanged", "Tensor.relu": "negative numbers become 0", "Tensor.softmax": "every row becomes numbers that sum to 1",
 "Dense.make": "one layer: `inputs` numbers in, `outputs` neurons, random start (seed)", "Dense.forward": "the answer of the layer for x", "Dense.backward": "learn from the error `dy` of the answer (rate = the size of a step); gives the error for the layer before",
 "Network.make": "an empty network", "Network.add": "add a layer (relu between layers)", "Network.predict": "the answer of the network for x",
 "Network.step": "one round of learning on x and y; gives the loss", "Network.fit": "many rounds (`rounds`, `rate`); gives the last loss",
 "Network.text": "the weights as text", "Network.save": "write the weights to a .jw file", "Network.load": "read a network from a .jw file",
 # opengl3
 "Floats.make": "memory for `count` numbers of 32 bits (what the chip reads)", "Floats.set": "put a number", "Floats.get": "read a number",
 "Gl.fn": "the address of any OpenGL function by name (call it with Native::call1 .. call8)",
 "Gl.open": "an off-screen context: width, height, OpenGL ES version (3, 1 or 2, 0); `gl.ok`, `gl.log`, `gl.renderer`", "Gl.close": "release the context",
 "Gl.viewport": "glViewport", "Gl.clear_color": "glClearColor (red, green, blue, alpha from 0.0 to 1.0)", "Gl.clear_color_buffer": "paint the whole picture with the clear colour", "Gl.clear_all": "clear colour and depth",
 "Gl.enable": "glEnable", "Gl.disable": "glDisable", "Gl.blend_alpha": "turn on the blending of transparent colours", "Gl.finish": "wait until the chip has finished", "Gl.error": "glGetError (0 = no error)",
 "Gl.shader": "compile one shader (35633 vertex, 35632 fragment, 37305 compute); 0 and `gl.log` on a mistake",
 "Gl.program": "compile a vertex and a fragment shader and link them; 0 and `gl.log` on a mistake",
 "Gl.use": "make a program the one that draws", "Gl.uniform": "the place of a uniform variable of a program", "Gl.attrib": "the place of an input variable",
 "Gl.uniform1f": "set a float uniform", "Gl.uniform2f": "set a vec2", "Gl.uniform3f": "set a vec3", "Gl.uniform4f": "set a vec4", "Gl.uniform1i": "set an int uniform (a texture unit)", "Gl.uniform_matrix4": "set a 4 x 4 matrix (16 floats)",
 "Gl.gen_buffer": "a new buffer", "Gl.bind_buffer": "make a buffer the one in use (34962 array)", "Gl.buffer_data": "send the numbers of a Floats to the buffer in use",
 "Gl.vertex_attrib": "how the input variable `index` reads the buffer: size, stride and offset in floats", "Gl.draw_arrays": "draw (4 = triangles)",
 "Gl.draw_triangles": "send the corners (2 floats each) and draw triangles with the input 0", "Gl.read_pixels": "the pixels of a rectangle as bytes red, green, blue, alpha; the first row is the bottom",
 "Gl.compute": "run a compute shader (GLSL, OpenGL ES 3.1) on the numbers of a Floats in groups gx, gy, gz; gives the changed numbers",
 # quat
 "quat.make": "a quaternion from x, y, z, w", "quat.identity": "no rotation", "quat.from_axis_angle": "a turn of `angle` radians about an axis (a vec3)", "quat.conj": "the opposite turn (for a unit quaternion)",
 "quat.dot": "the dot product of two quaternions", "quat.length": "the length", "quat.normalize": "length 1 (a rotation must be normalized)", "quat.rotate": "turn a vec3", "quat.slerp": "a smooth mix between two rotations (t from 0 to 1)",
 # screen
 "Screen.make": "a picture of w x h dots (h even; two dots share a character)", "Screen.free": "give the memory back", "Screen.rgb": "pack red, green, blue into one number 0xRRGGBB",
 "Screen.clear": "fill with a colour", "Screen.set": "set a dot", "Screen.set_packed": "set a dot with a packed colour", "Screen.add": "add a colour to a dot (light adds up)", "Screen.get": "the packed colour of a dot",
 "Screen.blend": "mix a colour into a dot with an opacity a (0.0 to 1.0)", "Screen.line": "a line", "Screen.rect": "the outline of a rectangle", "Screen.fill_rect": "a filled rectangle",
 "Screen.circle": "the outline of a circle", "Screen.fill_circle": "a filled circle", "Screen.gradient_v": "a vertical gradient from one colour to another",
 "Screen.vignette": "darken the edges", "Screen.scanlines": "darken every second row", "Screen.brightness": "multiply all colours", "Screen.invert": "negative colours", "Screen.lit": "the number of dots that are not black", "Screen.glow": "a soft glow around the light dots",
 "Screen.frame": "the picture as text with the colour codes", "Screen.show": "print the picture", "Screen.begin": "clear the terminal and hide the cursor", "Screen.end": "show the cursor again",
 # simd
 "f64x2.load": "two doubles from the array `p` starting at index i", "f64x2.store": "write the two lanes to an array", "f64x2.sum": "x + y", "f64x2.min": "the smaller lane", "f64x2.max": "the bigger lane",
 "i64x2.load": "two whole numbers from an array", "i64x2.store": "write to an array", "i64x2.sum": "x + y", "i64x2.min": "the smaller lane", "i64x2.max": "the bigger lane",
 "f32x4.load": "four floats from an array", "f32x4.store": "write to an array", "f32x4.sum": "the sum of the four", "f32x4.min": "the smallest", "f32x4.max": "the biggest",
 "i32x4.load": "four 32-bit numbers from an array", "i32x4.store": "write to an array", "i32x4.sum": "the sum of the four", "i32x4.min": "the smallest", "i32x4.max": "the biggest",
 # stats
 "Stats.sum": "the sum", "Stats.mean": "the mean", "Stats.min": "the smallest", "Stats.max": "the biggest", "Stats.variance": "the variance of the whole list (divided by n)", "Stats.stddev": "the standard deviation", "Stats.median": "the middle value (the mean of the two middle ones if the number is even)",
 # vulkan
 "Vk.fn": "the address of a Vulkan function by name", "Vk.api_text": "the Vulkan version as text", "Vk.open": "make an instance and look at the first chip: `device_name`, `api_version`, `memory_mb`, `has_compute`, `queue_families`; `ok` and `log`", "Vk.close": "destroy the instance",
}


D.update({ 'Ansi.esc': 'the control sequence ESC [ followed by tail', 'Ansi.reset': 'back to the normal colour and style', 'Ansi.wrap': 'text between a style code and the reset', 'Ansi.red': 'the text in red', 'Ansi.green': 'the text in green', 'Ansi.yellow': 'the text in yellow', 'Ansi.blue': 'the text in blue', 'Ansi.magenta': 'the text in magenta', 'Ansi.cyan': 'the text in cyan', 'Ansi.gray': 'the text in gray', 'Ansi.bold': 'the text in bold', 'Ansi.dim': 'the text dimmed', 'Ansi.under': 'the text underlined', 'Ansi.rgb': 'the code that sets the text colour to red, green, blue (0 to 255)', 'Ansi.back': 'the same for the background colour', 'Ansi.clear': 'the code that clears the terminal', 'Ansi.move': 'the code that moves the cursor to a row and column (from 1)', 'Ansi.hide_cursor': 'the code that hides the cursor', 'Ansi.show_cursor': 'the code that shows it again', 'Ansi.bar': 'a progress bar of `width` characters for done of total', 'Ansi.yes': 'ask a yes / no question; Enter alone gives `def`', 'Ansi.choose': 'ask to pick one of the options written as "a|b|c"; gives its number', 'Args.parse': 'sort the words of a command line into flags, values and plain words', 'Args.refresh': 'read the words again (after changing them)', 'Args.flag': 'true when the flag is given', 'Args.value': 'the word after the flag (or after `=`), else the fallback', 'Args.number': 'the same as a whole number', 'Astar.iabs': 'the number without its sign (used inside)', 'Astar.put': 'put a number into the queue (used inside)', 'Astar.take': 'take the smallest number out of the queue (used inside)', 'Astar.path': 'the places y * w + x from the start to the goal; empty when there is no way', 'BigInt.zero': 'the number 0', 'BigInt.from': 'a whole number (0 or more) as a BigInt', 'BigInt.parse': 'a number from its digits', 'BigInt.trim': 'drop zeros in front (used inside)', 'BigInt.is_zero': 'true when it is 0', 'BigInt.compare': '-1, 0 or 1: smaller, equal or bigger', 'BigInt.add': 'the sum', 'BigInt.sub': 'the difference (0 when the answer would be below 0)', 'BigInt.mul': 'the product', 'BigInt.div_small': 'divide by a small number; the remainder is stored through `rest`', 'BigInt.text': 'the digits as a String', 'BigInt.digits': 'how many digits it has', 'Dialog.parse': 'read a talk from its text (== place, lines, > choice -> place)', 'Dialog.find': 'the number of a place, -1 when there is none', 'Dialog.go': 'go to a place; false when there is none', 'Dialog.over': 'true when the talk has ended', 'Dialog.choose': 'take choice n', 'Dialog.check': 'the first choice that goes to a missing place ("" when all are good)', 'Md5.rotl': 'turn the bits of a 32-bit number (used inside)', 'Md5.hex': 'the MD5 of the bytes of a String, as 32 hex digits', 'Sha1.rotl': 'turn the bits of a 32-bit number (used inside)', 'Sha1.hex': 'the SHA-1 of the bytes of a String, as 40 hex digits', 'Ease.clamp01': 't kept between 0 and 1', 'Ease.lerp': 'the value between a and b at t', 'Ease.mix': 'the same with t first', 'Ease.linear': 'even speed', 'Ease.in_quad': 'slow start', 'Ease.out_quad': 'slow end', 'Ease.in_out_quad': 'slow start and end', 'Ease.in_cubic': 'slower start', 'Ease.out_cubic': 'slower end', 'Ease.in_out_cubic': 'slower start and end', 'Ease.in_sine': 'gentle start', 'Ease.out_sine': 'gentle end', 'Ease.in_out_sine': 'gentle start and end', 'Ease.out_back': 'goes a little past the end and comes back', 'Ease.out_bounce': 'bounces at the end', 'Ease.in_bounce': 'bounces at the start', 'Ease.out_elastic': 'swings around the end like a spring', 'Geom.sqr': 'v * v', 'Geom.dist': 'the distance between two points', 'Geom.point_in_rect': 'is the point inside the box', 'Geom.point_in_circle': 'is the point inside the circle', 'Geom.rect_hit': 'do two boxes touch', 'Geom.circle_hit': 'do two circles touch', 'Geom.circle_rect': 'does a circle touch a box', 'Geom.rect_push': 'do two boxes touch, and the move that takes the first one out', 'Geom.dist_point_segment': 'the distance from a point to a line piece', 'Geom.segments_hit': 'do two line pieces cross', 'Geom.cross': 'which side of a line a point is on (used inside)', 'Geom.on_segment': 'is a point of the line inside the piece (used inside)', 'Geom.ray_rect': 'how far along a ray the box is hit (below 0: never)', 'Geom.ray_circle': 'how far along a ray the circle is hit (below 0: never)', 'Geom.point_in_polygon': 'is the point inside the shape of n corners', 'Geom.polygon_area': 'the area of the shape', 'Glob.matches': 'does the name fit the pattern (* any text, ? one character, [a-c] one of)', 'Glob.one': 'match one character of the pattern (used inside)', 'Ini.make': 'an empty settings file', 'Ini.parse': 'read a settings text', 'Ini.find': 'the number of a setting, -1 when there is none', 'Ini.has': 'is the setting there', 'Ini.get': 'the value as text, else the fallback', 'Ini.get_int': 'the value as a whole number, else the fallback', 'Ini.get_bool': 'the value as yes / no, else the fallback', 'Ini.set': 'put a value', 'Ini.text': 'the settings as a file text', 'KeyMap.make': 'an empty key map', 'KeyMap.bind': 'let a key do an action', 'KeyMap.action': 'the action of a key ("" when it does nothing)', 'KeyMap.is': 'does this key do this action', 'KeyMap.code': 'the key number of a name ("a", "left", "space", ...)', 'KeyMap.name_of': 'the name of a key number', 'KeyMap.load': 'read lines  action = key, key ; gives how many words were not understood', 'KeyMap.text': 'the map as such lines', 'Lists.range': 'the numbers from `from` up to but not `to`', 'Lists.sum': 'the sum', 'Lists.min': 'the smallest', 'Lists.max': 'the biggest', 'Lists.average': 'the average', 'Lists.index_of': 'where v is first, -1 when it is not there', 'Lists.has': 'is v there', 'Lists.count': 'how many times v is there', 'Lists.reverse': 'turn the list around (in place)', 'Lists.shuffle': 'mix the list (in place; the same seed gives the same order)', 'Lists.unique': 'the values without repeats', 'Lists.search': 'find v in a sorted list', 'Lists.join': 'the Strings with `sep` between them', 'Lists.join_ints': 'the numbers as text with `sep` between them', 'Lists.find_text': 'where the text is, -1 when it is not there', 'Noise.make': 'noise with a seed', 'Noise.lattice': 'the random value at a whole point (used inside)', 'Noise.fade': 'the smooth step between points (used inside)', 'Noise.at': 'a smooth value 0 .. 1 at a point of the plane', 'Noise.at1': 'the same along one line', 'Noise.fbm': 'several layers added: hills with small bumps', 'Ring.make': 'a ring that holds cap things', 'Ring.push': 'add one; the oldest is dropped when the ring is full', 'Ring.size': 'how many it holds now', 'Ring.full': 'is it full', 'Ring.at': 'number i, 0 is the oldest', 'Ring.newest': 'the one added last', 'Ring.clear': 'empty it', 'Rng.make': 'random numbers that start from a seed', 'Rng.bits': '64 random bits', 'Rng.range': 'a whole number from lo up to but not hi', 'Rng.pick': 'a whole number from 0 up to but not n', 'Rng.unit': 'a number from 0.0 up to 1.0', 'Rng.between': 'a number between lo and hi', 'Rng.chance': 'true with the probability p', 'Rng.normal': 'a number from a bell curve (middle, spread)', 'Rng.shuffle': 'mix n numbers in place', 'SaveData.make': 'an empty save', 'SaveData.find': 'the number of a name, -1 when it is not there', 'SaveData.has': 'is the name there', 'SaveData.set': 'put a text under a name', 'SaveData.set_int': 'put a whole number', 'SaveData.set_bool': 'put yes / no', 'SaveData.get': 'the text of a name, else the fallback', 'SaveData.get_int': 'the whole number, else the fallback', 'SaveData.get_bool': 'yes / no, else the fallback', 'SaveData.remove': 'take a name away', 'SaveData.pack': 'make a text safe for one line (used inside)', 'SaveData.unpack': 'the other way (used inside)', 'SaveData.text': 'the whole save as text', 'SaveData.parse': 'a save from such a text', 'SaveData.save': 'write to a file (a second file first, then renamed); false when it fails', 'SaveData.load': 'read a file; `ok` is false when it cannot be read', 'SoftCanvas.init': 'an empty canvas', 'SoftCanvas.make': 'a picture of width x height pixels in memory', 'SoftCanvas.put': 'mix a colour into one pixel with a coverage 0 .. 1', 'SoftCanvas.begin': 'start a frame', 'SoftCanvas.end': 'finish a frame', 'SoftCanvas.clear': 'fill with one colour', 'SoftCanvas.rect': 'a filled box', 'SoftCanvas.tri_cov': 'how much of a pixel a triangle covers (used inside)', 'SoftCanvas.tri': 'a filled triangle', 'SoftCanvas.line': 'a line of a width', 'SoftCanvas.circle': 'a filled circle', 'SoftCanvas.has_instancing': 'false: not done by this canvas', 'SoftCanvas.has_shaders': 'false: not done by this canvas', 'SoftCanvas.load': 'load a picture file; gives its number', 'SoftCanvas.sample': 'one channel of a loaded picture at u, v (used inside)', 'SoftCanvas.image': 'draw a loaded picture in a box with a tint', 'SoftCanvas.get': 'the colour of a pixel', 'SoftCanvas.save_ppm': 'save the picture as a .ppm file', 'Table.make': 'a table with up to six column titles ("" for no column)', 'Table.right': 'align a column to the right', 'Table.row': 'add a row', 'Table.render': 'the table as text', 'Template.make': 'a template with no values', 'Template.find': 'the number of a name, -1 when it has no value', 'Template.set': 'give a name its text', 'Template.set_int': 'give a name a number', 'Template.fill': 'the text with every {name} replaced; names without a value stay', 'Template.missing': 'the first name of the text that has no value', 'Stopwatch.start': 'a stopwatch that starts now', 'Stopwatch.ms': 'milliseconds since the start', 'Stopwatch.seconds': 'seconds since the start', 'Stopwatch.reset': 'start again', 'Countdown.make': 'a countdown of ms milliseconds', 'Countdown.left_ms': 'milliseconds left', 'Countdown.done': 'true when the time is over', 'Countdown.restart': 'start again', 'Every.make': 'something every ms milliseconds', 'Every.tick': 'true once each time the time has passed', 'Tween.make': 'a value that goes from `from` to `to` in ms milliseconds', 'Tween.back_and_forth': 'go there and back for ever', 'Tween.restart': 'start again', 'Tween.step': 'let ms milliseconds pass', 'Tween.done': 'true when it has arrived', 'Tween.value': 'where the value is now', 'Url.parse': 'take an address apart: scheme, host, port, path, query, fragment', 'Url.param': 'the value of a name in the query, decoded', 'Url.encode': 'make a text safe inside an address (%xx)', 'Url.hexval': 'the value of a hex digit (used inside)', 'Url.decode': 'the other way (also + means a space)', 'Utf8.size': 'the bytes of a character that starts with this byte', 'Utf8.width_at': 'the bytes of the character at a byte position', 'Utf8.decode': 'the code point at a byte position', 'Utf8.next': 'the byte position of the next character', 'Utf8.encode': 'a code point as text', 'Utf8.len': 'the number of characters', 'Utf8.valid': 'is it good UTF-8', 'Utf8.pos_of': 'the byte position of character number index', 'Utf8.at': 'the code point of character number index', 'Utf8.slice': 'the characters from .. to (not bytes)', 'Utf8.reverse': 'the characters in the other order', 'Utf8.is_thai': 'is it a Thai code point', 'Utf8.is_mark': 'a mark that sits on another letter (width 0)', 'Utf8.is_wide': 'a character that takes two columns', 'Utf8.width': 'the columns one character takes', 'Utf8.text_width': 'the columns the text takes on a terminal', 'Utf8.lower_cp': 'the small letter of a code point', 'Utf8.upper_cp': 'the capital letter of a code point', 'Utf8.lower': 'the text in small letters', 'Utf8.upper': 'the text in capitals', 'Uuid.format': '16 bytes as the text of an id (used inside)', 'Uuid.v4': 'a new random id', 'Uuid.from_seed': 'an id made from a seed (the same seed, the same id)', 'Uuid.valid': 'does the text have the form of an id',})

BUILTIN = {"stdlib", "core", "number", "text", "files", "system", "time", "data", "crypto", "net", "math", "gfx", "cpu", "simd_core", "vector", "matrix"}
NORUN = {"popupcanvas", "gamelib", "gamej", "gpu", "glapp", "telegram", "discord", "web", "websocket", "llama", "xtorchgpu", "npu"}
VERS = {}
for l in open(os.path.join(root, "index.txt")):
    w = l.split()
    if len(w) >= 4 and not l.startswith("#"): VERS[w[0]] = w[1]
broken = []

def esc(t):
    return (t or "").replace("|", "\\|").replace("\n", " ").strip()

TYPE = r"(?:static )?[A-Za-z_][\w]*(?:<[^()]*?>)?(?:\[\]|\^)*"
FN = re.compile(r"^(\s*)(static )?((?:[A-Za-z_]\w*)(?:<[^()]*?>)?(?:\[\]|\^)*) (\w+)(?:<[^()>]*>)?\((.*?)\)\s*(\{|;)(.*)$")

def api_of(src):
    types, free, consts = [], [], []
    cur = None
    depth = 0
    prev = []
    for l in src:
        stripped = l.strip()
        c = re.match(r"^\s*//\s?(.*)$", l)
        if c:
            prev.append(c.group(1).strip()); continue
        code = re.sub(r'"(?:[^"\\]|\\.)*"|\'(?:[^\'\\]|\\.)*\'', '""', l)
        trail = ""
        t = re.search(r"//\s*(.*)$", code)
        if t: trail = l[l.rfind("//") + 2:].strip(); code = code[:t.start()]
        if depth == 0:
            m = re.match(r"^(struct|enum|itf)\s+(\w+(?:<[^>]*>)?)", l)
            d = re.match(r"^#define\s+(\w+)\s+(.+?)\s*(?://\s*(.*))?$", l)
            f = FN.match(l)
            if m:
                cur = [m.group(1), re.sub(r"<.*", "", m.group(2)), " ".join(prev), [], []]
                types.append(cur)
            elif d:
                consts.append((d.group(1), d.group(2), d.group(3) or ""))
            elif f and f.group(1) == "" and f.group(3) not in ("return", "else", "if", "export"):
                free.append((f.group(3), f.group(4), f.group(5), trail or " ".join(prev)))
        elif depth == 1 and cur is not None:
            f = FN.match(l)
            fld = re.match(r"^\s+((?:[A-Za-z_]\w*)(?:<[^()]*?>)?(?:\[[^\]]*\]|\^)*) (\w+(?:\[[^\]]*\])*)\s*;", code)
            if f and f.group(3) not in ("return", "else", "if"):
                params = f.group(5).replace("self, ", "").replace("self", "").strip()
                static = bool(f.group(2))
                cur[4].append((static, f.group(3), f.group(4), params, trail or " ".join(prev)))
            elif fld:
                cur[3].append((fld.group(2), fld.group(1), trail))
        depth += code.count("{") - code.count("}")
        if depth <= 0:
            depth = 0
            if "}" in code: cur = None
        prev = []
    types = [x for x in types if x[3] or x[4]]
    return types, free, consts

names = sorted(f[:-2] for f in os.listdir(libs) if f.endswith(".j"))
index = []
for n in names:
    src = open(os.path.join(libs, n + ".j")).read().split("\n")
    # the header comment: the first lines that start with //
    head = []
    for l in src:
        if l.startswith("//"): head.append(l[2:].strip())
        else: break
    ref, free, consts = api_of(src)
    ex = os.path.join(root, "examples", n + ".jex")
    example = open(ex).read() if os.path.exists(ex) else ""
    flags = ["-dyn"] if n in DYN else []
    out = ""
    built = None
    if example:
        exe = os.path.join(TMP, "gendocs_" + n)
        r = subprocess.run([jcmp] + flags + [ex, "-o", exe], capture_output=True, text=True, env=env)
        built = r.returncode == 0
        if built and n not in NORUN:
            try:
                o = subprocess.run([exe], capture_output=True, text=True, errors="replace", timeout=30, stdin=subprocess.DEVNULL, cwd=TMP)
                out = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", o.stdout)
                if len(out) > 4000: out = out[:4000] + "\n..."
            except subprocess.TimeoutExpired:
                out = ""
        if not built: broken.append(n)
    title, about = ABOUT.get(n, (n, ""))
    first = head[0] if head else ""
    mt = re.match(r"%s [\d.]+ -- (.*?)(?:\s{2,}#import.*|\s{2,}\(.*)?$" % n, first)
    if mt and title == n: title = mt.group(1).rstrip(". ")
    version = VERS.get(n, "")
    needs = []
    for l in src:
        m = re.match(r'^#import\s+[<"](\w+)[>"]', l)
        if m and m.group(1) not in BUILTIN and m.group(1) != n and m.group(1) not in needs: needs.append(m.group(1))
    md = ["# `<%s>` — %s" % (n, title), ""]
    md.append("Version %s · source: [`libs/%s.j`](../libs/%s.j) · license MPL-2.0" % (version or "?", n, n))
    md += ["", "## Install and use", "", "```", "jex install %s        # fetch it (once)" % " ".join([n] + needs),
           "jex list%s# every library; a * marks the ones installed" % (" " * (len(" ".join([n] + needs)) + 6)),
           "jex remove %s         # take it away" % n, "```", "",
           "In your program:", "", "```", *["#import <%s>" % x for x in needs + [n]], "```", "",
           "Build: `jexcmp %sprogram.jex -o program`%s" % ("-dyn " if n in DYN else "", "  (it must be a dynamic program: `-dyn`)." if n in DYN else "")]
    if needs: md += ["", "It uses: " + ", ".join("[`<%s>`](%s.md)" % (x, x) for x in needs) + " (installed with the same command above)."]
    if about: md += ["", about]
    guide = os.path.join(root, "docs", "guide", n + ".md")
    if os.path.exists(guide):
        g_text = open(guide).read().strip()
        g_text = re.sub(r"^# .*\n+", "", g_text)
        md += ["", "## Guide", "", re.sub(r"^## ", "### ", g_text, flags=re.M)]
    md += ["", "## About (the header of the library)", "", "```", *head, "```", ""]
    if example:
        md += ["## Example", "", "File `examples/%s.jex`; build and run it:" % n, "", "```", "jexcmp %sexamples/%s.jex -o %s && ./%s" % ("-dyn " if n in DYN else "", n, n, n), "```", "", "```jex", example.rstrip(), "```", ""]
        if out.strip(): md += ["What it prints:", "", "```", out.rstrip(), "```", ""]
    if ref or free or consts:
        md += ["## Reference", "", "`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.", ""]
    for kind, name, note, fields, fns in ref:
        md += ["### %s `%s`" % (kind, name), ""]
        if note: md += [note, ""]
        if fields:
            md += ["| field | type | what it is |", "|---|---|---|"] + ["| `%s` | `%s` | %s |" % (f, t, esc(d)) for f, t, d in fields] + [""]
        if fns:
            md += ["| call | gives | what it does |", "|---|---|---|"]
            for static, ret, fname, params, d in fns:
                d = D.get(name + "." + fname) or d
                call = ("%s::%s(%s)" % (name, fname, params)) if static else ("x.%s(%s)" % (fname, params))
                md.append("| `%s` | `%s` | %s |" % (call, ret, esc(d)))
            md.append("")
    if free:
        md += ["### Functions (not in a type)", "", "| call | gives | what it does |", "|---|---|---|"] + ["| `%s(%s)` | `%s` | %s |" % (f, p, r, esc(d)) for r, f, p, d in free] + [""]
    if consts:
        md += ["### Constants", "", "| name | value | note |", "|---|---|---|"] + ["| `%s` | `%s` | %s |" % (a, b, esc(c)) for a, b, c in consts] + [""]
    md += ["## See also", "", "[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)", ""]
    open(os.path.join(root, "docs", n + ".md"), "w").write("\n".join(md))
    index.append((n, title, version))
rows = ["| library | version | what it is |", "|---|---|---|"] + ["| [`<%s>`](%s.md) | %s | %s |" % (n, n, v, esc(t)) for n, t, v in index]
intro = """# The libraries of Jcmp-libs: how to use them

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

"""
open(os.path.join(root, "docs", "README.md"), "w").write(intro + "\n".join(rows) + "\n")
print("wrote %d pages" % len(index))
if broken: print("examples that did not build:", " ".join(broken))
