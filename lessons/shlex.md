# Lesson: build a command line safely

1. `#import <shlex>`.
2. Words to a line: `String line = Shlex::join(words);`.
3. A line to words: `bool ok; String[] w = Shlex::split(line, @ok);` and check `ok`.
