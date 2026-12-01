# Utility libraries (0.1.0): ease, astar, url, args, timer, table, digest, noise, glob, savedata, keymap, tween, dialog, ansi, lists, ini, template, bigint, ring, uuid

Small libraries that games and command-line tools need again and again. Each one is one file: `jex lib install NAME`, then `#import <NAME>`.
Every example below is in the test `t681_libs_batch` of the compiler, so it compiles and gives the shown answers.

## ease: how a value moves

```
double v = Ease::out_cubic(t);              // t runs 0 .. 1 (time); v runs 0 .. 1 (how far)
double x = Ease::lerp(10.0, 50.0, v);       // 10 + (50 - 10) * v
```
Curves: `linear`, `in_quad`, `out_quad`, `in_out_quad`, `in_cubic`, `out_cubic`, `in_out_cubic`, `in_sine`, `out_sine`, `in_out_sine`, `out_back`, `in_bounce`, `out_bounce`, `out_elastic`.
`in_` starts slow, `out_` ends slow. Use them to slide a menu, grow a crop, or make a coin bounce.

## astar: the shortest way around walls

```
i64[] way = Astar::path(blocked, w, h, startx, starty, goalx, goaly);   // places y * w + x; empty when there is no way
```
`blocked` has `w * h` numbers (0 free, anything else a wall). The walk is 4 directions. For a villager that walks to the well.

## url: take an address apart

```
Url u = Url::parse("https://example.com:8080/a/b?x=1&y=two%20words#top");
u.scheme  u.host  u.port (-1 when missing)  u.path  u.query  u.fragment
u.param("y")                         // "two words"
Url::encode("a b&c")  Url::decode("a%20b")
```

## args: the command line of a tool

```
Args a = Args::parse(Env::args());
bool v = a.flag("-v");  String out = a.value("-o", "a.out");  i64 n = a.number("-n", 10);
a.words                               // the plain words that are left
```
Ask for the options (`value`, `number`) before you read `words`.

## timer: stopwatch, countdown, every

```
Stopwatch s = Stopwatch::start();  i64 ms = s.ms();
Countdown c = Countdown::make(1500);  if c.done() { ... }
Every e = Every::make(100);  if e.tick() { ... }      // once per 100 ms
```
Monotonic time: the clock of the phone changing does not disturb it.

## table: tidy columns

```
Table t = Table::make("name", "price", "left", "", "", "");
t.row("turnip", "35", "7", "", "", "");   t.right(1);   jout << t.render();
```
Up to six columns, as wide as the longest text; Thai and other UTF-8 text is measured in characters.

## digest: MD5 and SHA-1

```
Md5::hex("abc")    // 900150983cd24fb0d6963f7d28e17f72
Sha1::hex("abc")   // a9993e364706816aba3e25717850c26c9cd0d89d
```
Old hashes, for checking files, ETags, git names and the WebSocket handshake. Not for passwords or secrets: use `Sha256` from stdlib.

## noise: smooth random values

```
Noise n = Noise::make(42);
double h = n.at(x * 0.1, y * 0.1);        // 0 .. 1; the same seed gives the same world on every phone
double f = n.fbm(x * 0.05, y * 0.05, 4);  // 4 layers: hills with small bumps
```
For land height, clouds, water and wobble. Test: `t682_noise_glob`.

## glob: does a name fit a pattern

```
Glob::matches("*.jex", "main.jex")           // true     * any text, ? one character, [a-c] / [!a-c] one of
```

## savedata: save a game

```
SaveData s = SaveData::make();
s.set_int("day", 12);  s.set("name", "Lan");  s.set_bool("rain", true);
bool ok = s.save("farm.save");                    // written to a .tmp file first, then renamed
SaveData t = SaveData::load("farm.save", @ok);    // ok false: there is no file
i64 day = t.get_int("day", 1);                    // the second number is used when the name is missing or not a number
```
Test of the five libraries below: `t683_game_libs`.

## keymap: keys with names

```
KeyMap k = KeyMap::make();
k.load("left = a, left\nquit = q, esc\n");
String act = k.action(Input::key());              // "left", "quit", or "" for a key that does nothing
```

## tween: a value that moves over time

```
Tween t = Tween::make(0.0, 100.0, 500);  t.curve = 2;      // slow end
t.step(dt_ms);  x = t.value();  if t.done() { ... }
t.back_and_forth(true);                                    // for ever: blink, float
```

## dialog: talks with choices

```
== start
Lan: Good morning!
> Yes -> thanks
> Bye -> end
== thanks
Lan: You are kind.
```
`Dialog::parse(text)`, `d.go("start")`, `d.lines`, `d.choices`, `d.choose(i)`, `d.over()`, and `d.check()` names the first choice that goes to a missing place.

## ansi: colours, cursor, bar and questions

```
jout << Ansi::green("ok") << " " << Ansi::bar(37, 100, 20) << "\n";
bool y = Ansi::yes("Save the game?", true);
i64 n = Ansi::choose("Where?", "farm|river|market");
```

## lists: the things done to a list again and again

```
i64[] a = Lists::range(1, 6);                     // 1 2 3 4 5
Lists::sum(a)  Lists::min(a)  Lists::max(a)  Lists::average(a)
Lists::index_of(a, 3)  Lists::has(a, 3)  Lists::count(a, 3)
Lists::reverse(a);  Lists::shuffle(a, 42);        // in place; the same seed, the same order
i64[] u = Lists::unique(a);  i64 at = Lists::search(sorted, 7);
String s = Lists::join(words, ", ");  Lists::join_ints(a, " ");
```
Test of the six libraries below: `t684_general_libs`.

## ini: settings files

```
Ini c = Ini::parse(text);                         // [section] and name = value lines; # and ; are notes
c.get_int("screen", "width", 80)  c.get_bool("screen", "colour", false)  c.get("", "title", "?")
c.set("screen", "width", "100");  String file = c.text();
```

## template: fill `{name}` places

```
Template t = Template::make();  t.set("name", "Lan");
String out = t.fill(form);                        // form comes from a file; a name without a value stays
String miss = t.missing(form);                    // the first name that has no value
```
In a text written inside the program, `{x}` is filled by the compiler: write `{{x}}` to keep the braces.

## bigint: whole numbers of any length (0 and up)

```
BigInt f = BigInt::from(1);
for i in 1..31 { f = f.mul(BigInt::from(i)); }
jout << f.text() << "\n";                         // 265252859812191058636308480000000
```
`parse`, `add`, `sub` (0 when the answer would be below 0), `mul`, `div_small(d, @rest)`, `compare`, `digits`.

## ring: the newest N things

```
Ring<String> log = Ring<String>::make(100);  log.push("door open");
log.size()  log.at(0)  log.newest()  log.full()  log.clear()
```

## uuid: random identifiers

```
String id = Uuid::v4();   Uuid::from_seed(42)   Uuid::valid(id)
```
