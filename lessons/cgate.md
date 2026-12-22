# Lesson: fetch a file with mirrors

1. `#import <cgate>`.
2. `bool ok = Cgate::get("https://a.org/f|https://b.org/f", "f", false);` tries the addresses in order.
3. For an index that changes rarely: `Cgate::fresh(spec, "index.txt", 3600)`.
4. Several files: `Cgate::get_many(specs, tos, 4, false)` gives the number that failed.
