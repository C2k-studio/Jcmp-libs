// jexgui 0.1.0 -- a graphical user interface frame for an app: the widgets of <ui> on any Canvas2d (SoftCanvas, GlCanvas, TermCanvas ...), the screens, events and timers of <app>, and one place that takes the touch and the keys and runs a frame.   #import <jexgui>   (license: MPL-2.0)
//   using Jexgui;   // the short form: then write the calls without Jexgui::   (the full form Jexgui::name(...) always works)
//   void screen(void^ ctx) {                                       // your drawing of one frame: the widgets are called every frame, from the top down
//       Jexgui^ g = (Jexgui^)ctx;
//       g^.ui.title("HOME");
//       if g^.ui.button("PLAY") { g^.app.push("game"); }
//       g^.ui.toggle("SOUND", @sound);
//   }
//   Jexgui g = Jexgui::make("mygame", 400.0, 300.0);                // the name of the app (its settings folder), the size in design units
//   bool shown = g.frame(@canvas, Time::now_ms(), screen, @g);     // one frame: the clock of the app moves, the widgets are drawn, true when the picture changed (show it only then: Ui::changed)
//   g.touch(1, x, y);   g.touch(2, x, y);   g.touch(3, x, y);       // a finger down, moving, up (put in before the frame; the same numbers as <ui>)
//   g.key(97);                                                       // a key: becomes the event "key" of the app
//   while g.app.next() { ... g.app.kind  g.app.event_name()  g.app.x ... }      // the events: start, key, timer, quit, back ...
// This is the glue of the front: nothing in it draws (<ui> does) and nothing in it keeps the screens (<app> does); it puts the touch into the Ui and the events into the App, runs the frame in the right order, and says whether the frame changed.
// The window itself (opening it, the real touch events) is the job of <popupcanvas> / <glapp> / <gpu>: give their canvas to frame(). With a SoftCanvas the whole thing runs without a display (tests, pictures).
#import <stdlib>
#import <app>
#import <ui>

struct Jexgui {
    App app;
    Ui ui;
    double w;
    double h;
    bool shown;
    i64 frames;
    bool made;

    static Jexgui make(String name, double w, double h) {
        Jexgui g;
        g.app = App::make(name);
        g.ui.start();
        g.ui.design = w;
        g.w = w;
        g.h = h;
        g.shown = false;
        g.frames = 0;
        g.made = true;
        return g;
    }
    void free(self) {
        if !self.made { return; }
        self.made = false;
        self.app.free();
    }
    // a finger: 1 down, 2 move, 3 up (x and y in the dots of the canvas); also the event "touch" of the app with the place
    void touch(self, i64 action, i64 x, i64 y) {
        self.ui.touch(action, x, y);
        if action == 1 { self.app.post("touch", "down", x, y); }
        if action == 3 { self.app.post("touch", "up", x, y); }
    }
    void key(self, i64 code) { self.app.post("key", "", code, 0); }
    // one frame on `c`: the app's clock moves to now_ms, the Ui takes the canvas, `draw(ctx)` calls the widgets, the Ui ends; the answer is true when the picture is not the same as the last frame
    bool frame(self, Canvas2d^ c, i64 now_ms, void(void^)^ draw, void^ ctx) {
        self.app.tick(now_ms);
        self.ui.set_time((double)now_ms / 1000.0);
        self.ui.begin(c, self.w, self.h);
        draw(ctx);
        self.ui.end();
        self.frames += 1;
        self.shown = self.ui.changed();
        return self.shown;
    }
}
