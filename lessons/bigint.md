# Lesson: numbers bigger than 64 bits

1. `#import <bigint>`; `BigInt a = BigInt::parse("123456789012345678901234567890");`
2. `BigInt s = a.add(@b);` (a pointer: write @ before the other number).
3. `s.text()` is the number as text.
4. A BigInt frees itself at the end of its block.
