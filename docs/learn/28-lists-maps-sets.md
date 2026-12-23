# 4.2 Collections: lists, maps and sets

For: someone new to the language. Subject: Language. Assumes: lesson 4.
Next: [29-files](29-files.md)

## Teach

1. Save the program as `collections.jex`; it needs `#import <stdlib>` for `Map` and `Set`.
2. Follow the list `xs` line by line: `push`, `sort`, `insert(place, value)`, `remove(place)`, and write the content after each line.
3. Look at `Map<String, int>`: `put`, `get`, `has`, `len`.
4. Run it and match the four output lines with the lines of the program.

**Exercise:** Put the names in a `Set<String>` and add "carol" twice: say what each `add` answers.

## Read

A list is a growing array (`int[]`, `String[]`); a map finds a value by a key; a set remembers what it has seen. Pick by the question: "what is the n-th?" is a list, "what goes with this name?" is a map, "have I met this before?" is a set. `add` on a set says whether the value was new, which is the whole point. A `String` list owns its strings and copies what you push; a `Map` and a `Set` free themselves at the end of their block, a list made with `arr` is freed by you with `free()`. `get` of a key that is not in the map throws `key not found`: ask with `has` first.

## Show

```jex
#import <stdlib>

void main() {
    int[] xs = arr(4);
    xs.push(5);
    xs.push(-2);
    xs.push(9);
    xs.sort();
    xs.insert(1, 7);
    xs.remove(0);
    jout << xs.len << " " << xs[0] << " " << xs.index_of(9) << " " << xs.contains(4) << "\n";
    String[] names = arr(2);
    names.push("carol");
    names.push("alice");
    names.sort();
    jout << names[0] << " " << names[1] << "\n";
    Map<String, int> ages;
    ages.put("ann", 31);
    ages.put("bob", 25);
    jout << ages.get("bob") << " " << ages.has("zed") << " " << ages.len << "\n";
    Set<int> seen;
    bool first = seen.add(3);
    bool again = seen.add(3);
    jout << first << " " << again << "\n";
    xs.free();
    names.free();
}
```

Run it: `jexcmp 28-lists-maps-sets.jex -o prog && ./prog`. The output is:

```text
3 7 2 false
alice carol
25 false 2
true false
```

The list goes 5, -2, 9; sorted: -2 5 9; insert 7 at place 1: -2 7 5 9; remove place 0: 7 5 9. So 3 items, the first is 7, the 9 is at place 2, and 4 is not in it. The names sort to alice, carol. Bob is 25, zed is not there, the map has 2 keys. The first `add(3)` is new, the second is not.
