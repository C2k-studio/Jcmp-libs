**Talks with choices**

```
== start
Lan: Good morning!
> Yes -> thanks
> Bye -> end
== thanks
Lan: You are kind.
```
`Dialog::parse(text)`, `d.go("start")`, `d.lines`, `d.choices`, `d.choose(i)`, `d.over()`, and `d.check()` names the first choice that goes to a missing place.
