# 2.8 Inheritance and virtual methods

For: someone new to the language. Subject: Language. Assumes: lesson 24.
Next: [32-modules](32-modules.md)

## Teach

1. Save the program as `animals.jex`.
2. `struct Dog : Animal` says that a dog is an animal: it has the fields of the base first.
3. `virtual` in the base and `override` in the derived struct make the call choose the right method when the program runs.
4. A struct with virtual methods needs `init(self)` called once on every object.

**Exercise:** Add `struct Bird : Animal` with 2 legs and `Tweet`, and pass it to `talk`.

## Read

Inheritance says "a Dog is an Animal, with more": code that wants an `Animal^` accepts a pointer to a `Dog`. With `virtual` the method is looked up when the program runs, in a table that `init` fills in, so `talk` says `Woof` for a dog although it was written for animals. Use inheritance when things share data and a base; use an interface (lesson 24) when they only share what they can do.

## Show

```jex
struct Animal {
    int legs;
    fnv init(self) { self.legs = 4; }
    virtual void speak(self) { jout << "..."; }
}

struct Dog : Animal {
    fnv init(self) { self.legs = 4; }
    override void speak(self) { jout << "Woof"; }
}

void talk(Animal^ a) {
    a^.speak();
    jout << "\n";
}

void main() {
    Animal a;
    a.init();
    Dog d;
    d.init();
    talk(@a);
    talk(@d);
    jout << d.legs << "\n";
}
```

Run it: `jexcmp 31-inheritance.jex -o prog && ./prog`. The output is:

```text
...
Woof
4
```

`talk(@a)` calls the base method: `...`. `talk(@d)` calls the one of `Dog`: `Woof`, though `talk` only knows `Animal^`. The dog has the 4 legs that `init` gave it.
