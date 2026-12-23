# `<sqlite>` — a reader of SQLite 3 database files, written in Jex from the file format (stage 1 of the port)

Version 0.1.0 · source: [`libs/sqlite.j`](../libs/sqlite.j) · license MPL-2.0

## Install and use

```
jex install sqlite        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove sqlite         # take it away
```

In your program:

```
#import <sqlite>
```

Build: `jexcmp program.jex -o program`

## What it is

The first stage of the port of SQLite to Jex (the plan: `reports/SQLITE-plan.md`): open a database file given as bytes, list the schema, read every row of every table: B-trees of several levels, overflow chains of any length, every integer width, floats, texts in UTF-8, UTF-16le and UTF-16be, page sizes from 512 to 65536, the rowid alias, the REAL affinity of a column. It reads only. Compared row by row, type by type, with the real SQLite (Python `sqlite3`) on databases of every shape; damaged files give errors.

## The first minute

```
#import <sqlite>
SqliteDb db = Sqlite::open(Fs::read_bytes("app.db").take());
if db.ok {
    SqliteRows r = db.rows("people");
    for i in 0..r.count() { jout << r.text(i, 1) << "\n"; }
    r.free();
}
db.free();
```

## The calls you need

| call | gives |
|---|---|
| `Sqlite::open(bytes)` | a `SqliteDb`; `ok` false and `error` for a bad file |
| `db.tbl_type[i]` `tbl_name[i]` `tbl_root[i]` `tbl_sql[i]` | the schema (tables, indexes, views, triggers) |
| `db.columns(table)` | the column names |
| `db.rows(table)` | a `SqliteRows`: `count()`, `ncols`, `rowid[i]`, `kind(i, j)` (0 NULL, 1 integer, 2 real, 3 text, 4 blob), `int` `real` `text` `blob` |
| `db.page_size` `pages` `encoding` `user_version` `free_pages` | the header |

## Mistakes that people make

* This is a reader: nothing is written yet (stage 2).
* A WITHOUT ROWID table is in the schema but its rows are not read yet (`db.rows` gives an error text); a file in WAL mode with an unmerged `-wal` file is refused.
* The whole file is held in memory.
* The rowid alias column (`INTEGER PRIMARY KEY`) is filled from the rowid, as SQLite does.
* Free the `SqliteDb` and every `SqliteRows`.

## Memory

The file bytes and the rows of the table you ask for.

## Cost

A table is read once from the first page to the last; no index is used yet.

## See also

`<kvstore>`, `<savedata>`, `<mime>`, `reports/SQLITE-plan.md`.

## About (the header of the library)

```
sqlite 0.1.0 -- a reader of SQLite 3 database files, written in Jex from the file format (not a binding: no libsqlite3 is needed). Stage 1 of the port: open a file, list the tables, read their rows.   #import <sqlite>   (license: MPL-2.0)
  using Sqlite;   // the short form: then write the calls without Sqlite::   (the full form Sqlite::name(...) always works)
  SqliteDb db = Sqlite::open(Fs::read_bytes("app.db").take());     // the bytes of the file; db.ok false: db.error says why (not a database, cut short, a page outside the file, a feature that is not read yet)
  for i in 0..db.tbl_name.len { db.tbl_name[i] db.tbl_root[i] db.tbl_type[i] ("table" "index" "view" "trigger") db.tbl_sql[i] }       // the schema (the table sqlite_master)
  SqliteRows r = db.rows("people");                                  // every row of a table; r.ncols, r.count(), r.rowid[i], and for row i column j:  r.kind(i, j) 0 NULL, 1 integer, 2 real, 3 text, 4 blob;  r.int(i, j)  r.real(i, j)  r.text(i, j)  r.blob(i, j)
  db.columns("people")                                                // the column names from the CREATE TABLE text, as a list; the column that is INTEGER PRIMARY KEY has the rowid in it
  db.page_size  db.pages  db.encoding (1 UTF-8, 2 UTF-16le, 3 UTF-16be)  db.user_version  db.free_pages
Texts are given as UTF-8 whatever the encoding of the file. A table that is WITHOUT ROWID is listed in the schema but its rows are not read yet (db.rows gives an error), nor are files in WAL mode with an unmerged -wal file.
Safe by default: every page number, cell and size is checked against the size of the file; a damaged file gives ok false or an error, never a crash; a depth of the tree over 32 or a loop of pages is refused. The library reads only: nothing is written.
```

## Example

File `examples/sqlite.jex`; build and run it:

```
jexcmp examples/sqlite.jex -o sqlite && ./sqlite
```

```jex
// reads a small database (made by SQLite itself and kept here as hex): the tables, the columns and the rows
#import <stdlib>
#import <sqlite>

i64 hexv(char c) { if c >= '0' && c <= '9' { return c - '0'; } return c - 'a' + 10; }

fnv main() {
    String hexdata = "";
    hexdata.append("53514c69746520666f726d61742033000200010100402020000000020000000200000000000000000000000100000004000000000000000000000001");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000002002e99b10d0000000101a30001a300000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000005b");
    hexdata.append("01071719190181117461626c6570656f706c6570656f706c6502435245415445205441424c452070656f706c6528696420696e746567657220707269");
    hexdata.append("6d617279206b65792c206e616d6520746578742c2073636f7265207265616c290d0000000201d90001ef01d900000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000");
    hexdata.append("00000000000000000000000000000000000000000000000000140204002b01e0b8aae0b8a1e0b88ae0b8b2e0b8a2070f0104001307416e6e40230000");
    hexdata.append("00000000");
    String bytes = "";
    for i in 0..(hexdata.len / 2) { bytes.push((char)(hexv(hexdata[2 * i]) * 16 + hexv(hexdata[2 * i + 1]))); }
    SqliteDb db = Sqlite::open(bytes);
    jout << "ok " << db.ok << ", page size " << db.page_size << ", " << db.pages << " pages\n";
    for i in 0..db.tbl_name.len { jout << db.tbl_type[i] << " " << db.tbl_name[i] << "\n"; }
    String[] cols = db.columns("people");
    SqliteRows r = db.rows("people");
    for i in 0..r.count() {
        String line = "row " + stg(r.rowid[i]);
        for c in 0..r.ncols {
            line = line + "  " + cols[c] + "=";
            i64 k = r.kind(i, c);
            if k == 1 { line = line + stg(r.int(i, c)); }
            if k == 2 { line = line + stg(r.real(i, c)); }
            if k == 3 { line = line + r.text(i, c); }
        }
        jout << line << "\n";
    }
    r.free();
    cols.free();
    db.free();
}
```

Output:

```
ok true, page size 512, 2 pages
table people
row 1  id=1  name=Ann  score=9.5
row 2  id=2  name=สมชาย  score=7
```
