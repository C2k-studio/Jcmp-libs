# Lesson: read a settings file

1. `Ini c = Ini::parse(text);`
2. `c.get_int("screen", "width", 40)`.
3. `c.set(...)` then `Fs::write_text(path, c.text())`.
