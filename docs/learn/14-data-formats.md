# 6.11 Data formats: MessagePack and CBOR

For: someone new to the language. Subject: Data formats. Assumes: lesson 6.
Next: [13-kernel-hardware](13-kernel-hardware.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Add a third key `"c"` with the value `true` and work out the new byte count before you run it.

## Read

Programs exchange data as bytes. MessagePack and CBOR are two compact binary formats (think JSON, but smaller and with real byte strings). Both libraries have a writer (`map(n)` then the keys and values, `array(n)` then the items) and a reader, and both can print any value as text (`show`, `diag`) so you can look inside. The value here is `{"a": 1, "b": [2, 3]}`. By hand: MessagePack writes a map of 2 as `82`, a one-letter text as `a1` + the letter, small numbers as themselves, an array of 2 as `92`: `82 a1 61 01 a1 62 92 02 03` is 9 bytes. CBOR writes a map of 2 as `a2`, a one-letter text as `61` + the letter, an array of 2 as `82`: `a2 61 61 01 61 62 82 02 03`, also 9 bytes (both tables are in the specifications; the tests of the libraries use their examples).

## Show

```jex
#import <stdlib>
#import <msgpack>
#import <cbor>

void main() {
    // the same value {"a": 1, "b": [2, 3]} in two binary formats
    MsgpackWriter m = Msgpack::writer();
    m.map(2);
    m.str("a");
    m.integer(1);
    m.str("b");
    m.array(2);
    m.integer(2);
    m.integer(3);
    String mb = m.take();
    CborWriter c = Cbor::writer();
    c.map(2);
    c.text("a");
    c.integer(1);
    c.text("b");
    c.array(2);
    c.integer(2);
    c.integer(3);
    String cb = c.take();
    jout << "msgpack " << mb.len << " bytes " << Msgpack::hex(mb) << " " << Msgpack::show(mb) << "\n";
    jout << "cbor " << cb.len << " bytes " << Cbor::hex(cb) << " " << Cbor::diag(cb) << "\n";
    m.free();
    c.free();
}
```

Run it: `jexcmp 14-data-formats.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
msgpack 9 bytes 82a16101a162920203 {"a": 1, "b": [2, 3]}
cbor 9 bytes a26161016162820203 {"a": 1, "b": [2, 3]}
```
