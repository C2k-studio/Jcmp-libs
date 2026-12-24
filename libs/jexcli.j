// jexcli 0.1.0 -- the command line of a tool as the standard says (docs/CLI-STANDARD.md): declare the commands, flags and arguments once; get the parse, the help pages and the wrong-word messages from that one description.   #import <jexcli>   (license: MPL-2.0)
//   using Jexcli;   // the short form: then write the calls without Jexcli::   (the full form Jexcli::name(...) always works)
//   Jexcli c = Jexcli::make("simucli", "1.2.0", "run programs of other machines");
//   c.command("", "run", "run a program");                    // group, name, one line   (a group is a word that holds commands: c.command("distro", "list", "list the systems"))
//   c.arg("run", "PROGRAM", true);                            // command ("distro list" for a group), a name in capitals, required
//   c.flag("run", "output", "o", "FILE", "where the output goes");     // command, long name, short letter ("" none), the name of its value ("" for a yes / no flag), one line
//   c.choices("run", "format", "text json csv");                // the values that a flag takes (a different one is an error that lists them)
//   c.example("run", "simucli run hello.elf -o out.txt");
//   JexcliResult r = c.parse(Env::args());                    // words[0] is the tool and is skipped
//   if r.exit_code != 0 { jerr << r.message; return; }       // 2 for a wrong word (the message names the level, marks the word with ^, says which was meant and what exists)
//   if r.help { jout << r.message; return; }                  // -h / --help / the word help: the page; r.version: the version line
//   r.group  r.command  r.arg(0)  r.flag("output")  r.has("json")  r.value("format", "text")        // what was typed (a flag may be given by its short letter)
//   c.help_page(78)   c.command_page("run", 78)   c.usage_line("distro list")        // the pages as text, wrapped at a width
// Every tool has -h --help -V --version without declaring them. `--` ends the flags; arguments and flags may mix; `--name VALUE`, `--name=VALUE` and `-n VALUE` are the same. Not here: several short letters in one word (-abc), a flag that may be given twice.
// The order of the checks is the standard's: command or group, subcommand, flags, arguments (count), values. It stops at the first wrong word. A struct that frees itself moves when passed by value: pass a Jexcli^ (@c) to a function.
#import <stdlib>
#import <cli>

struct JexcliResult {
    i64 exit_code;             // 0 ok, 2 a wrong word or a missing part
    bool help;                 // the person asked for help (message has the page)
    bool version;              // the person asked for the version (message has the line)
    String message;            // the page, the version line, or the error text (ends in a new line)
    String group;
    String command;
    String[] args;
    String[] fkeys;            // the long names of the flags that were given
    String[] fvals;            // their values ("true" for a yes / no flag)
    bool made;

    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.message.free(); self.group.free(); self.command.free();
        for i = 0 < self.args.len; i++ { self.args[i].free(); }
        for i = 0 < self.fkeys.len; i++ { self.fkeys[i].free(); self.fvals[i].free(); }
        self.args.free(); self.fkeys.free(); self.fvals.free();
    }
    String arg(self, i64 i) { if i < 0 || i >= self.args.len { return ""; } return self.args[i] + ""; }
    bool has(self, String name) { for i = 0 < self.fkeys.len; i++ { if self.fkeys[i] == name { return true; } } return false; }
    String flag(self, String name) { for i = 0 < self.fkeys.len; i++ { if self.fkeys[i] == name { return self.fvals[i] + ""; } } return ""; }
    String value(self, String name, String fallback) { for i = 0 < self.fkeys.len; i++ { if self.fkeys[i] == name { return self.fvals[i] + ""; } } return fallback + ""; }
}

struct Jexcli {
    String tool;
    String version;
    String summary;
    String[] c_group;          // the commands: group ("" none), name, one line
    String[] c_name;
    String[] c_sum;
    String[] a_cmd;            // the arguments: command path ("distro add"), NAME, "1" when required
    String[] a_name;
    String[] a_req;
    String[] f_cmd;            // the flags: command path, long name, short letter, value name ("" yes / no), one line, choices ("" any)
    String[] f_long;
    String[] f_short;
    String[] f_val;
    String[] f_sum;
    String[] f_choices;
    String[] e_cmd;            // the examples
    String[] e_text;
    bool made;

