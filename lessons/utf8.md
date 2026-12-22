# Lesson: count characters, not bytes

1. `#import <utf8>`.
2. `str s = "สวัสดี";` `s.len` is 18 bytes; `Utf8::len(s)` is 6 characters.
3. Cut by characters: `Utf8::slice(s, 1, 4)`.
4. Pad a table by columns, not characters: `Utf8::text_width(s)`.
5. A text from outside: `Utf8::valid(s)` first when it matters.
