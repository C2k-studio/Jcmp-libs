// dialog 0.1.1 -- conversations with choices, written in a plain text file.   #import <dialog>   (license: MPL-2.0)
//   using Dialog;   // the short form: then write the calls without Dialog::   (the full form Dialog::name(...) always works)
//   == start                      a place in the talk
//   Lan: Good morning!            lines to show, one after the other
//   Lan: Did you water the field?
//   > Yes -> thanks               a choice: the text, "->", the place it goes to
//   > Not yet -> remind
//   == thanks
//   Lan: You are kind.            a place with no choices ends the talk  (or "> Bye -> end")
//
//   Dialog d = Dialog::parse(text);
//   d.go("start");                       // false when there is no such place
//   while !d.over() {
//       for i = 0 < d.lines.len; i++ { jout << d.lines[i] << "\n"; }
//       for i = 0 < d.choices.len; i++ { jout << i + 1 << ". " << d.choices[i] << "\n"; }
//       if d.choices.len == 0 { break; }
//       d.choose(Input::line().to_int() - 1);
//   }
//   String bad = d.check();              // "" when every "->" goes to a place that is there
#import <stdlib>

struct Dialog {
    String[] all;                 // the lines of the file
    String[] places;              // the names after ==
    i64[] starts;                 // the line after the name
    String[] lines;               // what is shown now
    String[] choices;
    String[] targets;
    bool ended;

    static Dialog parse(String text) {
        Dialog d;
        d.all = arr(32);
        d.places = arr(8);
        d.starts = arr(8);
        d.lines = arr(8);
        d.choices = arr(4);
        d.targets = arr(4);
        d.ended = true;
        String[] src = text.split("\n");
        for i = 0 < src.len; i++ {
            String l = src[i].trim() + "";
            if l.len == 0 || l.starts_with("#") { continue; }
            if l.starts_with("==") {
                String name = l.slice(2, l.len).trim() + "";
                d.places.push(name);
                d.starts.push(d.all.len + 1);
            }
            d.all.push(l);
        }
        return d;
    }
    i64 find(self, String place) {
        for i = 0 < self.places.len; i++ { if self.places[i] == place { return i; } }
        return 0 - 1;
    }
    bool go(self, String place) {
        self.lines = arr(8);
        self.choices = arr(4);
        self.targets = arr(4);
        if place == "end" { self.ended = true; return true; }
        i64 p = self.find(place);
        if p < 0 { self.ended = true; return false; }
        self.ended = false;
        i64 i = self.starts[p];
        while i < self.all.len {
            String l = self.all[i] + "";
            if l.starts_with("==") { break; }
            if l.starts_with(">") {
                String c = l.slice(1, l.len).trim() + "";
                i64 a = c.find("->");
                if a >= 0 {
                    String label = c.slice(0, a).trim() + "";
                    String to = c.slice(a + 2, c.len).trim() + "";
                    self.choices.push(label);
                    self.targets.push(to);
                }
            } else { self.lines.push(l); }
            i += 1;
        }
        return true;
    }
    bool over(self) { return self.ended; }
    bool choose(self, i64 n) {
        if n < 0 || n >= self.targets.len { return false; }
        String to = self.targets[n] + "";
        return self.go(to);
    }
    // the first choice that goes nowhere, "" when all is well
    String check(self) {
        for i = 0 < self.all.len; i++ {
            String l = self.all[i] + "";
            if !l.starts_with(">") { continue; }
            i64 a = l.find("->");
            if a < 0 { return "a choice without ->: " + l; }
            String to = l.slice(a + 2, l.len).trim() + "";
            if to != "end" && self.find(to) < 0 { return "no place called " + to; }
        }
        return "";
    }
}
