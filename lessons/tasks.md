# Lesson: do two things at once

1. `#import <tasks>`; mark the function `async` and give it whole-number arguments.
2. `Task<int> a = spawn work(1);` starts it.
3. `int r = await a;` waits for the answer.
4. Between threads use a channel: `chan<int> c(16);`.
