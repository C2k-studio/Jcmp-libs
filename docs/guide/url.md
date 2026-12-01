**Take an address apart**

```
Url u = Url::parse("https://example.com:8080/a/b?x=1&y=two%20words#top");
u.scheme  u.host  u.port (-1 when missing)  u.path  u.query  u.fragment
u.param("y")                         // "two words"
Url::encode("a b&c")  Url::decode("a%20b")
```
