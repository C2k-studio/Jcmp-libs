// jexask 0.1.0 -- the questions of a command-line tool (CLI-STANDARD section 7, the look of `gh auth login`): a line with a default, yes / no, a choice list that you move in with the arrows and filter by typing, the marks `?` and `!`, the unknown-subcommand message and the parts of a help page.   #import <jexask>   (license: MPL-2.0)
//   using Jexask;   // the short form: then write the calls without Jexask::   (the full form Jexask::name(...) always works)
//   Jexask a = Jexask::make(true);                                   // real: the keys come from the terminal (call Term::raw_on() first), the text goes to jout; true: with colours
//   Jexask t = Jexask::make_fake(false);  t.feed_text("Ann");  t.feed(Jexask::ENTER());     // a fake terminal for tests: the keys you feed, the text it wrote in t.out
//   JexaskResult r = a.ask("Email address", "me@example.org", "email");     // "? Email address: (me@example.org) " then the line; Enter takes the default; the last word is the flag that gives the answer without a question
//   JexaskResult y = a.confirm("Remove the account?", false, "yes");        // "? Remove the account? (y/N) "; the capital letter is the default
//   JexaskResult c = a.choose("How do you want to log in?", "App password\nSign in with the browser (OAuth2)", "method");     // the list: Up / Down move, letters filter, Enter chooses, Esc or Ctrl-C leaves
//   r.ok   r.cancelled (Esc or Ctrl-C: the tool exits 1 and does nothing)   r.text (the line, "Yes" / "No", or the chosen text)   r.index (the number of the choice from 0; for confirm 1 is yes)   r.error (no terminal and no default: names the flag)
//   a.hint("Did you know that ...");                                 // a line "! ..." (print it before the next question, never inside one)
//   Jexask::unknown_command("mailcli auth", "help", "--help", "<command> [flags]", "login\nlogout\nstatus")      // the message of the standard for a wrong subcommand
//   Jexask::help_sections("mailcli", "exit-codes|Exit codes used by mailcli", "--help|Show help for command", "mailcli auth login", false)     // HELP TOPICS / FLAGS / EXAMPLES / LEARN MORE as text (topics and flags: "name|text" lines; examples: one command a line)
// The look: a question line starts with `? ` (bold); the closed question shows the answer in cyan; the chosen choice starts with `> ` (cyan), the others with two blanks; the hint `[Use arrows to move, type to filter]` is cyan; `! ` starts a hint line.
// Without a terminal (not interactive) nothing is asked: a default is taken, else the result is an error that names the flag. With a fake terminal the keys running out count as Esc: the question is cancelled. The list is redrawn by moving the cursor up the number of lines it took
// (a question that wraps on a narrow terminal needs a wider one). Rule changed from the text of the standard: j and k do not move the list (typing a letter always filters, otherwise a name that starts with j or k could not be found); only the arrows move it.
#import <stdlib>
#import <utf8>
#import <jextui>

struct JexaskResult {
    bool ok;
    bool cancelled;
    String text;
    i64 index;
    String error;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.text.free(); self.error.free(); }
}

struct Jexask {
    String out;                // what a fake terminal wrote (a real one prints at once and keeps nothing)
    i64[] keys;
    i64 kpos;
    bool fake;
    bool tty;                  // a person is there: ask
    bool color;
    bool made;

    void free(self) { if !self.made { return; } self.made = false; self.out.free(); self.keys.free(); }
    static i64 ENTER() { return 13; }
    static i64 ESC() { return 27; }
    static i64 CTRL_C() { return 3; }
    static i64 BACKSPACE() { return 127; }
    static i64 UP() { return 1114112; }
    static i64 DOWN() { return 1114113; }