    static Jexcli make(String tool, String version, String summary) {
        Jexcli c;
        c.tool = tool + ""; c.version = version + ""; c.summary = summary + "";
        c.c_group = arr(8); c.c_name = arr(8); c.c_sum = arr(8);
        c.a_cmd = arr(8); c.a_name = arr(8); c.a_req = arr(8);
        c.f_cmd = arr(8); c.f_long = arr(8); c.f_short = arr(8); c.f_val = arr(8); c.f_sum = arr(8); c.f_choices = arr(8);
        c.e_cmd = arr(8); c.e_text = arr(8);
        c.made = true;
        return c;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.tool.free(); self.version.free(); self.summary.free();
        for i = 0 < self.c_name.len; i++ { self.c_group[i].free(); self.c_name[i].free(); self.c_sum[i].free(); }
        for i = 0 < self.a_cmd.len; i++ { self.a_cmd[i].free(); self.a_name[i].free(); self.a_req[i].free(); }
        for i = 0 < self.f_cmd.len; i++ { self.f_cmd[i].free(); self.f_long[i].free(); self.f_short[i].free(); self.f_val[i].free(); self.f_sum[i].free(); self.f_choices[i].free(); }
        for i = 0 < self.e_cmd.len; i++ { self.e_cmd[i].free(); self.e_text[i].free(); }
        self.c_group.free(); self.c_name.free(); self.c_sum.free(); self.a_cmd.free(); self.a_name.free(); self.a_req.free();
        self.f_cmd.free(); self.f_long.free(); self.f_short.free(); self.f_val.free(); self.f_sum.free(); self.f_choices.free(); self.e_cmd.free(); self.e_text.free();
    }

    // ---- the description
    void command(self, String group, String name, String summary) { self.c_group.push(group + ""); self.c_name.push(name + ""); self.c_sum.push(summary + ""); }
    void arg(self, String cmd, String name, bool required) { self.a_cmd.push(cmd + ""); self.a_name.push(name + ""); if required { self.a_req.push("1"); } else { self.a_req.push("0"); } }
    void flag(self, String cmd, String long_name, String short_letter, String value_name, String summary) {
        self.f_cmd.push(cmd + ""); self.f_long.push(long_name + ""); self.f_short.push(short_letter + ""); self.f_val.push(value_name + ""); self.f_sum.push(summary + ""); self.f_choices.push("");
    }
    void choices(self, String cmd, String long_name, String values) {
        for i = 0 < self.f_long.len; i++ { if self.f_cmd[i] == cmd && self.f_long[i] == long_name { self.f_choices[i] = values + ""; } }
    }
    void example(self, String cmd, String text) { self.e_cmd.push(cmd + ""); self.e_text.push(text + ""); }

