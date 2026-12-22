# `<exapi>` — exapi

Version 0.1.7 · source: [`libs/exapi.j`](../libs/exapi.j) · license MPL-2.0

## Install and use

```
jex install exapi        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove exapi         # take it away
```

In your program:

```
#import <exapi>
```

Build: `jexcmp program.jex -o program`

## Guide

Ask the app of cmf to do things: notify, clipboard, open files, play sound, read the battery, run tools. Needs the app cmf 0.1.89 or newer.

```
jex install exapi
```

```
#import <exapi>

fn main() {
    if !Ex::inside() { jout << "run me in cmf" << nl; return 1; }
    Ex::system("cnf update -n");              // like system() of C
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
| `Ex::inside()` | is this cmf | bool |
| `Ex::version()` | the version of the app | String |
| `Ex::toast(text)`, `Ex::notify(title, text)` | tell the person | bool |
| `Ex::copy(text)`, `Ex::paste()` | the clipboard (only while cmf is in front) | bool, String |
| `Ex::open(x)`, `Ex::share(file)`, `Ex::share_text(text)` | other apps | bool |
| `Ex::pick("image")` or `("file")` | the person chooses | the path of a copy, `""` for nothing |
| `Ex::apps()`, `Ex::launch(name)`, `Ex::call(number)`, `Ex::apk(file)` | apps, dialler, installer | String, bool |
| `Ex::play(file)`, `Ex::pause()`, `Ex::resume()`, `Ex::stop()` | sound | bool |
| `Ex::battery()`, `Ex::charging()` | the battery | percent (-1 unknown), bool |
| `Ex::torch(on)`, `Ex::vibrate(ms)` | the phone | bool |
| `Ex::tab(command)` | a new session | bool |
| `Ex::set(key, value)`, `Ex::get(key)`, `Ex::awake(on)` | settings (`cnf setting list`) | bool, String |
| `Ex::exit_app()` | close the app | bool |
| `Ex::system(command)`, `Ex::output(command)` | run in the shell | exit code, what it printed |
| `Ex::send("tool args")` | find an installed tool and run it | `ExResult`: `ok`, `missing`, `text`, `hint` |
| `Ex::request(words)` | any word of the app (`cnf api`) | `ExResult` |

A call that the app refuses gives `false` (or `""`); `Ex::request` tells why in `text`. No app can shut a phone down or restart it without root.

## About (the header of the library)

```
exapi 0.1.6: what the app cmf can do, for your programs:  #import <exapi>  then  Ex::notify("done", "the build passed");
Needs jexcmp 1.2.41.4 or newer, and the app cmf 0.1.89 or newer.
The app listens on a socket in its own folder (the variable CMF_API): only the programs of cmf can reach it, in a screen program and in
the background alike. Outside cmf every call answers that there is no app (Ex::inside() is false).

Ex::toast(text)  Ex::notify(title, text)  Ex::copy(text)  Ex::paste()  Ex::vibrate(ms)  Ex::torch(on)  Ex::battery()  Ex::charging()  Ex::sysinfo()
Ex::open(file or link)  Ex::share(file)  Ex::share_text(text)  Ex::pick("image" or "file")  Ex::apk(file)  Ex::apps()  Ex::launch(name)
Ex::call(number)  Ex::play(file)  Ex::pause()  Ex::resume()  Ex::stop()  Ex::tab(command)  Ex::set(key, value)  Ex::get(key)
Ex::awake(on)  Ex::exit_app()  Ex::version()  Ex::system(command)  Ex::output(command)  Ex::send("TOOL ARGS")  Ex::request(words)

License: MPL-2.0
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `ExResult`

| field | type | what it is |
|---|---|---|
| `ok` | `bool` | the call did what was asked |
| `missing` | `bool` | send: there is no such tool |
| `text` | `String` | what the app or the tool said |
| `hint` | `String` | send: how to get a missing tool |

### struct `Ex`

