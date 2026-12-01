**Whole numbers of any length (0 and up)**

```
BigInt f = BigInt::from(1);
for i in 1..31 { f = f.mul(BigInt::from(i)); }
jout << f.text() << "\n";                         // 265252859812191058636308480000000
```
`parse`, `add`, `sub` (0 when the answer would be below 0), `mul`, `div_small(d, @rest)`, `compare`, `digits`.
