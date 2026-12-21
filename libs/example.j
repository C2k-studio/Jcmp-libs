// example 1.2.0 -- a tiny library that shows the format of a library for jex (this file is the whole library).   #import <example>   (license: free to use, copy and change)
//   Example::greeting("jex")        // "hello, jex"          rule 2: the call is  Name::function(...)
//   using Example;                  // rule 3 (short form):  greeting("jex")  twice(21)  without  Example::
//   Example::twice(21)              // 42
//   needs: jexcmp 0.9.183 or newer.  Install: jex install example.  The rule: docs/LIBRARY-STYLE.md, section 0.
// A library is ONE source file. A struct named like the library (CamelCase) holds the functions as static. Nothing here runs when it is installed.
#import <stdlib>

struct Example {
    static String greeting(String who) { return "hello, " + who; }
    static i64 twice(i64 x) { return x * 2; }
}

// the names of version 1 stay (an old program that calls them still builds); a new program writes Example::greeting(...)
String example_greeting(String who) { return Example::greeting(who); }
i64 example_twice(i64 x) { return Example::twice(x); }
