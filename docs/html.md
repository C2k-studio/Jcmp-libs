# `<html>` — an HTML subset read into a tree (the first stage of the mipo engine)

Version 0.1.1 · source: [`libs/html.j`](../libs/html.j) · license MPL-2.0

## Install and use

```
jex install html        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove html         # take it away
```

In your program:

```
#import <html>
```

Build: `jexcmp program.jex -o program`

Reads a page into a tree of nodes (document, element, text, comment) with the attributes, forgiving about broken markup: unclosed paragraphs and list items are closed by the next one, a stray end tag is ignored, nothing crashes on any input, and a nesting limit of 256 is reported in `too_deep`. A subset, not the HTML standard: no implied html/head/body, only a few entities.

## About (the header of the library)

```
html 0.1.1 -- reads an HTML subset into a tree (the first stage of the mipo engine).   #import <html>   (license: MPL-2.0)
using Html;   // the short form: then write the calls without Html::   (the full form Html::name(...) always works)
needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
Html d = Html::parse("<p class=a>hi <b>you</b>");
i64[] top = Html::children(@d, 0);                 // node 0 is the document
d.kind[n] (0 document, 1 element, 2 text, 3 comment), d.tag[n] (lower case), d.data[n] (text or comment), d.parent[n], d.first[n], d.next[n]
Html::attr(@d, n, "class")    Html::has_attr(@d, n, "class")    Html::text(@d, n)
d.too_deep is true when elements were nested more than 256 deep (the deeper ones are put side by side, nothing is lost).
This is NOT the HTML Living Standard parser: no implied html/head/body, only <p> and <li> close themselves, only the entities
&amp; &lt; &gt; &quot; &#N; &#xN;, no <textarea>/<title> raw text.
Cost: one pass over the text; an end tag looks through at most 256 open elements.
```

## Example

File `examples/html.jex`; build and run it:

```
jexcmp examples/html.jex -o html && ./html
```

```jex
// list the links of a small page
#import <stdlib>
#import <html>

fnv main() {
    Html d = Html::parse("<h1>Menu</h1><ul><li><a href=a.html>Home</a><li><a href=b.html>Tea &amp; cake</a></ul>");
    for n in 0..d.kind.len {
        if d.kind[n] == 1 && d.tag[n] == "a" {
            String where = Html::attr(@d, n, "href");
            String label = Html::text(@d, n);
            jout << label << " -> " << where << "\n";
        }
    }
}
```

What it prints:

```
Home -> a.html
Tea & cake -> b.html
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Html`

| field | type | what it is |
|---|---|---|
| `kind` | `i64[]` |  |
| `tag` | `String[]` |  |
| `data` | `String[]` |  |
| `parent` | `i64[]` |  |
| `first` | `i64[]` |  |
| `next` | `i64[]` |  |
| `last` | `i64[]` |  |
| `afrom` | `i64[]` | the attributes of node n are afrom[n] .. afrom[n] + acount[n] - 1 |
| `acount` | `i64[]` |  |
| `aname` | `String[]` |  |
| `aval` | `String[]` |  |
| `open` | `i64[]` | the elements that are still open |
| `too_deep` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `x.add(i64 kind, String tag, String data)` | `i64` |  |
| `x.close(String name, bool stop_list)` | `void` | close the nearest open element of this name (and what is inside it); stop at a list when stop_list |
| `x.start_tag(String s, i64 i)` | `i64` | a start tag; i is the place after '<'; gives the place after the tag (and after the raw text of script / style) |
| `Html::parse(String s)` | `Html` |  |
| `Html::children(Html^ d, i64 node)` | `i64[]` |  |
| `Html::find_attr(Html^ d, i64 node, String name)` | `i64` |  |
| `Html::has_attr(Html^ d, i64 node, String name)` | `bool` |  |
| `Html::attr(Html^ d, i64 node, String name)` | `String` |  |
| `Html::text(Html^ d, i64 node)` | `String` | all the text under a node (comments are left out; the text of script and style is in) |
| `x.free()` | `void` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `html_letter(i64 c)` | `bool` |  |
| `html_space(i64 c)` | `bool` |  |
| `html_void(String t)` | `bool` |  |
| `html_at(String s, i64 i, String word)` | `bool` | is word (lower case letters) at place i of s, in any case |
| `html_lower(String s, i64 from, i64 to)` | `String` |  |
| `html_char(i64 cp)` | `String` | the code point as UTF-8 |
| `html_decode(String s, i64 from, i64 to)` | `String` | the part s[from..to] with the entities turned into characters; an unknown one stays as it is |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Reads a subset of HTML into a tree of nodes (the first stage of the mipo engine): elements, text and comments, with attributes. Bad HTML never stops it.

## The first minute

```
#import <html>
Html d = Html::parse("<p class=a>hi <b>you</b>");
i64[] top = Html::children(@d, 0);
jout << Html::attr(@d, top[0], "class") << " " << Html::text(@d, top[0]) << "\n";
d.free();
```

## The calls you need

| call | gives |
|---|---|
| `Html::parse(s)` | the tree; node 0 is the document |
| `Html::children(@d, n)` | the node numbers under n |
| `d.kind[n]` `d.tag[n]` `d.data[n]` `d.parent[n]` | 0 document, 1 element, 2 text, 3 comment |
| `Html::attr(@d, n, name)` `has_attr` | an attribute |
| `Html::text(@d, n)` | all the text under n |
| `d.too_deep` | nesting over 256 was flattened |

## Mistakes that people make

* Pass the tree by address (`@d`), not by value: it holds arrays.
* Tag names are lower case; ask with lower case.
* This is a subset: no scripts run, no styles are applied.
* Call `d.free()` at the end.

## Memory

Several arrays of one entry for each node.

## Cost

Linear in the size of the text; `children` walks one list.