    static Jexask make(bool color) {
        Jexask a;
        a.out = ""; a.keys = arr(8); a.kpos = 0; a.fake = false; a.color = color; a.made = true;
        a.tty = Sys::isatty(0) != 0 && Sys::isatty(1) != 0;
        return a;
    }
    static Jexask make_fake(bool color) { Jexask a = Jexask::make(color); a.fake = true; a.tty = true; return a; }
    void feed(self, i64 key) { self.keys.push(key); }
    void feed_text(self, String s) { for i = 0 < s.len; i++ { self.keys.push(s[i] & 255); } }
    // the next key: from the queue of a fake terminal (-1 when it is empty), or from the terminal
    i64 next_key(self) {
        if self.fake {
            if self.kpos >= self.keys.len { return 0 - 1; }
            self.kpos += 1;
            return self.keys[self.kpos - 1];
        }
        while true { i64 k = Jextui::read(1000); if k >= 0 { return k; } }
        return 0 - 1;
    }
    void put(self, String s) { if self.fake { self.out.append(s); } else { jout << s; } }
    String bold(self, String s) { if self.color { return "\e[1m" + s + "\e[0m"; } return s + ""; }
    String cyan(self, String s) { if self.color { return "\e[36m" + s + "\e[0m"; } return s + ""; }
    void hint(self, String text) { self.put("! " + text + "\n"); }
    JexaskResult blank(self) { JexaskResult r; r.ok = false; r.cancelled = false; r.text = ""; r.index = 0 - 1; r.error = ""; r.made = true; return r; }
    JexaskResult no_terminal(self, String flag) {
        JexaskResult r = self.blank();
        r.error = "cannot ask without a terminal: give the answer with --" + flag;
        return r;
    }
    JexaskResult cancel(self) { JexaskResult r = self.blank(); r.cancelled = true; return r; }
    bool leaves(self, i64 k) { return k < 0 || k == 27 || k == 3; }
    // the line is closed: the cursor goes back to the start, the line is cleared and written again with the answer in cyan
    void close_line(self, String head, String answer) { self.put("\r\e[2K" + self.bold(head) + self.cyan(answer) + "\n"); }

    // ---- a line with a default
    JexaskResult ask(self, String question, String dflt, String flag) {
        if !self.tty {
            if dflt.len > 0 { JexaskResult r = self.blank(); r.ok = true; r.text = dflt + ""; return r; }
            return self.no_terminal(flag);
        }
        String head = "? " + question + ": ";
        String tail = "";
        if dflt.len > 0 { tail = "(" + dflt + ") "; }
        self.put(self.bold(head) + tail);
        String line = "";
        while true {
            i64 k = self.next_key();
            if self.leaves(k) { self.put("\n"); return self.cancel(); }
            if k == 13 {
                String answer = line + "";
                if answer.len == 0 { answer = dflt + ""; }
                self.close_line(head, answer);
                JexaskResult r = self.blank();
                r.ok = true; r.text = answer + "";
                return r;
            }
            if k == 127 {
                if line.len > 0 {
                    while line.len > 0 && (line[line.len - 1] & 192) == 128 { line = line.slice(0, line.len - 1); }
                    if line.len > 0 { line = line.slice(0, line.len - 1); }
                    self.put("\b \b");
                }
                continue;
            }
            if k >= 32 && k < 1114112 { String ch = Utf8::encode(k); line.append(ch); self.put(ch); }
        }
        return self.cancel();
    }

    // ---- yes or no
    JexaskResult confirm(self, String question, bool dflt_yes, String flag) {
        if !self.tty {
            JexaskResult r = self.blank();
            r.ok = true; r.index = 0; r.text = "No";
            if dflt_yes { r.index = 1; r.text = "Yes"; }
            return r;
        }
        String head = "? " + question + " ";
        String mark = "(y/N) ";
        if dflt_yes { mark = "(Y/n) "; }
        self.put(self.bold(head) + mark);
        while true {
            i64 k = self.next_key();
            if self.leaves(k) { self.put("\n"); return self.cancel(); }
            bool yes = k == 121 || k == 89 || (k == 13 && dflt_yes);
            bool no = k == 110 || k == 78 || (k == 13 && !dflt_yes);
            if yes || no {
                JexaskResult r = self.blank();
                r.ok = true; r.index = 0; r.text = "No";
                if yes { r.index = 1; r.text = "Yes"; }
                self.close_line(head, r.text);
                return r;
            }
        }
        return self.cancel();
    }

