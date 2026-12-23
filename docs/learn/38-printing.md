# 1.7 What jout prints for each type

For: someone new to the language. Subject: Language. Assumes: lesson 2.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Save the program as `printing.jex`.
2. Work out the first line by hand: the area of a circle of radius 2 with 3.14159, the whole part, and the `float` 0.5.
3. Run it: the first run shows two streams, the output and the error text; run `./prog 2>/dev/null` to see only the output.
4. Change the pointer to `@x` of a variable and see an address.

**Exercise:** Print a `double` of 1.0 / 3.0 and say how many digits you see.

## Read

`jout` knows the type of what you give it. A whole number prints as digits; a `float` or a `double` prints with six decimals (`12.566360`); a `bool` prints as `true` or `false`; a pointer prints as `0x` and its address in hex (`null` is `0x0`), and `(i64)p` prints the same address as a number. `nl` is a new line, the same as `"\n"`. `jerr` prints like `jout` but to the standard error: when a program runs as `program > result.txt` the results go to the file and the messages of `jerr` still appear on the screen. Keep results on `jout` and warnings and problems on `jerr`, so that another program can read your output.

## Show

```jex
void main() {
    double r = 2.0;
    float half = 0.5;
    double area = 3.14159 * r * r;
    int whole = (int)area;
    jout << area << " " << whole << " " << half << "\n";
    bool ok = 3 > 2;
    int^ p = null;
    jout << ok << " " << p << nl;
    jout << (i64)p << "\n";
    jerr << "this line goes to the error output\n";
}
```

Run it: `jexcmp 38-printing.jex -o prog && ./prog`. The output is:

```text
12.566360 12 0.500000
true 0x0
0
```

The area is 3.14159 * 2 * 2 = 12.56636, printed with six decimals `12.566360`; the whole part is 12; the `float` half is `0.500000`. The `bool` is `true`, the null pointer `0x0` and as a number `0`. The sentence for `jerr` is on the other stream and is not in the output block.
