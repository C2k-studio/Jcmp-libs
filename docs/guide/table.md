**Tidy columns**

```
Table t = Table::make("name", "price", "left", "", "", "");
t.row("turnip", "35", "7", "", "", "");   t.right(1);   jout << t.render();
```
Up to six columns, as wide as the longest text; Thai and other UTF-8 text is measured in characters.
