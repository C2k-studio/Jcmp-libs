# Lesson: search your own texts

1. `Retrieve r = Retrieve::make(); r.add(name, text);` for every file.
2. `r.build();`
3. `Hits h = r.search(question, 3);` and show `h.names[i]`, `h.texts[i]`.
