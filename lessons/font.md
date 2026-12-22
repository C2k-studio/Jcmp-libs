# Lesson: real text

1. `#import <font>`; open a TrueType file: `Font f; f.init(); f.open("/system/fonts/Roboto-Regular.ttf");` and for Thai `f.add("/system/fonts/NotoSansThai-Regular.ttf");`.
2. Give it a folder for the pictures of the letters: `f.cache("cache");` (each letter is made once as a small PNG).
3. Draw on any `Canvas2d`: `double right = f.draw(c, 20.0, 40.0, "Hello", 24.0, 0xffffffff);` (x, y of the top of the line, the size in dots, the colour).
4. Measure: `f.width("Hello", 24.0)`, `f.height(24.0)`.
5. Only TrueType files with `glyf` outlines are read (not CFF / OpenType with PostScript outlines).
