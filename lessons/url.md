# Lesson: take an address apart

1. `Url u = Url::parse(text);`
2. `u.host`, `u.path`, `u.param("x")`.
3. `Url::encode` makes a safe part for a query.
