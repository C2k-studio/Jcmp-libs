# `<tasks>` — a function that runs on its own thread and gives a value (Task), and a queue between threads (Channel<T>)

Version 0.1.2 · source: [`libs/tasks.j`](../libs/tasks.j) · license MPL-2.0

## Install and use

```
jex install tasks        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove tasks         # take it away
```

In your program:

```
#import <tasks>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
tasks 0.1.2 -- a function that runs on its own thread and gives a value (Task), and a queue between threads (Channel<T>).   #import <cpu>  #import <tasks>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
int square(void^ arg) { int n = (int)arg; return n * n; }
Task t = Task::run(square, (void^)12);       // starts at once on a new thread
...other work...
int r = t.wait();                            // 144; waits if it is not ready; call it once. t.ready() tells without waiting.
Channel<int> c = Channel<int>::make();       // an unbounded queue; many writers and readers are fine
c.send(5);   int v = c.receive();            // receive() waits until a value comes, or returns the zero value when the channel is closed and empty
bool got; int w = c.try_receive(@got);       // never waits
c.close();   c.is_closed();                  // after close(), send() is ignored and receive() drains what is left
A task must not throw out of its function (catch inside). A Channel is a handle: copies of it share the queue.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Task`

| field | type | what it is |
|---|---|---|
| `blk` | `i64^` |  |
| `th` | `Thread` |  |
| `waited` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `Task::run(i64(void^)^ f, void^ arg)` | `Task` |  |
| `x.ready()` | `bool` |  |
| `x.wait()` | `i64` | the value of the function; waits for it |

### struct `Channel`

| field | type | what it is |
|---|---|---|
| `state` | `i64^` | [0] mutex, [1] closed |
| `items` | `T[]` |  |
| `head` | `i64^` | [0] index of the next item to read |

| call | gives | what it does |
|---|---|---|
| `Channel::make()` | `Channel<T>` |  |
| `x.send(T v)` | `void` |  |
| `x.try_receive(bool^ got)` | `T` |  |
| `x.receive()` | `T` |  |
| `x.close()` | `void` |  |
| `x.is_closed()` | `bool` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `task_main(void^ arg)` | `void` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
