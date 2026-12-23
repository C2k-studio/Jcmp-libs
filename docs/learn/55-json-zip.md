# 6.14 Data formats: JSON and DEFLATE

For: someone new to the language. Subject: Data formats. Assumes: lesson 14.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Save the program as `formats.jex`; it needs `<data>` (the standard library, for `Json`) and `<zipcore>` (a library).
2. `Json::parse` gives a `Result` with a document; you walk it with node numbers: `root()`, `get(node, name)`, `at(node, i)`, `text`, `integer`, `len`.
3. `Zipcore::deflate` compresses a text and `inflate` gets it back; `crc32` is the check number of a file.
4. Work out the outputs (the CRC-32 of `123456789` is the famous check value 3421780262), then run.

**Exercise:** Read a JSON text with a nested object and print a number from inside it.

## Read

JSON is the text format that most programs of the web speak: objects `{"name": value}`, lists `[...]`, text, numbers, true, false, null. The document is read once into a table of nodes, so you ask for a part by its parent and its name or place; free the document when you are done. `Json::quote` writes a text with the quotes and escapes that JSON needs. DEFLATE is the compression inside ZIP, PNG and gzip: `deflate` makes the bytes smaller when the data repeats (300 letters of `abcabc...` become a few dozen bytes), `inflate` makes them again and says whether the data was good (`ok`), and a CRC-32 over the bytes is how a ZIP file checks that nothing changed. The value `3421780262` for `123456789` is the standard check value of CRC-32: a library that gets another number is wrong.

## Show

```jex
#import <stdlib>
#import <data>
#import <zipcore>

void main() {
    Result<JsonDoc, Error> r = Json::parse("{\"name\":\"Ann\",\"age\":31,\"tags\":[\"a\",\"b\"]}");
    JsonDoc d = r.take();
    i64 root = d.root();
    i64 tags = d.get(root, "tags");
    jout << d.text(d.get(root, "name")) << " " << d.integer(d.get(root, "age")) << " " << d.len(tags) << " " << d.text(d.at(tags, 1)) << "\n";
    jout << Json::quote("a\"b") << "\n";
    d.free();
    String data = "";
    for i in 0..100 { data.append("abc"); }
    String z = Zipcore::deflate(data);
    bool ok = false;
    String back = Zipcore::inflate(z, @ok);
    jout << Zipcore::crc32("123456789") << " " << data.len << " " << (z.len < data.len) << " " << ok << " " << (back == data) << "\n";
}
```

Run it: `jexcmp 55-json-zip.jex -o prog && ./prog`. The output is:

```text
Ann 31 2 b
"a\"b"
3421780262 300 true true true
```

The first line reads the document: the name `Ann`, the age 31, the list of tags has 2 items and the second is `b`. `Json::quote` puts the quotes and the backslash: `"a\"b"`. The last line: the CRC-32 check value; the text is 100 times `abc` = 300 bytes; the compressed form is shorter (`true`); `inflate` says `ok` (`true`) and gives back the same text (`true`).
