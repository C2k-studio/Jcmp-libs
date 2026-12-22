# Lesson: check that a backend draws the right picture

1. `#import <golden>`; draw a scene: `Golden::draw(@canvas, 0, 64, 48);`.
2. Read the dots the backend made.
3. Compare with `tests/golden/shapes_64x48.ppm`: `Golden::diff(dots, reference, 0)` must be 0.
4. A new backend: add its test next to `tests/golden_test.jex`.
