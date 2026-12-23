# 2.6 Enums that carry values

For: someone new to the language. Subject: Language. Assumes: lesson 21.
Next: [23-generics](23-generics.md)

## Teach

1. Save the program as `shapes.jex`.
2. Each member can hold its own values: `Circle(r)`, `Rect(w, h)`, `Empty` holds none.
3. Read `switch`: a case names the member and gives names to its values (`Rect(w, h)`); `_` means all the others.
4. Check by hand: `Rect(2, 3)` has area 6 and 4 corners.

**Exercise:** Add `Triangle(int b, int h)` and make `area_of_box` return `b * h / 2` for it.

## Read

A plain enum is a list of names. An enum that carries values is one thing that is a different member at different times: the compiler keeps a tag and the values of the member that is in it, so you cannot read the width of a circle by mistake. `switch` checks that every member is handled unless there is a `_`. `Option` and `Result` are enums of this kind; yours can have methods too (`corners` here).

## Show

```jex
enum class Shape { Circle(int r), Rect(int w, int h), Empty;
    int corners(self) {
        switch self^ {
            Shape::Circle(r):  return 0;
            Shape::Rect(w, h): return 4;
            Shape::Empty:      return 0;
        }
        return 0;
    }
};

int area_of_box(Shape s) {
    switch s {
        Shape::Rect(w, h): return w * h;
        _:                 return 0;
    }
    return 0;
}

void main() {
    Shape a = Shape::Rect(2, 3);
    Shape b = Shape::Circle(5);
    Shape c = Shape::Empty;
    jout << area_of_box(a) << " " << area_of_box(b) << " " << area_of_box(c) << "\n";
    jout << a.corners() << " " << b.corners() << " " << c.corners() << "\n";
}
```

Run it: `jexcmp 22-data-enums.jex -o prog && ./prog`. The output is:

```text
6 0 0
4 0 0
```

`area_of_box` answers 6 for the rectangle and 0 for the others (the `_` case). `corners` is a method of the enum: 4 for a rectangle, 0 for the circle and for the empty shape.
