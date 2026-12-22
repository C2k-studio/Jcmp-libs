# Lesson: read and make QR codes

1. Reading: `String t = Qr::scan(im.px, im.w, im.h, @ok);` and check `ok`.
2. Making: `Qr::make(text, level)` (see the test for how to read the dots).
