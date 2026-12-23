# Files: write, read, check, remove

For: someone new to the language. Subject: Language. Assumes: lesson 20.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Save the program as `files.jex`; run it in a folder where you may write.
2. `Fs::write_text` makes the file, `Fs::append_text` adds to the end.
3. `Fs::read_lines` returns a `Result`: open it with `switch`.
4. Remove the file and ask `Fs::exists` again; then read a file that does not exist and see the `Err` case.

**Exercise:** Write 3 lines with `append_text` in a loop and read them back with `read_lines`.

## Read

Anything that touches the outside world can fail (no such file, no permission), so the file calls give a `Result` (or the answer directly when it cannot fail, like `Fs::exists`). The file here is 12 bytes (`hello\nworld\n`) plus 5 (`again`) = 17; read as lines it is 3 lines, the last without a line end. `Fs::size` is also a `Result` (the file may be gone): `.unwrap()` takes the number when you know it is there. Folders work the same way (`Dir::make`, `Dir::list`), and `Env::get` gives an `Option` because a variable may be missing.

## Show

```jex
#import <stdlib>

void main() {
    String path = "learn-29.tmp";
    Fs::write_text(path, "hello\nworld\n");
    Fs::append_text(path, "again");
    jout << Fs::exists(path) << " " << Fs::size(path).unwrap() << "\n";
    switch Fs::read_lines(path) {
        Result::Ok(lines): { jout << lines.len << " " << lines[0] << " " << lines[2] << "\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
    Fs::remove(path);
    jout << Fs::exists(path) << "\n";
    switch Fs::read_text("no-such-file.txt") {
        Result::Ok(t): { jout << "found\n"; }
        Result::Err(e): { jout << "not found\n"; }
    }
}
```

Run it: `jexcmp 29-files.jex -o prog && ./prog`. The output is:

```text
true 17
3 hello again
false
not found
```

The file exists and is 17 bytes. It has 3 lines: the first is `hello`, the last `again`. After `Fs::remove` it no longer exists. Reading a file that is not there takes the `Err` branch.
