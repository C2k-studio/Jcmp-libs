# 4.1 Strings in depth

For: someone new to the language. Subject: Language. Assumes: lesson 2.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Save the program as `strings.jex`.
2. `String b = a;` is a separate copy: `b.push('d')` does not change `a`.
3. In a text, `{x}` and `{x + 1}` put a value in; `{{` and `}}` are the braces themselves.
4. Work out the five lines by hand (the length in bytes of the Thai word is 18, its characters 6), then run.

**Exercise:** Split `"one two three"` at the space and print the last part.

## Read

A `String` is text that grows; it is UTF-8, so `len` counts bytes and `s[i]` is a byte, while `count()` counts characters (the Thai word has 6 characters in 18 bytes). `find` gives a place or -1, `slice(from, to)` leaves the end out, `split(sep)` gives a list and `join(sep)` joins a list back. Most methods (`trim`, `upper`, `replace`, `contains`, `starts_with`) work on a variable and give a new String; `to_int()` of text that is not a number throws. A String made by an expression is freed by the compiler at the end of the statement; one that is a field of a struct or a global you free yourself. A new String may not be made on the right of `&&` or `||`: put it in a variable first.

## Show

```jex
void main() {
    String a = "abc";
    String b = a;
    b.push('d');
    String c = a + "-" + b;
    jout << c << " " << c.len << " " << c[0] << "\n";
    jout << c.find("-") << " " << c.slice(2, 5) << "\n";
    int x = 5;
    String name = "Jao";
    jout << "x = {x}, next = {x + 1}, hi {name}! {{braces}}\n";
    String t = "  Hello  ";
    String u = t.trim();
    String up = u.upper();
    String rep = up.replace("L", "l");
    jout << "[" << rep << "] " << rep.contains("ll") << " " << rep.starts_with("HE") << "\n";
    String csv = "a,b,c";
    String[] parts = csv.split(",");
    String n = "42";
    jout << parts.len << " " << parts.join("+") << " " << n.to_int() + 1 << "\n";
    String th = "สวัสดี";
    jout << th.len << " " << th.count() << "\n";
}
```

Run it: `jexcmp 53-strings.jex -o prog && ./prog`. The output is:

```text
abc-abcd 8 a
3 c-a
x = 5, next = 6, hi Jao! {braces}
[HEllO] true true
3 a+b+c 43
18 6
```

`c` is `abc-abcd`: 8 bytes, first letter `a`. The `-` is at 3; `slice(2, 5)` is `c-a`. The text with `{x}` becomes `x = 5, next = 6, hi Jao! {braces}`. `trim`, `upper`, `replace` give `HEllO`; it contains `ll` and starts with `HE`. `a,b,c` splits into 3 parts that join as `a+b+c`; `"42".to_int() + 1` is 43. The Thai word is 18 bytes and 6 characters.
