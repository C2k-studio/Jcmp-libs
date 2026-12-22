# Lesson: read a page

1. `#import <html>`; `Html d = Html::parse(text);`.
2. `i64[] top = Html::children(@d, 0);` gives the first level.
3. For a node `n`: `d.tag[n]`, `Html::attr(@d, n, "href")`, `Html::text(@d, n)`.
4. `d.free();`
