# `<keymap>` — say what a key does by a name, so the player can change the keys

Version 0.1.2 · source: [`libs/keymap.j`](../libs/keymap.j) · license MPL-2.0

## Install and use

```
jex install keymap        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove keymap         # take it away
```

In your program:

```
#import <keymap>
```

Build: `jexcmp program.jex -o program`

## Guide

**Keys with names**

```
KeyMap k = KeyMap::make();
k.load("left = a, left\nquit = q, esc\n");
String act = k.action(Input::key());              // "left", "quit", or "" for a key that does nothing
```

## About (the header of the library)

```
keymap 0.1.1 -- say what a key does by a name, so the player can change the keys.   #import <keymap>   (license: MPL-2.0)
KeyMap k = KeyMap::make();
k.bind("left", 'a');  k.bind("left", 260);  k.bind("quit", 'q');      // 257 up 258 down 259 right 260 left (Input::key)
String act = k.action(Input::key());          // "" when the key does nothing
k.load("left = a, left\nquit = q, esc\n");     // lines "action = key, key"; keys: a letter or a digit, or up down left right enter esc space tab backspace comma
String file = k.text();                       // the same form, to save
```

## Example

File `examples/keymap.jex`; build and run it:

```
jexcmp examples/keymap.jex -o keymap && ./keymap
```

```jex
// keys with names: the game asks for actions, the player can change the keys in a text file
#import <stdlib>
#import <keymap>

fnv main() {
    KeyMap k = KeyMap::make();
    i64 bad = k.load("left = a, left\nright = d, right\nquit = q, esc\n");
    jout << "words not understood: " << bad << "\n";
    jout << "a      -> " << k.action(KeyMap::code("a")) << "\n";
    jout << "right  -> " << k.action(KeyMap::code("right")) << "\n";
    jout << "z      -> [" << k.action(KeyMap::code("z")) << "]\n";
    jout << "is quit: " << k.is("quit", 27) << "\n";
    k.bind("jump", KeyMap::code("space"));
    jout << "--- saved ---\n" << k.text();
}
```

What it prints:

```
words not understood: 0
a      -> left
right  -> right
z      -> []
is quit: true
--- saved ---
left = a, left
right = d, right
quit = q, esc
jump = space
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `KeyMap`

| field | type | what it is |
|---|---|---|
| `names` | `String[]` |  |
| `keys` | `i64[]` |  |

| call | gives | what it does |
|---|---|---|
| `KeyMap::make()` | `KeyMap` | an empty key map |
| `x.bind(String action, i64 key)` | `void` | let a key do an action |
| `x.action(i64 key)` | `String` | the action of a key ("" when it does nothing) |
| `x.is(String action, i64 key)` | `bool` | does this key do this action |
| `KeyMap::code(String name)` | `i64` | the key number of a name ("a", "left", "space", ...) |
| `KeyMap::name_of(i64 key)` | `String` | the name of a key number |
| `x.load(String text)` | `i64` | read lines  action = key, key ; gives how many words were not understood |
| `x.text()` | `String` | the map as such lines |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
