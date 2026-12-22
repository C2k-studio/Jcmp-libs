# Lesson: what changed between two texts

1. `#import <difflib>`; `String[] a = Difflib::lines(old); String[] b = Difflib::lines(new);`.
2. `String d = Difflib::unified(a, b, "a/f", "b/f", 3);` is a patch GNU `patch` accepts.
3. `Difflib::distance(a, b)` counts the changed lines.
