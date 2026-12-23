# 1.5 Reading input: jin

For: someone new to the language. Subject: Language. Assumes: lesson 2.
Next: [37-number-types](37-number-types.md)

## Teach

1. Save the program as `input.jex` and run it; type `Ann 31`, a new line, `1.75`, a new line and `xyz`.
2. `jin >> name >> age;` reads two words: what is read follows the type of the variable (a word for a `char` array, a whole number for an `int`).
3. `jin >> height;` reads a decimal number for a `double`.
4. The last `jin >> n;` gets `xyz`, which is not a number: the program throws text that `catch` takes.

**Exercise:** Give the input `Bo 7`, a new line and `2`, a new line and `5`: what is printed?

## Read

`jin` reads words separated by spaces or new lines, and it reads *into the type of the variable*: so `int` wants digits, `double` wants a decimal number, a `char` array takes a word (a longer word is cut). Bad input is not hidden: it throws text (`invalid input`, `number out of range`, `end of input`) that a `try`/`catch` can take. A tool should read what it needs, check it, and say what was wrong. For a whole line or one key use the library `read`.

Input: `Ann 31\n1.75\nxyz\n`

## Show

```jex
void main() {
    int age;
    char name[16];
    double height;
    jin >> name >> age;
    jin >> height;
    jout << name << " is " << age << "\n";
    jout << height << "\n";
    int n;
    try { jin >> n; } catch (e) { jout << "not a number: " << e << "\n"; }
}
```

Run it: `jexcmp 36-input.jex -o prog && ./prog`. The output is:

```text
Ann is 31
1.750000
not a number: invalid input: a whole number was expected, but found 'x'
```

`Ann` and `31` go to `name` and `age`; the next number 1.75 is printed with six decimals (`1.750000`). The text `xyz` is not a whole number: the catch prints the reason that `jin` gave.