    // ---- lookups
    bool is_group(self, String w) { for i = 0 < self.c_group.len; i++ { if self.c_group[i] == w { return true; } } return false; }
    i64 find_command(self, String group, String name) { for i = 0 < self.c_name.len; i++ { if self.c_group[i] == group && self.c_name[i] == name { return i; } } return 0 - 1; }
    // the names of the commands of a group ("" the top level: also the groups) as one text
    String names_in(self, String group) {
        String o = "";
        for i = 0 < self.c_name.len; i++ {
            if self.c_group[i] == group { if o.len > 0 { o.push(' '); } o.append(self.c_name[i]); }
        }
        if group == "" {
            String seen = " ";
            for i = 0 < self.c_group.len; i++ {
                if self.c_group[i].len == 0 { continue; }
                String probe = " " + self.c_group[i] + " ";
                if seen.find(probe) < 0 { if o.len > 0 { o.push(' '); } o.append(self.c_group[i]); seen = seen + self.c_group[i] + " "; }
            }
        }
        return o;
    }
    // the flags of a command path, the two that every command has last
    String flag_names(self, String path) {
        String o = "";
        for i = 0 < self.f_long.len; i++ { if self.f_cmd[i] == path { if o.len > 0 { o.push(' '); } o.append("--" + self.f_long[i]); } }
        if o.len > 0 { o.push(' '); }
        return o + "--help --version";
    }
    i64 find_flag(self, String path, String word) {
        for i = 0 < self.f_long.len; i++ {
            if self.f_cmd[i] != path { continue; }
            if word.starts_with("--") {
                String nm = word.slice(2, word.len);
                if self.f_long[i] == nm { return i; }
            } else if word.starts_with("-") && word.len == 2 && self.f_short[i].len == 1 {
                String nm = word.slice(1, 2);
                if self.f_short[i] == nm { return i; }
            }
        }
        return 0 - 1;
    }
    String args_text(self, String path) {
        String o = "";
        for i = 0 < self.a_cmd.len; i++ {
            if self.a_cmd[i] == path { if o.len > 0 { o.push(' '); } if self.a_req[i] == "1" { o.append(self.a_name[i]); } else { o.append("[" + self.a_name[i] + "]"); } }
        }
        return o;
    }
    i64 required_args(self, String path) { i64 n = 0; for i = 0 < self.a_cmd.len; i++ { if self.a_cmd[i] == path && self.a_req[i] == "1" { n += 1; } } return n; }
    i64 max_args(self, String path) { i64 n = 0; for i = 0 < self.a_cmd.len; i++ { if self.a_cmd[i] == path { n += 1; } } return n; }

    // ---- pages
    String usage_line(self, String path) {
        String o = "usage: " + self.tool;
        if path.len > 0 { o = o + " " + path; }
        String a = self.args_text(path);
        if a.len > 0 { o = o + " " + a; }
        return o + " [flags]";
    }
    // the line of ^ marks under the last word of `line`
    String marked(self, String line, String word) {
        i64 at = line.len - word.len;
        String m = "";
        for i = 0 < Cli::width(line.slice(0, at)); i++ { m.push(' '); }
        for i = 0 < Cli::width(word); i++ { m.push('^'); }
        return m;
    }
    String help_page(self, i64 width) {
        String o = self.tool + " " + self.version + ": " + self.summary + "\n\nUSAGE\n  " + self.tool + " [GROUP] COMMAND [ARGUMENTS] [FLAGS]\n";
        String groups = " ";
        o.append("\nCOMMANDS\n");
        for i = 0 < self.c_name.len; i++ {
            if self.c_group[i].len == 0 { o.append("  " + Cli::pad(self.c_name[i], 14) + " " + Cli::clip(self.c_sum[i], width - 18) + "\n"); }
        }
        for i = 0 < self.c_group.len; i++ {
            String g = self.c_group[i] + "";
            String gprobe = " " + g + " ";
            if g.len > 0 && groups.find(gprobe) < 0 {
                groups = groups + g + " ";
                o.append("\n" + g.upper() + " COMMANDS\n");
                for k = 0 < self.c_name.len; k++ { if self.c_group[k] == g { o.append("  " + Cli::pad(g + " " + self.c_name[k], 14) + " " + Cli::clip(self.c_sum[k], width - 18) + "\n"); } }
            }
        }
        o.append("\nFLAGS\n  -h, --help      show help\n  -V, --version   show the version\n");
        o.append("\nLEARN MORE\n  " + self.tool + " COMMAND --help      the page of one command\n");
        return o;
    }
    String command_page(self, String path, i64 width) {
        String[] w = path.split(" ");
        String group = "";
        String name = path + "";
        if w.len == 2 { group = w[0] + ""; name = w[1] + ""; }
        i64 ci = self.find_command(group, name);
        String sum = "";
        if ci >= 0 { sum = self.c_sum[ci] + ""; }
        String o = "USAGE\n  " + self.usage_line(path).slice(7, self.usage_line(path).len) + "\n\n" + Cli::wrap(sum, width) + "\n";
        i64 na = self.max_args(path);
        if na > 0 {
            o.append("\nARGUMENTS\n");
            for i = 0 < self.a_cmd.len; i++ { if self.a_cmd[i] == path { String q = ""; if self.a_req[i] == "0" { q = "  (optional)"; } o.append("  " + self.a_name[i] + q + "\n"); } }
        }
        o.append("\nFLAGS\n");
        for i = 0 < self.f_long.len; i++ {
            if self.f_cmd[i] != path { continue; }
            String head = "";
            if self.f_short[i].len > 0 { head = "-" + self.f_short[i] + ", "; } else { head = "    "; }
            head = head + "--" + self.f_long[i];
            if self.f_val[i].len > 0 { head = head + " " + self.f_val[i]; }
            String sm = self.f_sum[i] + "";
            if self.f_choices[i].len > 0 { sm = sm + " (" + self.f_choices[i] + ")"; }
            o.append("  " + Cli::pad(head, 24) + " " + sm + "\n");
        }
        o.append("  -h, --help               show this page\n  -V, --version            show the version\n");
        bool any = false;
        for i = 0 < self.e_cmd.len; i++ { if self.e_cmd[i] == path { if !any { o.append("\nEXAMPLES\n"); any = true; } o.append("  " + self.e_text[i] + "\n"); } }
        return o;
    }

