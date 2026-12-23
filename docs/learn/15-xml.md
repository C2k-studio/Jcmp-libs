# Data formats: XML

For: someone new to the language. Assumes: lesson 14.
Next: [16-mail-message](16-mail-message.md)

`<xml>` reads a document into a tree: walk the children with `first` and `next`, read an attribute with `attr`, and get all the text inside a node with `text_of` (entities such as `&amp;` are turned into the letter, and CDATA is plain text). Check by hand: the first item has the text `apples &amp; pears` which reads `apples & pears`; the second keeps `<raw>` as text because it was in CDATA. The writer does the reverse: it escapes `&` in an attribute (`Ann &amp; Bo`) and `<` in text (`1 &lt; 2`), and `take()` closes the open element. A document that is not well formed is refused with its line number, and a DOCTYPE never expands entities.

```jex
#import <stdlib>
#import <xml>

void main() {
    XmlDoc d = Xml::parse("<list><item id=\"1\">apples &amp; pears</item><item id=\"2\"><![CDATA[<raw>]]></item></list>");
    if !d.ok { jout << d.error << "\n"; return; }
    i64 n = d.first(d.root());
    while n >= 0 {
        jout << d.attr(n, "id") << ": " << d.text_of(n) << "\n";
        n = d.next(n);
    }
    XmlWriter w = Xml::writer();
    w.start("note");
    w.attr("to", "Ann & Bo");
    w.text("1 < 2");
    jout << w.take() << "\n";
    w.free();
    d.free();
}
```

Run it: `jexcmp 15-xml.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
1: apples & pears
2: <raw>
<note to="Ann &amp; Bo">1 &lt; 2</note>
```

**Try:** Parse `<a><b></a>` and print `d.error`.
