# Lesson: a picture from the camera

1. `#import <camera>`; it works inside the app cmf only (the camera belongs to the app).
2. Ask once: `if !Camera::allowed() { if !Camera::ask() { return; } }`. The app shows the question of Android.
3. Take a picture: `Result<Frame, Error> r = Camera::grab("back", 320, 240);` and read it with `switch r { Result::Ok(f): { ... } Result::Err(e): { jout << e.message; } }`.
4. `f.w`, `f.h` are the real size; `f.dot(x, y)` is a dot as 0xAARRGGBB; `f.grey()` gives a `Gray` for `<vision>` (find faces, edges, a QR code with `<qr>`).
5. A front camera is not mirrored: `f.mirror()` if you show it like a mirror.
