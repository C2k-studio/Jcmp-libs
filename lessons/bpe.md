# Lesson: turn text into numbers for a model

1. `#import <bpe>`; `Bpe t = Bpe::train(corpus, 300);`.
2. `i64[] ids = t.encode(text);` feeds the model.
3. `t.decode(ids)` turns the answer back into text.
4. `Fs::write_text("merges.txt", t.save());` keeps the vocabulary.
