# busy: a spinner for a wait

```
#import <busy>
Busy::start("looking up the name");
String answer = slow_call();          // the program waits here
Busy::done();
jout << answer << "\n";
```

* `Busy::start(label)`: on a terminal the program splits in two (`fork`): one goes on with the work, the other draws the spinner (`Anim::spinner`) and the label on the error output until `Busy::done()` or the end of the program, then ends with the same exit status. Not on a terminal, or with `NO_COLOR`: nothing is drawn, nothing is split.
* `Busy::done()`: the spinner is taken away; write the result after it. Do not write to the screen between the two.
* For a wait of more than half a second that the program cannot draw itself (it is blocked in a call: the net, a file, a build). For a download or a list use a bar (`Cgate`, `Anim::bar`).
* The rule for the tools: CLI-STANDARD section 13 of the compiler repository.
