**Settings files**

```
Ini c = Ini::parse(text);                         // [section] and name = value lines; # and ; are notes
c.get_int("screen", "width", 80)  c.get_bool("screen", "colour", false)  c.get("", "title", "?")
c.set("screen", "width", "100");  String file = c.text();
```
