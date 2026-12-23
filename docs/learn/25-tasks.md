# 2.15 Things that run at the same time: spawn and await

For: someone new to the language. Subject: Language. Assumes: lesson 5.
Next: [26-channels](26-channels.md)

## Teach

1. Save the program as `tasks.jex`; it needs `#import <stdlib>`.
2. `async` before a function says it is meant to run on its own thread.
3. `spawn fetch(1)` starts it at once and gives a `Task<int>`; `await t` waits for the result.
4. Start two tasks, then await both: they run at the same time.

**Exercise:** Spawn ten tasks in a loop and add up their results.

## Read

A task is a function on its own thread. `spawn` does not wait; `await` does. While `a` and `b` run, the main program is free to do other work. There are limits in this first version: up to 6 parameters, whole numbers, `bool`, `char`, pointers and `double` as parameters; the result may not be a `String`, an array or a struct. A task must not throw out of its function. `await spawn f(5)` starts and waits at once.

## Show

```jex
#import <stdlib>

async int fetch(int x) { return x + 100; }

void main() {
    Task<int> a = spawn fetch(1);
    Task<int> b = spawn fetch(2);
    jout << await a << " " << await b << "\n";
    int r = await spawn fetch(5);
    jout << r << "\n";
}
```

Run it: `jexcmp 25-tasks.jex -o prog && ./prog`. The output is:

```text
101 102
105
```

The two tasks return 101 and 102 whatever order they finish in, because `await` takes each result. The last line starts a task and waits at once: 105.
