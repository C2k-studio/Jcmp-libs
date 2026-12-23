# Lesson: an upload

1. Build: `MultipartBuild b = Multipart::builder(); b.file("photo", "a.png", "image/png", bytes);`
2. Send `b.content_type()` and `b.body()`.
3. The other side: `Multipart::parse(ct, body)` and `f.data(f.find("photo"))`.
