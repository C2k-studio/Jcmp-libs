**Smooth random values**

```
Noise n = Noise::make(42);
double h = n.at(x * 0.1, y * 0.1);        // 0 .. 1; the same seed gives the same world on every phone
double f = n.fbm(x * 0.05, y * 0.05, 4);  // 4 layers: hills with small bumps
```
For land height, clouds, water and wobble. Test: `t682_noise_glob`.
