**How a value moves**

```
double v = Ease::out_cubic(t);              // t runs 0 .. 1 (time); v runs 0 .. 1 (how far)
double x = Ease::lerp(10.0, 50.0, v);       // 10 + (50 - 10) * v
```
Curves: `linear`, `in_quad`, `out_quad`, `in_out_quad`, `in_cubic`, `out_cubic`, `in_out_cubic`, `in_sine`, `out_sine`, `in_out_sine`, `out_back`, `in_bounce`, `out_bounce`, `out_elastic`.
`in_` starts slow, `out_` ends slow. Use them to slide a menu, grow a crop, or make a coin bounce.
