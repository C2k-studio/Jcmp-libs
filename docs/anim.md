# anim: animations of the terminal (pure functions: a frame is a String)

The time is in milliseconds, a part is in thousandths (0..1000). Nothing is written here: the tool draws the frame.

* `Anim::typewriter(text, t, ms)`, `Anim::scramble(text, t, settle, seed)` (random signs settle into the text).
* `Anim::spinner(style, t)`: 12 styles (`Anim::spinner_styles()`): braille dots line circle moon pulse arc grow arrows clock box bounce.
* `Anim::bar(value, max, width)`, `Anim::countup(from, to, t, dur)`, `Anim::ease(p)`.
* `Anim::radar(t, turn_ms, w, h, blips)`: a sweep over a circle; blips are `"dx dy;dx dy"`. Used by `cnf scanup` and `airc scan`.
* The logo of the boot screen of cmf (assemble) has the same numbers in Java: `tests/anim_vectors.txt`.
* `Anim::radar_color(t, turn_ms, w, h, blips)`: the radar in colour: the sweep in greens, the rings dim, the blips green dots that flash when the sweep passes (`"5 -2"` green, `"5 -2 y"` yellow, `"5 -2 n"` grey). `Anim::radar` is the same without colour. `Anim::sin1000(deg)`, `Anim::cos1000(deg)` place a blip by an angle.
* **`Anim::scanup(t, w, h, blips, status, done, total, log)`: the animation named `scanup`** (the owner's name, 2026-12-15): the radar, under it a status line (a spinner, `status`, a bar `done/total`) and the last 6 lines of the log. `Anim::scanup_lines(h, log)` says how many lines it writes. It is for looking at things one by one **before** something is done to them: `cnf scanup`, `cnf update` (the tools are looked at, the older ones are listed, then the person is asked, then they are installed), a scan of a network. The tool draws the frame over the last one (`ESC [ N A`, `ESC [ J`) and takes it away at the end; the log lines stay on the screen.

## The four names (owner, 2026-12-15: "mix the animations, and name them by the job so that they are easy to remember": set B)
| Name | The job | What it is | Where it is in the code |
|---|---|---|---|
| **radar** | look at things before doing something to them (scan, list, search) | the radar sweeps, a dot for each thing (green: the newest / found, yellow: older, grey: absent), the status and the log under it. This is the animation first called `scanup` (the command `cnf scanup` keeps that name) | `Anim::scanup`, `Anim::radar_color` |
| **bars** | fetch many files | a bar for each file (name, percent, size, speed), one for the whole | `Cgate::get_many` |
| **spin** | a wait that cannot show progress | a spinner and what it waits for | `Busy::start` / `Busy::done`, `Anim::spinner` |
| **combo** | all of it together (update: look, ask, fetch, put in place) | the radar over the bars: the dots turn from grey to yellow to green as the files come | `Cgate::scene(true)` before `get_many` |

`cnf update` is the combo: **radar** (looks, lists the older tools), the question, then **combo** (the radar over the **bars**), then the lines `installed X`.

## More looks (owner's list, 2026-12-15)
| Look | Function | What it draws |
|---|---|---|
| **Download progress** (4) | `Anim::download_block(name, got, total, speed, width)` | `File: game.zip` / `[████████████░░░░] 80%` / `Downloaded: 800.0 MB / 1.0 GB` / `Speed: 12.5 MB/s   00:16 left`. `Cgate::get_many` draws it for one or two downloads by itself (`Cgate::style(1)`: always a line for each file) |
| **Multi process** (5) | `Anim::multi("name\|percent\|state\n...", width)` | a line for each process: `▶ beta  [██████░░░░░░] 50%`; states run (▶), done (✓), fail (✗), wait (·) |
| **Audio Processing** | `Anim::audio(t, w, h)` | an equaliser: bars that jump and glide, the low columns taller |
| **Data Processing** | `Anim::data(t, w, h)` | streams of data (0-9 A-F) run down the columns, the head of a stream is a bright `#` |
| **Wave Loading** | `Anim::wave(t, w, h, done, total)` | a wave slides along; the part that is done is filled with `█` and water `▒` under it, the rest is `░` |

All of them are pure (the same time gives the same picture) and return lines joined by `\n`. `Anim::size(n)` makes `12.5 MB`.

## The looks of a DOWNLOAD (owner, 2026-12-15: "not only the radar: a communication satellite, or a wave")
| Name | Function | What it draws |
|---|---|---|
| **satellite** (default) | `Anim::satellite(t, w, h, pct, rate)` | a communication satellite `_[=]_` crosses the sky; from it packets `↓` come down a beam to a ground station; more packets the faster the download (`rate` 0..3); the tank under the station fills with the percent |
| **wave** | `Anim::wave(t, w, h, done, total)` | a wave slides along; the water `▒` rises under it as far as the download has come |
| **stream** | `Anim::stream(t, w, pct, rate)` | `server ▓═══▓═══▓═══▶ [█████░░░] 64%`: blocks of data flow through a pipe into a tank |
| **radar** | `Cgate::look("radar")` | off since cgate 0.6.7: the same as `none` (only the bars) |
`Cgate::look("satellite" \| "wave" \| "stream" \| "radar" \| "none")` chooses what `Cgate::get_many` draws over its bars (the percent and the speed are those of all the files); every line is cut to the width of the screen. In `cnf` the variable `CNF_LOOK` chooses (none by default: only the bars; cnf does not read it any more).

## More scenes (owner, 2026-12-15: "anim should have all kinds of animations")
`Anim::scenes()` lists the names, `Anim::scene(name, t, w, h, pct, rate)` draws one by its name (pure: the same t, the same picture; no line wider than w):
| Name | What it is |
|---|---|
| `ecg` | a heartbeat line that runs across |
| `orbit` | a planet and moons that go round it |
| `starfield` | stars fly past (the near ones fast and big) |
| `ripple` | rings that spread from the middle |
| `helix` | a double helix that turns |
| `rocket` | a rocket that climbs as the percent grows (an upload) |
| `signal` | the bars of a signal that fill up (connecting) |
| `hourglass` | the sand runs, then it turns |
| `bounce` | a ball that bounces along a line |
| `fireworks` | bursts that open and fall |
| `battery` | `[█████░░░░░]▮ 55%` |
and the ones before: `radar`, `satellite`, `wave`, `stream`, `audio`, `data`.

## What it is

The animations of the terminal as pure functions: a frame is a `String` and nothing is written by the library. Whole numbers only (time in milliseconds, a part in thousandths), so the same call gives the same frame on every machine.

## The first minute

```
#import <anim>
jout << Anim::typewriter("hello jex", 450, 100) << "\n";    // hell
jout << Anim::bar(30, 100, 10) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `typewriter(text, t, ms)` | the text typed so far |
| `scramble(text, t, settle, seed)` | random signs that settle into the text |
| `spinner(style, t)` `spinner_styles()` | one frame of a spinner (12 styles) |
| `bar(value, max, width)` | a bar cut in eighths of a block |
| `countup(from, to, t, dur)` | a number that counts up |
| `radar(t, turn_ms, w, h, blips)` `radar_grid` `scanup` | scenes |
| `ease(p)` `progress` `delay` `glyph` | the pieces of the boot-screen logo |

## Mistakes that people make

* The library does not sleep or print: you call it with a growing `t` and write the frame yourself.
* `t` is milliseconds, a part is 0..1000.
* The same `seed` gives the same signs: change it for a different look.

## Memory

A frame is one new `String`.

## Cost

Each call builds one frame; cheap enough for 30 frames a second.

## See also

`<cgate>` (the download bar), `<screen>`, the vectors in `tests/anim_vectors.txt`.

## Example

File `examples/anim.jex`:

```jex
// frames of the terminal animations: a frame is a String, nothing is written by the library
#import <stdlib>
#import <anim>

fnv main() {
    jout << Anim::typewriter("hello jex", 450, 100) << "|\n";
    jout << Anim::bar(30, 100, 10) << "|\n";
    jout << Anim::spinner("dots", 0) << " " << Anim::spinner("dots", 100) << "\n";
    jout << Anim::countup(0, 1000, 500, 1000) << "\n";
}
```

Output:

```
hell|
███       |
⣾ ⣽
875
```
