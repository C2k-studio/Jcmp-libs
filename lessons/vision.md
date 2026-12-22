# Lesson: finding a shape in a picture

1. `#import <vision>` and make a grey picture: `Gray g = Gray::from_rgba(px, w, h);` (`px` = the dots of a picture, 4 bytes a dot).
2. Look at it: `g.mean()` is how bright it is, `g.otsu()` the grey that parts the dark from the light, `g.edges()` a picture of the borders.
3. A cascade says what to look for. It is a small text (`cascade 8 8` ... `stage` ... `weak` ...): `Cascade c = Cascade::parse(text);` and `c.error` is "" when it is good.
   A real face cascade comes from OpenCV: `python3 tools/cv_cascade_to_text.py haarcascade_frontalface_default.xml > face.txt`.
4. Search: `Rects found = c.detect(@g, 1.2, 3, 24);` (the size grows by 1.2 each round, a box needs 3 neighbours, the smallest window is 24). Each box is `found.x[i] found.y[i] found.w[i] found.h[i]`.
5. See it: `Vision::draw_box` is `g.draw_box(x, y, w, h, 255)`, then `g.to_rgba()` for a picture file.
6. A big picture is slow: `g.resize(160, 120)` first, and multiply the boxes back.
7. The camera: `#import <camera>`, `Camera::grab("back", 320, 240)` gives a `Frame`; `f.grey()` is the `Gray` of step 1.
