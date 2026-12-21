# `<template>` — fill the {name} places of a text

Version 0.1.2 · source: [`libs/template.j`](../libs/template.j) · license MPL-2.0

## Install and use

```
jex install template        # fetch it (once)
jex list              # every library; a * marks the ones installed
jex remove template         # take it away
```

In your program:

```
#import <template>
```

Build: `jexcmp program.jex -o program`

## Guide

**Fill `{name}` places**

```
Template t = Template::make();  t.set("name", "Lan");
String out = t.fill(form);                        // form comes from a file; a name without a value stays
String miss = t.missing(form);                    // the first name that has no value
```
In a text written inside the program, `{x}` is filled by the compiler: write `{{x}}` to keep the braces.

## About (the header of the library)

```
template 0.1.2 -- fill the {name} places of a text.   #import <template>   (license: MPL-2.0)
using Template;   // the short form: then write the calls without Template::   (the full form Template::name(...) always works)
Template t = Template::make();
t.set("name", "Lan");  t.set_int("gold", 35);
t.fill("Hello {name}, you have {gold} coins. {unknown} {{kept}}")
-> "Hello Lan, you have 35 coins. {unknown} {kept}"       // a name without a value stays; {{ and }} give one brace
String miss = t.missing(text);       // the first {name} that has no value ("" when all have)
A text written in the program itself with {x} in it is filled by the compiler: give a template as data (a file, or "{{name}}" in code).
```

## Example

File `examples/template.jex`; build and run it:

```
jexcmp examples/template.jex -o template && ./template
```

```jex
// fill the {name} places of a text (a text from a file; inside the program {{x}} keeps the braces)
#import <stdlib>
#import <template>

fnv main() {
    String form = "Dear {{name}}, you have {{gold}} coins. Bye, {{sender}}";
    Template t = Template::make();
    t.set("name", "Lan");
    t.set_int("gold", 120);
    jout << t.fill(form) << "\n";
    jout << "without a value: " << t.missing(form) << "\n";
}
```

What it prints:

```
Dear Lan, you have 120 coins. Bye, {sender}
without a value: sender
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Template`

| field | type | what it is |
|---|---|---|
| `key` | `String[]` |  |
| `val` | `String[]` |  |

| call | gives | what it does |
|---|---|---|
| `x.free()` | `void` |  |
| `Template::make()` | `Template` | a template with no values |
| `x.find(String name)` | `i64` | the number of a name, -1 when it has no value |
| `x.set(String name, String value)` | `void` | give a name its text |
| `x.set_int(String name, i64 value)` | `void` | give a name a number |
| `x.fill(String text)` | `String` | the text with every {name} replaced; names without a value stay |
| `x.missing(String text)` | `String` | the first name of the text that has no value |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
