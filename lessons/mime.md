# Lesson: read a mail

1. `MimeMsg m = Mime::parse(raw);`
2. `m.header("subject")`, `m.header("from")`.
3. The text: `m.first_text("text/plain")`.
4. The attachments: `for i in 0..m.parts() { if m.is_attachment(i) { ... m.filename(i), m.bytes(i) } }`.
5. `m.free();`
