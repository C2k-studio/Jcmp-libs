# Lesson: colour dots in the terminal

1. `#import <screen>`; `Screen s = Screen::make(Term::cols(), (Term::rows() - 1) * 2);` (two dots in each cell).
2. `s.clear(0, 0, 0);` then `s.set(x, y, r, g, b);` for a dot, `s.line(...)`, `s.rect(...)`, `s.circle(...)`.
3. Effects on the whole picture: `s.glow(0.6);` (light spreads out of bright dots), `s.vignette(0.5);`, `s.scanlines(0.3);`.
4. Show it: `s.begin();` once to clear the terminal, `s.show();` for each picture, `s.end();` to give the colours back.
5. Take the text instead of printing it: `String t = s.frame();`.
