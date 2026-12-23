# Lesson: send a mail

1. Build it: `MimeBuild b = MimeBuild::make(); b.header("From", ...); b.header("To", ...); b.header("Subject", ...); b.text("hello"); String raw = b.render(Time::now_ms());`
2. `SmtpClient s = Smtp::connect("smtp.example.org", 587, "starttls", "my.host");`
3. `s.auth_plain(user, pass);`
4. `s.send(from, to_list, raw);`
5. `s.quit(); s.free();`
