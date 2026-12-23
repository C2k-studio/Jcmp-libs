# Lesson: read your mail

1. `ImapClient c = Imap::connect("imap.example.org", 993, "tls");`
2. `c.login(user, pass);` then `c.select("INBOX", true);`
3. `i64[] ids = c.search("UNSEEN");`
4. `String raw = c.fetch_message(ids[0]);` and `MimeMsg m = Mime::parse(raw);`
5. `c.logout(); c.free();`