    // ---- parse
    static JexcliResult blank() {
        JexcliResult r;
        r.exit_code = 0; r.help = false; r.version = false; r.message = ""; r.group = ""; r.command = "";
        r.args = arr(4); r.fkeys = arr(4); r.fvals = arr(4); r.made = true;
        return r;
    }
    JexcliResult wrong(self, String text) {
        JexcliResult r = Jexcli::blank();
        r.exit_code = 2;
        r.message = text + "";
        return r;
    }
    // the message for a word that is not in the list `names` of the level `level_name` ("command", "subcommand of distro"): the standard's three parts
    String unknown_word(self, String prefix_words, String word, String names, String kind_text, String list_label, String help_cmd) {
        String line = "  " + self.tool;
        if prefix_words.len > 0 { line = line + " " + prefix_words; }
        line = line + " " + word;
        String o = self.tool + ": " + kind_text + "\n\n" + line + "\n" + self.marked(line, word) + "\n";
        String near = Cli::nearest(word, names);
        if near.len > 0 {
            String lead = self.tool;
            if prefix_words.len > 0 { lead = lead + " " + prefix_words; }
            o.append("\ndid you mean:  " + lead + " " + near + "\n");
        }
        o.append("\n" + list_label + ": " + names + "\n");
        o.append("see: " + help_cmd + "\n");
        return o;
    }

