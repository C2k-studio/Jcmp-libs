# Lesson: check that a file arrived whole

1. `#import <checksum>`.
2. `i64 c = Checksum::crc32(text);` and compare it with the number the sender gave.
3. For a big file read pieces and go on: `part = Checksum::crc32_update(part, piece);` (start `part` at 0).
4. Show it: `Checksum::hex(c, 8)`.
