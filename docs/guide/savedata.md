**Save a game**

```
SaveData s = SaveData::make();
s.set_int("day", 12);  s.set("name", "Lan");  s.set_bool("rain", true);
bool ok = s.save("farm.save");                    // written to a .tmp file first, then renamed
SaveData t = SaveData::load("farm.save", @ok);    // ok false: there is no file
i64 day = t.get_int("day", 1);                    // the second number is used when the name is missing or not a number
```
Test of the five libraries below: `t683_game_libs`.
