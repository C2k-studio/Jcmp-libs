# `<jexask>` — the questions of a command-line tool: a line with a default, yes / no, a choice list with arrows and filter, marks, the unknown-subcommand message, help sections

Version 0.1.0 · source: [`libs/jexask.j`](../libs/jexask.j) · license MPL-2.0

## Install and use

```
jex install jexask        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove jexask         # take it away
```

In your program:

```
#import <jexask>
```

Build: `jexcmp program.jex -o program`

## What it is

The look of `gh auth login` for every tool of ours that has to ask (CLI-STANDARD section 7): `? question` in bold with the answer in cyan, a list that you move in with the arrows and filter by typing (`[Use arrows to move, type to filter]`), `(y/N)` with the capital letter as the default, `! hint` lines, the message for a wrong subcommand in the form of `gh`, and the parts HELP TOPICS / FLAGS / EXAMPLES / LEARN MORE of a help page. A fake terminal feeds keys and keeps the text, so the tests compare every byte (with the colour and cursor codes).

## The first minute

```
#import <jexask>
Jexask a = Jexask::make(true);                      // the real terminal (call Term::raw_on() first)
JexaskResult c = a.choose("How do you want to log in?", "App password\nSign in with the browser (OAuth2)", "method");
if c.cancelled { return; }                          // Esc or Ctrl-C: exit 1, do nothing
jout << c.index << "\n";
```

## The calls you need

| call | what it does |
|---|---|
| `Jexask::make(color)` `make_fake(color)` | the real terminal / a fake one for tests (`feed(key)`, `feed_text(s)`, the text in `out`) |
| `a.ask(question, default, flag)` | a line; Enter takes the default |
| `a.confirm(question, default_yes, flag)` | yes or no |
| `a.choose(question, "A\nB\nC", flag)` | a list; `r.index` is the number, `r.text` the choice |
| `a.hint(text)` | a line `! text` |
| `Jexask::unknown_command(path, word, near, usage, commands)` | the message for a wrong subcommand |
| `Jexask::help_sections(tool, topics, flags, examples, color)` | the parts after the commands in a help page |
| `r.ok` `r.cancelled` `r.text` `r.index` `r.error` | the answer; `error` names the flag when there is no terminal and no default |

## Mistakes that people make

* Every question has a flag (the last argument): a script gives the answer there and is never asked. Without a terminal the question is not asked at all.
* Only the arrows move the list; every letter filters (a name that starts with `j` or `k` must be findable).
* A question that wraps on a narrow terminal breaks the redrawing of a list: the redraw moves the cursor up by the number of lines drawn.
* Free the result and the `Jexask`.

## Memory

A few strings.

## Cost

One redraw of the list for each key.

## See also

`<jextui>`, `<jexcli>`, `<cli>`.

## About (the header of the library)

```
jexask 0.1.0 -- the questions of a command-line tool (CLI-STANDARD section 7, the look of `gh auth login`): a line with a default, yes / no, a choice list that you move in with the arrows and filter by typing, the marks `?` and `!`, the unknown-subcommand message and the parts of a help page.   #import <jexask>   (license: MPL-2.0)
  using Jexask;   // the short form: then write the calls without Jexask::   (the full form Jexask::name(...) always works)
  Jexask a = Jexask::make(true);                                   // real: the keys come from the terminal (call Term::raw_on() first), the text goes to jout; true: with colours
  Jexask t = Jexask::make_fake(false);  t.feed_text("Ann");  t.feed(Jexask::ENTER());     // a fake terminal for tests: the keys you feed, the text it wrote in t.out
  JexaskResult r = a.ask("Email address", "me@example.org", "email");     // "? Email address: (me@example.org) " then the line; Enter takes the default; the last word is the flag that gives the answer without a question
  JexaskResult y = a.confirm("Remove the account?", false, "yes");        // "? Remove the account? (y/N) "; the capital letter is the default
  JexaskResult c = a.choose("How do you want to log in?", "App password\nSign in with the browser (OAuth2)", "method");     // the list: Up / Down move, letters filter, Enter chooses, Esc or Ctrl-C leaves
  r.ok   r.cancelled (Esc or Ctrl-C: the tool exits 1 and does nothing)   r.text (the line, "Yes" / "No", or the chosen text)   r.index (the number of the choice from 0; for confirm 1 is yes)   r.error (no terminal and no default: names the flag)
  a.hint("Did you know that ...");                                 // a line "! ..." (print it before the next question, never inside one)
  Jexask::unknown_command("mailcli auth", "help", "--help", "<command> [flags]", "login\nlogout\nstatus")      // the message of the standard for a wrong subcommand
  Jexask::help_sections("mailcli", "exit-codes|Exit codes used by mailcli", "--help|Show help for command", "mailcli auth login", false)     // HELP TOPICS / FLAGS / EXAMPLES / LEARN MORE as text (topics and flags: "name|text" lines; examples: one command a line)
The look: a question line starts with `? ` (bold); the closed question shows the answer in cyan; the chosen choice starts with `> ` (cyan), the others with two blanks; the hint `[Use arrows to move, type to filter]` is cyan; `! ` starts a hint line.
Without a terminal (not interactive) nothing is asked: a default is taken, else the result is an error that names the flag. With a fake terminal the keys running out count as Esc: the question is cancelled. The list is redrawn by moving the cursor up the number of lines it took
(a question that wraps on a narrow terminal needs a wider one). Rule changed from the text of the standard: j and k do not move the list (typing a letter always filters, otherwise a name that starts with j or k could not be found); only the arrows move it.
```

## Example

File `examples/jexask.jex`; build and run it:

```
jexcmp examples/jexask.jex -o jexask && ./jexask
```

```jex
// questions as the standard says, shown with a fake terminal (keys are fed, no person is needed)
#import <stdlib>
#import <jexask>

void main() {
    Jexask t = Jexask::make_fake(false);
    t.feed(Jexask::DOWN());
    t.feed(Jexask::ENTER());
    JexaskResult r = t.choose("How do you want to log in?", "App password\nSign in with the browser (OAuth2)", "method");
    jout << "chosen " << r.index << ": " << r.text << "\n";
    r.free();
    t.feed_text("y");
    JexaskResult y = t.confirm("Remove the account?", false, "yes");
    jout << y.text << "\n";
    y.free();
    jout << Jexask::unknown_command("mailcli auth", "help", "--help", "<command> [flags]", "login\nlogout\nstatus");
    t.free();
}
```

Output:

```
chosen 1: Sign in with the browser (OAuth2)
Yes
unknown command "help" for "mailcli auth"

Did you mean this?
        --help

Usage:  mailcli auth <command> [flags]

Available commands:
  login
  logout
  status
```
