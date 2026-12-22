# Lesson: a frame for a terminal animation

1. `#import <anim>`.
2. Keep a time `t` in milliseconds that grows each loop.
3. Ask for the frame: `String f = Anim::spinner("dots", t);` or `Anim::typewriter(text, t, 100)`.
4. Write it yourself (`jout << "\r" << f;`) and sleep a little. The library never prints.
