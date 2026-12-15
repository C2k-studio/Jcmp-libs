# Lesson: a sound for your animation

1. `#import <animsfx>`
2. Play a sound when something happens: `Sfx::play("target_acquired");` (a hit), `Sfx::play("radar_ping");` (the end of a scan).
3. "If the check finds a file, make a sound": `if Sfx::found(path) { ... }`
4. In a plain terminal the sound is the bell (`BEL`), in the app cmf a real tone. `cmf set bell off` turns the bell of the app off.
5. See all of them: `jexcmp examples/animsfx_demo.jex -o demo && ./demo` plays each one with its name.