| call | gives | what it does |
|---|---|---|
| `Ex::inside()` | `bool` | is this program running in cmf (is the app there to be asked) |
| `Ex::request(String[] words)` | `ExResult` | one request to the app: the words, and what came back. The protocol: the words parted by a zero byte, then the end of the sending side; the answer is one letter (0 done, 1 not done) and a text. |
| `Ex::ask1(String a)` | `ExResult` | a request of one, two or three words |
| `Ex::ask2(String a, String b)` | `ExResult` |  |
| `Ex::ask3(String a, String b, String c)` | `ExResult` |  |
| `Ex::version()` | `String` |  |
| `Ex::toast(String text)` | `bool` |  |
| `Ex::notify(String title, String text)` | `bool` |  |
| `Ex::copy(String text)` | `bool` |  |
| `Ex::paste()` | `String` |  |
| `Ex::vibrate(i64 ms)` | `bool` |  |
| `Ex::torch(bool on)` | `bool` |  |
| `Ex::battery()` | `i64` | the battery in percent, -1 when it is not known |
| `Ex::charging()` | `bool` |  |
| `Ex::sysinfo()` | `String` | what a shell may not read on Android: "key value" lines: battery_pct plugged battery_temp_c10 voltage_mv health thermal_status power_save uptime_ms awake_ms disk PATH TOTAL FREE (empty outside the app, or in an old app) |
| `Ex::open(String what)` | `bool` |  |
| `Ex::share(String file)` | `bool` |  |
| `Ex::share_text(String text)` | `bool` |  |
| `Ex::pick(String kind)` | `String` | the person chooses a file on the phone: the path of a copy of it, "" when nothing was chosen |
| `Ex::apk(String file)` | `bool` |  |
| `Ex::apps()` | `String` |  |
| `Ex::launch(String name)` | `bool` |  |
| `Ex::call(String number)` | `bool` | opens the dialler; it does not call by itself |
| `Ex::wifi()` | `ExResult` | the WiFi networks around, one line each: SSID\|BSSID\|level dBm\|frequency MHz\|capabilities (the app asks for the location the first time) |
| `Ex::play(String file)` | `bool` |  |
| `Ex::pause()` | `bool` |  |
| `Ex::resume()` | `bool` |  |
| `Ex::stop()` | `bool` |  |
| `Ex::tab(String command)` | `bool` |  |
| `Ex::popup(String command)` | `bool` | a new session in a floating window over the terminal (cmf 0.1.113 or newer); the command may be empty |
| `Ex::set(String key, String value)` | `bool` |  |
| `Ex::get(String key)` | `String` |  |
| `Ex::awake(bool on)` | `bool` |  |
| `Ex::exit_app()` | `bool` |  |
| `Ex::system(String command)` | `i64` | a command of the shell, like system() of C: it runs in jsh on this terminal; the result is its exit code |
| `Ex::output(String command)` | `String` | what a command of the shell prints |
| `Ex::send(String line)` | `ExResult` | "TOOL ARGUMENTS": the tool is looked for among the installed programs and run; what it printed (also its errors) comes back. A tool that is not there: missing, with the command that gets it. |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `ex_result(bool ok, String text)` | `ExResult` |  |
| `ex_words(String line)` | `String[]` | the words of a line: spaces part them, "..." and '...' keep spaces together |
| `ex_path(String name)` | `String` | the whole path of a file, also for the drive names of jsh (u:/...); the name itself when it cannot be opened, and links stay links |
| `ex_shell()` | `String` | the shell: jsh of the PATH, else the one of the system |
| `ex_find(String name)` | `String` | the file of a program of the PATH, "" when there is none |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

What the app cmf can do, for your programs: a toast, a notification, the clipboard, share, open, battery, the shell and more, over the socket in the app folder (`CMF_API`). Outside cmf every call answers that there is no app.

## The first minute

```
#import <exapi>
if Ex::inside() { Ex::toast("hello from jex"); }
```

## The calls you need

| call | what it does |
|---|---|
| `Ex::inside()` | true when the app is there |
| `Ex::toast(text)` `Ex::notify(title, text)` | a message |
| `Ex::copy(text)` `Ex::paste()` | the clipboard |
| `Ex::battery()` `Ex::charging()` `Ex::sysinfo()` | the state of the phone |
| `Ex::open(what)` `Ex::share(file)` `Ex::share_text(text)` `Ex::pick(kind)` | files and links |
| `Ex::apps()` `Ex::launch(name)` `Ex::apk(file)` | applications |

## Mistakes that people make

* Outside the app every call gives the answer "no app": test `Ex::inside()` first.
* The app must be cmf 0.1.89 or newer and the compiler 1.2.41.4 or newer.
* A word the app does not know gets an error text: read the answer, do not assume success.

## Memory

Each call makes a few small Strings; nothing is kept.

## Cost

One round trip on a local socket for each call.
