**Keys with names**

```
KeyMap k = KeyMap::make();
k.load("left = a, left\nquit = q, esc\n");
String act = k.action(Input::key());              // "left", "quit", or "" for a key that does nothing
```
