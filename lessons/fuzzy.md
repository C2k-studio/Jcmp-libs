# Lesson: did you mean

1. `#import <fuzzy>`.
2. Put the valid words in a `String[]`.
3. `i64 k = Fuzzy::closest(typed, words, 2);`
4. When `k >= 0` say "did you mean `words[k]`?".
