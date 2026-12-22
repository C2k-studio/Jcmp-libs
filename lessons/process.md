# Lesson: run a program and read its answer

1. `#import <process>`; `String[] none = arr(1);`.
2. `Result<Output, Error> r = Process::run("ls", args, none, "", "", 0);`
3. `Output o = r.take();` then `o.status`, `o.out`, `o.err`.
4. Give a time limit (seconds) as the last argument when the program may hang.
