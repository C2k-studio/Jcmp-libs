# `<xml>` — XML: read a document into a tree, look things up, write XML with the escaping done

Version 0.1.0 · source: [`libs/xml.j`](../libs/xml.j) · license MPL-2.0

## Install and use

```
jex install xml        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove xml         # take it away
```

In your program:

```
#import <xml>
```

Build: `jexcmp program.jex -o program`

## What it is

A reader and a writer of XML. The reader builds a tree of elements and text (entities, CDATA, namespaces by prefix, line-end and attribute normalisation as the standard says) and refuses what is not well formed, with the line number. A DOCTYPE is skipped and its entities are not defined, so there is no entity expansion attack. Checked against Python's ElementTree (expat) on 300 documents and 40 malformed ones.

## The first minute

```
#import <xml>
XmlDoc d = Xml::parse("<a x=\"1\"><b>hi</b></a>");
if !d.ok { jerr << d.error << "\n"; return; }
i64 b = d.child(d.root(), "b");
jout << d.attr(d.root(), "x") << d.text_of(b);
XmlWriter w = Xml::writer();
w.start("a"); w.attr("x", "1"); w.text("hi"); String s = w.take();
```

## The calls you need

| call | what it does |
|---|---|
| `Xml::parse(text)` | `XmlDoc`: `ok`, `error` |
| `d.root()` `first(n)` `next(n)` `parent(n)` `child(n, name)` `child_count(n)` | walk the tree (-1 for none) |
| `d.is_text(n)` `name(n)` `text(n)` `text_of(n)` | element or text; names and text |
| `d.attr(n, name)` `has_attr` `attr_count` `attr_name(n, i)` `attr_value(n, i)` | attributes |
| `d.prefix(n)` `local(n)` `ns_uri(n)` `line(n)` | namespaces by the xmlns attributes; the line |
| `Xml::writer()` `start` `attr` `text` `end` `take` | write XML; `<a/>` for an empty element |

## Mistakes that people make

* Look at `d.ok` first: a document that is not well formed gives an empty tree.
* Comments and processing instructions are skipped; CDATA is joined with the text around it.
* Only UTF-8; other encodings are refused.
* There is no DTD or schema validation, no XPath and no streaming.
* Free the document and the writer.

## Memory

The whole document and its tree are in memory.

## Cost

One pass; `line()` of an element counts lines from the start once for each element.

## See also

`<html>`, `<json>` (std), `<mime>`.

## About (the header of the library)

```
xml 0.1.0 -- XML: read a document into a tree of elements and text (entities, CDATA, namespaces by prefix), look things up, and write XML with the escaping done for you.   #import <xml>   (license: MPL-2.0)
  using Xml;   // the short form: then write the calls without Xml::   (the full form Xml::name(...) always works)
  XmlDoc d = Xml::parse("<a x=\"1\"><b>hi &amp; bye</b></a>");   if !d.ok { jerr << d.error << "\n"; return; }
  i64 a = d.root();   d.name(a)   d.attr(a, "x")   i64 b = d.child(a, "b");   d.text_of(b)       // "a" "1" ... "hi & bye"
  i64 n = d.first(a);   while n >= 0 { ... n = d.next(n); }       // the children in order: d.is_text(n) tells text from an element
  d.ns_uri(n)   d.local(n)   d.prefix(n)   d.attr_count(n)   d.attr_name(n, i)   d.attr_value(n, i)   d.has_attr(n, "x")   d.parent(n)   d.line(n)
  XmlWriter w = Xml::writer();   w.start("a");  w.attr("x", "1");  w.start("b");  w.text("hi & bye");  w.end();  w.end();   String xml = w.take();      // <a x="1"><b>hi &amp; bye</b></a>
What is read: UTF-8 (a BOM is skipped; a declaration of another encoding is refused), the declaration, comments and processing instructions (skipped), CDATA (joined with the text around it), the five entities and the number
forms (&#10; &#x1F600;), attribute values (tabs and new lines become spaces, as the standard says), line ends (CRLF and CR become LF), a DOCTYPE (skipped as a whole: its entities are NOT defined, a reference to one is an error,
so there is no entity bomb). Checked: tags match, one root, no duplicate attribute, no '<' in an attribute, only a space around the root, depth at most 256, names are well formed. Not here: validation against a DTD or a schema,
other encodings, XPath, a streaming reader. Prefixes are kept as written (`a:b`); ns_uri(n) finds the namespace of a name by the xmlns attributes of the element and its parents.
```

## Example

File `examples/xml.jex`; build and run it:

```
jexcmp examples/xml.jex -o xml && ./xml
```

```jex
// read a small document, look things up, write another
#import <stdlib>
#import <xml>

fnv main() {
    XmlDoc d = Xml::parse("<list><item id=\"1\">apples &amp; pears</item><item id=\"2\"><![CDATA[<raw>]]></item></list>");
    if !d.ok { jout << d.error << "\n"; return; }
    i64 n = d.first(d.root());
    while n >= 0 { jout << d.attr(n, "id") << ": " << d.text_of(n) << "\n"; n = d.next(n); }
    XmlWriter w = Xml::writer();
    w.start("note"); w.attr("to", "Ann & Bo"); w.text("1 < 2");
    jout << w.take() << "\n";
    w.free();
    d.free();
}
```

Output:

```
1: apples & pears
2: <raw>
<note to="Ann &amp; Bo">1 &lt; 2</note>
```
