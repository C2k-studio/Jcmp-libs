# 6.13 Reading a database: SQLite

For: someone new to the language. Subject: Data formats. Assumes: lesson 29.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Look at the file `examples/learn/people.db`: it was made by SQLite itself (a table `people` with 3 columns and 2 rows).
2. Save the program as `db.jex` and run it with the name of the file: `./prog people.db`.
3. `Sqlite::open(bytes)` reads the file's bytes; `db.rows("people")` gives the rows; `r.kind(i, c)` tells the type of a value (1 integer, 2 real, 3 text).
4. Check by hand why `score` of the second row prints `7` and not `7.0`.

**Exercise:** Make your own `.db` with Python's `sqlite3` (or the `sqlite3` tool) and print its rows.

## Read

A SQLite database is one file, divided into pages (here 512 bytes; the file is 1024, so 2 pages). The first page says what tables there are; each table is a tree of pages with the rows. `<sqlite>` reads that format from the bytes, with no C library, and it can read what real SQLite wrote (the tests compare it with Python's `sqlite3`); it does not write yet. One detail of SQLite shows here: a column of type REAL that gets a number with no fraction (7.0) is stored as the integer 7, because it takes less room; SQLite turns it back into 7.0 when it hands it over. This library gives you the stored kind, so you see `7` with `kind` 1. A text is UTF-8, so the Thai name comes back as it was written.

## Show

```jex
#import <stdlib>
#import <sqlite>

String read_file(String path) {
    String data = "";
    i64 fd = Sys::open_read(path.c());
    char buf[4096];
    i64 got = Sys::read(fd, @buf, 4096);
    while got > 0 {
        for i in 0..got { data.push(buf[i]); }
        got = Sys::read(fd, @buf, 4096);
    }
    Sys::close(fd);
    return data;
}

void main() {
    String[] args = Env::args();
    SqliteDb db = Sqlite::open(read_file(args[1]));
    if !db.ok { jout << "not a database\n"; return; }
    jout << "page size " << db.page_size << ", " << db.pages << " pages, table " << db.tbl_name[0] << "\n";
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

Run it: `jexcmp 35-sqlite.jex -o prog && ./prog people.db`. The output is:

```text
page size 512, 2 pages, table people
row 1  id=1  name=Ann  score=9.5
row 2  id=2  name=สมชาย  score=7
```

The page size is 512 and the file has 2 pages; the only table is `people`. Row 1 is `Ann` with 9.5 (a real). Row 2 is the Thai name `สมชาย` with the integer 7 (stored from 7.0).
