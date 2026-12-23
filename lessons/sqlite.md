# Lesson: read a database

1. `SqliteDb db = Sqlite::open(Fs::read_bytes("app.db").take());` and check `db.ok`.
2. `db.tbl_name[i]` lists the tables; `db.columns("people")` the columns.
3. `SqliteRows r = db.rows("people");` then `r.text(i, j)`, `r.int(i, j)`, `r.real(i, j)` by `r.kind(i, j)`.
4. `r.free(); db.free();`
