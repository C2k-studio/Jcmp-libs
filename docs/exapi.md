# exapi: the app exshell from your program

Ask the app of exshell to do things: notify, clipboard, open files, play sound, read the battery, run tools. Needs the app exshell 0.1.89 or newer.

```
jex lib install exapi
```

```
#import <exapi>

fn main() {
    if !Ex::inside() { jout << "run me in exshell" << nl; return 1; }
    Ex::system("ex update -n");              // like system() of C
    Ex::notify("done", "the build passed");
    Ex::copy("hello");
    Ex::vibrate(200);
    jout << Ex::battery() << "%" << nl;

    ExResult r = Ex::send("jearlink -ntf test");
    if r.missing { jout << "get it: " << r.hint << nl; }
    else { jout << r.text; }
    return 0;
}
```

| Call | What it does | It gives |
|---|---|---|
| `Ex::inside()` | is this exshell | bool |
| `Ex::version()` | the version of the app | String |
| `Ex::toast(text)`, `Ex::notify(title, text)` | tell the person | bool |
| `Ex::copy(text)`, `Ex::paste()` | the clipboard (only while exshell is in front) | bool, String |
| `Ex::open(x)`, `Ex::share(file)`, `Ex::share_text(text)` | other apps | bool |
| `Ex::pick("image")` or `("file")` | the person chooses | the path of a copy, `""` for nothing |
| `Ex::apps()`, `Ex::launch(name)`, `Ex::call(number)`, `Ex::apk(file)` | apps, dialler, installer | String, bool |
| `Ex::play(file)`, `Ex::pause()`, `Ex::resume()`, `Ex::stop()` | sound | bool |
| `Ex::battery()`, `Ex::charging()` | the battery | percent (-1 unknown), bool |
| `Ex::torch(on)`, `Ex::vibrate(ms)` | the phone | bool |
| `Ex::tab(command)` | a new session | bool |
| `Ex::set(key, value)`, `Ex::get(key)`, `Ex::awake(on)` | settings (`ex setting list`) | bool, String |
| `Ex::exit_app()` | close the app | bool |
| `Ex::system(command)`, `Ex::output(command)` | run in the shell | exit code, what it printed |
| `Ex::send("tool args")` | find an installed tool and run it | `ExResult`: `ok`, `missing`, `text`, `hint` |
| `Ex::request(words)` | any word of the app (`ex api`) | `ExResult` |

A call that the app refuses gives `false` (or `""`); `Ex::request` tells why in `text`. No app can shut a phone down or restart it without root.
