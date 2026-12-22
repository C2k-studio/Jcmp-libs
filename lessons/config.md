# Lesson: settings that the user can change

1. `Config c = Config::make("MYAPP");` and a default for every name.
2. `c.load_ini(Fs::read_text("app.ini").take());` for a file.
3. `c.load_env();` and `c.load_args(Env::args());`.
4. Read: `c.get_int("screen.width", 80)`.
5. `c.dump()` shows where each value came from.
