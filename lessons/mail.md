# Lesson: talk to a mail server

1. `MailConn c = MailConn::make();` and `c.open(host, 993, true)`.
2. Read the greeting with `c.line()`.
3. Send a command with `c.send("a1 CAPABILITY\r\n")` and read lines.
4. When a talk starts plain: `c.open(host, 587, false)`, then after the server says "go ahead" `c.upgrade(host)`.
5. `c.free()`.
