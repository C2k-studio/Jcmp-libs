# Lesson: download mail

1. `Pop3Client c = Pop3::connect("pop.example.org", 995, "tls");`
2. `c.login(user, pass);` then `c.stat();`
3. `String raw = c.retr(1);` and `MimeMsg m = Mime::parse(raw);`
4. `c.dele(1);` only when you have saved it; `c.quit(); c.free();`
