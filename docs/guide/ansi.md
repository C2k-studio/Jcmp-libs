**Colours, cursor, bar and questions**

```
jout << Ansi::green("ok") << " " << Ansi::bar(37, 100, 20) << "\n";
bool y = Ansi::yes("Save the game?", true);
i64 n = Ansi::choose("Where?", "farm|river|market");
```
