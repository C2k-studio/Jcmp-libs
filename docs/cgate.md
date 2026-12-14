# cgate (libcgate) 0.1.0: the way to the network

`#import <cgate>`. The library under the tool `cgate` (was `jurl`); `cnf` and other tools use it too, so there is one copy of the code.

| Call | What it does |
|---|---|
| `Cgate::get(spec, to, quiet)` | fetch to the file `to` (`"-"` = the screen). `spec` is one address, or several parted by `\|` (mirrors): the first that works. The one that answered last is asked first the next time (the nearest mirror). |
| `Cgate::text(spec)` | the answer as a `String` (`Result<String, Error>`), mirrors in the same order. |
| `Cgate::fresh(spec, to, max_age)` | a cached file (an index): fetched only when `to` is missing or older than `max_age` seconds. |
| `Cgate::raw(url)` | a `github.com/USER/REPO/blob/REF/PATH` page becomes its raw file address. |
| `Cgate::name_of(url)` | the file name of an address (`index.html` when there is none). |

`http://` and `https://` are fetched by the language itself (TLS 1.3, the certificate is checked, a refusal is final). Other addresses (`file://`, `ftp://`) and servers with an older TLS go to `curl`, or `wget` when there is no curl.

Not yet (planned, round 2 item 5): parallel downloads, a kept connection. Test: `tests/cgate_test.jex` (starts a small web server with python3).
