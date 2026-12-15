# anim: animations of the terminal (pure functions: a frame is a String)

The time is in milliseconds, a part is in thousandths (0..1000). Nothing is written here: the tool draws the frame.

* `Anim::typewriter(text, t, ms)`, `Anim::scramble(text, t, settle, seed)` (random signs settle into the text).
* `Anim::spinner(style, t)`: 12 styles (`Anim::spinner_styles()`): braille dots line circle moon pulse arc grow arrows clock box bounce.
* `Anim::bar(value, max, width)`, `Anim::countup(from, to, t, dur)`, `Anim::ease(p)`.
* `Anim::radar(t, turn_ms, w, h, blips)`: a sweep over a circle; blips are `"dx dy;dx dy"`. Used by `cnf scanup` and `airc scan`.
* The logo of the boot screen of cmf (assemble) has the same numbers in Java: `tests/anim_vectors.txt`.
* `Anim::radar_color(t, turn_ms, w, h, blips)`: the radar in colour: the sweep in greens, the rings dim, the blips green dots that flash when the sweep passes (`"5 -2"` green, `"5 -2 y"` yellow, `"5 -2 n"` grey). `Anim::radar` is the same without colour. `Anim::sin1000(deg)`, `Anim::cos1000(deg)` place a blip by an angle.
* **`Anim::scanup(t, w, h, blips, status, done, total, log)`: the animation named `scanup`** (the owner's name, 2026-12-15): the radar, under it a status line (a spinner, `status`, a bar `done/total`) and the last 6 lines of the log. `Anim::scanup_lines(h, log)` says how many lines it writes. It is for looking at things one by one **before** something is done to them: `cnf scanup`, `cnf update` (the tools are looked at, the older ones are listed, then the person is asked, then they are installed), a scan of a network. The tool draws the frame over the last one (`ESC [ N A`, `ESC [ J`) and takes it away at the end; the log lines stay on the screen.
