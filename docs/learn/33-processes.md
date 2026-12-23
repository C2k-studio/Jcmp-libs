# Running other programs

For: someone new to the language. Subject: Language. Assumes: lesson 29.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Save the program as `run.jex`; it needs `#import <process>`.
2. `Process::sh("...")` runs a line with the shell and gives a `Result<Output, Error>`.
3. Open it with `switch`: `o.status` is the exit code, `o.out` what the program printed.
4. Change the second command to `exit 0` and say what is printed.

**Exercise:** Run `ls` on a folder that does not exist and print the status and the error text (`o.err`).

## Read

A tool often needs another tool: `git`, `tar`, a compiler. `<process>` starts the program and brings back everything: what it printed, what it printed as errors, and how it ended (`status` is the exit code: 0 means success; 127 means it could not be started; 128 + n means a signal killed it). A program that does not end can be stopped with the time limit of `Process::run`. Starting a program that you did not write is a risk: never put text from a stranger into the command line.

## Show

```jex
#import <stdlib>
#import <process>

void main() {
    switch Process::sh("echo hi | tr a-z A-Z") {
        Result::Ok(o): { jout << o.status << " [" << o.out.trim() << "]\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
    switch Process::sh("exit 3") {
        Result::Ok(o): { jout << "status " << o.status << "\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
}
```

Run it: `jexcmp 33-processes.jex -o prog && ./prog`. The output is:

```text
0 [HI]
status 3
```

`echo hi | tr a-z A-Z` prints `HI` and ends with status 0 (the library gives `HI` and a line end; `trim` takes the line end off). `exit 3` prints nothing and ends with status 3.
