# 2.7 Many shapes, one call: interfaces

For: someone new to the language. Subject: Language. Assumes: lesson 23.
Next: [25-tasks](25-tasks.md)

## Teach

1. Save the program as `shapes2.jex`.
2. `itf Shape` lists the methods and has no bodies; a struct says `impl Shape` and writes every one (a missing one is a compile error).
3. `twice(Shape^ a)` takes a pointer to the interface: it works for any struct that implements it.
4. Pass `@q` and `@r` (the addresses) and compute both results by hand.

**Exercise:** Add a `Tri` (base and height, area `b * h / 2`) and pass it to `twice`.

## Read

An interface is a promise about methods, not about data. The function `twice` does not know whether it has a square or a rectangle; it only knows that the thing can `grow` and give its `area`. The call is chosen when the program runs. This is how you write code that works with things you have not written yet: a drawing function that takes any `Shape`, a driver that takes any device. (Inheritance with `virtual` and `override` exists too; an interface is the lighter tool because it has no base data.)

## Show

```jex
itf Shape {
    double area(self);
    fnv grow(self, double k);
}

struct Sq impl Shape {
    double s;
    fnv init(self) { }
    double area(self) { return self.s * self.s; }
    fnv grow(self, double k) { self.s = self.s * k; }
}

struct Rect impl Shape {
    double w;
    double h;
    fnv init(self) { }
    double area(self) { return self.w * self.h; }
    fnv grow(self, double k) { self.w = self.w * k; self.h = self.h * k; }
}

double twice(Shape^ a) { a^.grow(2.0); return a^.area(); }

void main() {
    Sq q;
    q.init();
    q.s = 3.0;
    Rect r;
    r.init();
    r.w = 2.0;
    r.h = 5.0;
    jout << twice(@q) << " " << twice(@r) << "\n";
}
```

Run it: `jexcmp 24-interfaces.jex -o prog && ./prog`. The output is:

```text
36.000000 40.000000
```

The square of side 3 grows to side 6: area 36. The rectangle 2 by 5 grows to 4 by 10: area 40. Both go through the same function `twice`.
