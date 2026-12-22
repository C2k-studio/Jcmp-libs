# Lesson: read a picture

1. `bool ok; Image im = Png::decode(bytes, @ok);`
2. If `ok`, the dots are in `im.px`, 4 bytes each.
