# Lesson: keep a login

1. After a response: `j.store(host, path, https, header, now)` for each Set-Cookie line.
2. Before a request: `String h = j.header_for(host, path, https, now);` and send it as `Cookie: h` when it is not empty.
3. A server: `Cookie::set_header("sid", id, "/", "", 3600, true, true, "Lax")`.
