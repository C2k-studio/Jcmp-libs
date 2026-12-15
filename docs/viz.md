# viz: charts of the terminal (pure functions that return text)

A series is a String of whole numbers separated by spaces: `"3 8 2 9"`.

* `Viz::spark(series, width)`: one line of `▁▂▃▄▅▆▇█` (the newest `width` values; the highest is `█`, zero is `▁`).
* `Viz::gauge(value, max, width)`: a bar cut in eighths and the percent: `█████▍      53%`.
* `Viz::level(value, max)`: `"ok"`, `"warn"` (70%), `"bad"` (90%): the caller picks the colour.
* `Viz::columns(series, h)`: a small chart `h` lines high, the newest at the right.
* `Viz::peak`, `Viz::last`, `Viz::average`, `Viz::count`.

Used by `top`. Design: `docs/design/51-viz-library.md` of the compiler repository.
