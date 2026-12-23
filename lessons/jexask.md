# Lesson: ask the person

1. `Jexask a = Jexask::make(true);`
2. `JexaskResult r = a.ask("Name", "", "name");`
3. If `r.cancelled`, stop; if `!r.ok`, print `r.error`.
4. Test it with `make_fake` and `feed_text`.
