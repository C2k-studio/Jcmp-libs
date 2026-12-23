# 2.16 Passing values between tasks: chan

For: someone new to the language. Subject: Language. Assumes: lesson 25.
Next: [27-defer](27-defer.md)

## Teach

1. Save the program as `chan.jex`.
2. `chan<int> jobs(2)` makes a channel that holds 2 numbers.
3. `jobs.send(7).wait()` puts a value in (it waits while the channel is full); `await jobs.recv()` takes one out as an `Option<int>`.
4. `jobs.close()` says no more values: `recv` then gives `None` when the channel is empty, which ends the loop.

**Exercise:** Send the numbers 1 to 5 and print their sum (work it out first).

## Read

Tasks should share by passing messages, not by sharing variables. A channel is a queue between them: the sender waits when it is full, the receiver waits when it is empty, and `close` lets the receiver know that the work is over. The value you receive is an `Option`, so "closed and empty" is a different thing from any number. (The waiting is a sleep of 1 ms between looks today; a scheduler will make it cheaper.)

## Show

```jex
#import <stdlib>

void main() {
    chan<int> jobs(2);
    jobs.send(7).wait();
    jobs.send(8).wait();
    jobs.close();
    int sum = 0;
    while true {
        Option<int> v = await jobs.recv();
        if v.is_none() { break; }
        sum += v.unwrap();
    }
    jout << sum << "\n";
}
```

Run it: `jexcmp 26-channels.jex -o prog && ./prog`. The output is:

```text
15
```

Two values go in (7 and 8), the channel is closed, and the loop reads until it gets `None`: 7 + 8 = 15.
