# anim: animations of the terminal (pure functions: a frame is a String)

The time is in milliseconds, a part is in thousandths (0..1000). Nothing is written here: the tool draws the frame.

* `Anim::typewriter(text, t, ms)`, `Anim::scramble(text, t, settle, seed)` (random signs settle into the text).
* `Anim::spinner(style, t)`: 12 styles (`Anim::spinner_styles()`): braille dots line circle moon pulse arc grow arrows clock box bounce.
* `Anim::bar(value, max, width)`, `Anim::countup(from, to, t, dur)`, `Anim::ease(p)`.
* `Anim::radar(t, turn_ms, w, h, blips)`: a sweep over a circle; blips are `"dx dy;dx dy"`. Used by `cnf scanup` and `airc scan`.
* The logo of the boot screen of cmf (assemble) has the same numbers in Java: `tests/anim_vectors.txt`.