    // ---- a list
    bool has_filter(self, String item, String filter) {
        if filter.len == 0 { return true; }
        String a = item.lower();
        String b = filter.lower();
        return a.find(b) >= 0;
    }
    // the numbers of the choices that pass the filter
    i64[] pass(self, String[] items, String filter) {
        i64[] r = arr(8);
        for i = 0 < items.len; i++ { if self.has_filter(items[i], filter) { r.push(i); } }
        return r;
    }
    // draws the question and the list; `drawn` is the number of lines that the last drawing took (0: the first time); returns the lines of this drawing
    i64 draw(self, String question, String[] items, String filter, i64 sel, i64 drawn) {
        if drawn > 0 { self.put("\e[" + stg(drawn) + "A\r\e[J"); }
        i64[] shown = self.pass(items, filter);
        String line = self.bold("? " + question) + "  " + self.cyan("[Use arrows to move, type to filter]");
        if filter.len > 0 { line = line + " " + self.cyan("filter: " + filter); }
        self.put(line + "\n");
        i64 n = 1;
        for j = 0 < shown.len; j++ {
            if j == sel { self.put(self.cyan("> " + items[shown[j]]) + "\n"); } else { self.put("  " + items[shown[j]] + "\n"); }
            n += 1;
        }
        if shown.len == 0 { self.put("  (no match)\n"); n += 1; }
        shown.free();
        return n;
    }
    JexaskResult choose(self, String question, String choices, String flag) {
        if !self.tty { return self.no_terminal(flag); }
        String[] items = choices.split("\n");
        String filter = "";
        i64 sel = 0;
        i64 drawn = self.draw(question, items, filter, sel, 0);
        while true {
            i64 k = self.next_key();
            if self.leaves(k) {
                self.put("\e[" + stg(drawn) + "A\r\e[J");
                items.free();
                return self.cancel();
            }
            i64[] shown = self.pass(items, filter);
            if k == 1114112 && shown.len > 0 { sel = (sel + shown.len - 1) % shown.len; }
            else if k == 1114113 && shown.len > 0 { sel = (sel + 1) % shown.len; }
            else if k == 127 { if filter.len > 0 { while filter.len > 0 && (filter[filter.len - 1] & 192) == 128 { filter = filter.slice(0, filter.len - 1); } filter = filter.slice(0, filter.len - 1); sel = 0; } }
            else if k == 13 {
                if shown.len > 0 {
                    i64 which = shown[sel];
                    self.put("\e[" + stg(drawn) + "A\r\e[J");
                    JexaskResult r = self.blank();
                    r.ok = true; r.text = items[which] + ""; r.index = which;
                    self.put(self.bold("? " + question + " ") + self.cyan(r.text) + "\n");
                    shown.free();
                    items.free();
                    return r;
                }
                shown.free();
                continue;
            }
            else if k >= 32 && k < 1114112 { filter.append(Utf8::encode(k)); sel = 0; }
            else { shown.free(); continue; }
            shown.free();
            drawn = self.draw(question, items, filter, sel, drawn);
        }
        items.free();
        return self.cancel();
    }

    // ---- the message of a wrong subcommand (the form of gh)
    static String unknown_command(String path, String word, String near, String usage_tail, String commands) {
        String o = "unknown command \"" + word + "\" for \"" + path + "\"\n\n";
        if near.len > 0 { o.append("Did you mean this?\n        " + near + "\n\n"); }
        o.append("Usage:  " + path + " " + usage_tail + "\n\nAvailable commands:\n");
        String[] names = commands.split("\n");
        for i = 0 < names.len; i++ { if names[i].len > 0 { o.append("  " + names[i] + "\n"); } }
        names.free();
        return o;
    }
    static String pad(String s, i64 width) { String o = s + ""; while o.len < width { o.push(' '); } return o; }
    // the parts that follow the list of commands in a help page
    static String help_sections(String tool, String topics, String flags, String examples, bool color) {
        String b0 = "";
        String b1 = "";
        if color { b0 = "\e[1m"; b1 = "\e[0m"; }
        String o = "";
        String[] t = topics.split("\n");
        i64 w = 0;
        for i = 0 < t.len; i++ { i64 bar = t[i].find("|"); if bar > w { w = bar; } }
        if topics.len > 0 {
            o.append(b0 + "HELP TOPICS" + b1 + "\n");
            for i = 0 < t.len; i++ { i64 bar = t[i].find("|"); if bar >= 0 { o.append("  " + Jexask::pad(t[i].slice(0, bar) + ":", w + 1) + " " + t[i].slice(bar + 1, t[i].len) + "\n"); } }
            o.append("\n");
        }
        t.free();
        String[] f = flags.split("\n");
        w = 0;
        for i = 0 < f.len; i++ { i64 bar = f[i].find("|"); if bar > w { w = bar; } }
        if flags.len > 0 {
            o.append(b0 + "FLAGS" + b1 + "\n");
            for i = 0 < f.len; i++ { i64 bar = f[i].find("|"); if bar >= 0 { o.append("  " + Jexask::pad(f[i].slice(0, bar), w + 3) + f[i].slice(bar + 1, f[i].len) + "\n"); } }
            o.append("\n");
        }
        f.free();
        if examples.len > 0 {
            o.append(b0 + "EXAMPLES" + b1 + "\n");
            String[] e = examples.split("\n");
            for i = 0 < e.len; i++ { if e[i].len > 0 { o.append("  $ " + e[i] + "\n"); } }
            e.free();
            o.append("\n");
        }
        o.append(b0 + "LEARN MORE" + b1 + "\n  Use `" + tool + " <command> <subcommand> --help` for more information about a command.\n");
        return o;
    }
}