    JexcliResult parse(self, String[] words) {
        JexcliResult r = Jexcli::blank();
        String group = "";
        String cmd = "";
        String path = "";
        bool flags_done = false;
        i64 stage = 0;              // 0 expect a command or group, 1 expect a subcommand, 2 command known
        for i = 1 < words.len; i++ {
            String w = words[i] + "";
            if !flags_done && w == "--" { flags_done = true; continue; }
            bool is_flag = !flags_done && w.starts_with("-") && w.len > 1;
            if is_flag {
                String name = w;
                String given = "";
                bool has_given = false;
                i64 eq = w.find("=");
                if w.starts_with("--") && eq > 0 { name = w.slice(0, eq); given = w.slice(eq + 1, w.len); has_given = true; }
                if name == "-h" || name == "--help" {
                    r.help = true;
                    if stage == 2 { r.message = self.command_page(path, 78); } else { r.message = self.help_page(78); }
                    r.group = group + ""; r.command = cmd + "";
                    return r;
                }
                if name == "-V" || name == "--version" { r.version = true; r.message = self.tool + " " + self.version + "\n"; return r; }
                if stage < 2 { return self.wrong(self.tool + ": the flag \"" + name + "\" comes after the command\nsee: " + self.tool + " help\n"); }
                i64 fi = self.find_flag(path, name);
                if fi < 0 {
                    String o = self.tool + ": \"" + name + "\" is not a flag of \"" + path + "\"\n";
                    String near = Cli::nearest(name, self.flag_names(path));
                    if near.len > 0 { o.append("did you mean:  " + near + "\n"); }
                    o.append("flags of " + path + ": " + self.flag_names(path) + "\n");
                    return self.wrong(o);
                }
                String val = "true";
                if self.f_val[fi].len > 0 {
                    if has_given { val = given + ""; }
                    else if i + 1 < words.len { i += 1; val = words[i] + ""; }
                    else { return self.wrong(self.tool + ": --" + self.f_long[fi] + " needs a value (" + self.f_val[fi] + ")\n" + self.usage_line(path) + "\n"); }
                    String chs = " " + self.f_choices[fi] + " ";
                    String vprobe = " " + val + " ";
                    if self.f_choices[fi].len > 0 && chs.find(vprobe) < 0 {
                        return self.wrong(self.tool + ": --" + self.f_long[fi] + ": \"" + val + "\" is not one of: " + self.f_choices[fi] + "\n");
                    }
                } else if has_given { return self.wrong(self.tool + ": --" + self.f_long[fi] + " takes no value\n"); }
                r.fkeys.push(self.f_long[fi] + ""); r.fvals.push(val);
                continue;
            }
            // a word that is not a flag
            if stage == 0 {
                bool help_word = w == "help";
                if help_word { help_word = !self.is_group("help"); }
                if help_word { help_word = self.find_command("", "help") < 0; }
                if help_word {
                    // `tool help` and `tool help COMMAND`
                    r.help = true;
                    if i + 1 < words.len {
                        String p = words[i + 1] + "";
                        if i + 2 < words.len { p = p + " " + words[i + 2]; }
                        r.message = self.command_page(p, 78);
                    } else { r.message = self.help_page(78); }
                    return r;
                }
                if self.is_group(w) { group = w + ""; stage = 1; continue; }
                if self.find_command("", w) >= 0 { cmd = w + ""; path = w + ""; stage = 2; continue; }
                String names = self.names_in("");
                return self.wrong(self.unknown_word("", w, names, "unknown command \"" + w + "\"", "commands", self.tool + " help"));
            }
            if stage == 1 {
                if self.find_command(group, w) >= 0 { cmd = w + ""; path = group + " " + w; stage = 2; continue; }
                return self.wrong(self.unknown_word(group, w, self.names_in(group), "\"" + w + "\" is not a subcommand of \"" + group + "\"", "subcommands of " + group, self.tool + " help " + group));
            }
            r.args.push(w);
        }
        if stage == 0 { r.help = true; r.message = self.help_page(78); return r; }
        if stage == 1 {
            String o = self.tool + ": " + group + " needs a subcommand\nsubcommands of " + group + ": " + self.names_in(group) + "\nsee: " + self.tool + " help " + group + "\n";
            return self.wrong(o);
        }
        r.group = group + ""; r.command = cmd + "";
        i64 need = self.required_args(path);
        if r.args.len < need {
            String missing = "";
            i64 seen = 0;
            for i = 0 < self.a_cmd.len; i++ { if self.a_cmd[i] == path { if seen == r.args.len { missing = self.a_name[i] + ""; break; } seen += 1; } }
            String o = self.tool + ": " + path + " needs " + missing + "\n" + self.usage_line(path) + "\n";
            JexcliResult e = self.wrong(o);
            r.free();
            return e;
        }
        if r.args.len > self.max_args(path) {
            String o = self.tool + ": " + path + " takes at most " + stg(self.max_args(path)) + " arguments, got " + stg(r.args.len) + "\n" + self.usage_line(path) + "\n";
            JexcliResult e = self.wrong(o);
            r.free();
            return e;
        }
        return r;
    }
}
