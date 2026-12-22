# Lesson: take a picture of a drawing without a screen

1. `#import <softcanvas>`; `SoftCanvas sc; sc.make(400, 300);`.
2. `sc.begin(); sc.clear(0xFF202020); sc.rect(10.0, 10.0, 100.0, 50.0, 0xFFFF8800); sc.end();`
3. `sc.save_ppm("shot.ppm");` and open the file with any viewer.
4. Read a pixel in a test: `sc.get(20, 20)`.
5. `sc.free();`
