// animsfx 0.4.0 -- the sounds of the animations, made in code (no sound files): a sound is a few tones, sweeps and beeps put together and written as a WAV file
// (16 bit, mono, 22050 Hz).   #import <animsfx>
//   Sfx::names()                 the names, one string: "radar_ping radar_sweep radar_tick sonar_ping scanner_sweep target_lock target_acquired target_lost proximity_alert biometric_scan signal_detected"
//   Sfx::wav(name)               the bytes of the WAV file of a sound ("" for a name that is not known)
//   Sfx::samples(name)           how many samples it has (the length of the sound = samples / 22050 s)
//   Sfx::file(name)              the path of the WAV file in the folder of the temporary files (made when it is not there); "" when it cannot be made
//   Sfx::play(name)              plays it: inside the app cmf by its `play` (library exapi); elsewhere (Termux and other terminals) with a player found in PATH (paplay aplay afplay play mpv ffplay termux-media-player); else the bell (BEL). true when something was asked.
//   Sfx::real()                  true when a sound can really be heard (the app or a player): a tool plays a tick of a radar only then
//   Sfx::found(path)             "if the check finds a file there is a sound": plays signal_detected when the file is there (a real file), nothing when it is not
// The sounds (the owner's list, 2026-12-15): Radar Ping (a ping of a radar that finds a signal), Radar Sweep (the sweep of a radar), Sonar Ping (a ping of a sonar under the water),
// Scanner Sweep (a scanner that sweeps past), Target Lock (the lock on a target), Target Acquired (a target is found), Target Lost (a target is lost), Proximity Alert (a thing
// comes near), Biometric Scan (a scan of a finger or a face), Signal Detected (a signal is found), Radar Tick (one quiet blip of the sweep as it turns, for a radar page that stays up).
#import <stdlib>
#import <math>
#import <exapi>

i64 SFX_RATE = 22050;
bool g_sfx_player_set;
String g_sfx_player;                   // null until Sfx::player() sets it

struct Sfx {
    static String names() { return "radar_ping radar_sweep radar_tick sonar_ping scanner_sweep target_lock target_acquired target_lost proximity_alert biometric_scan signal_detected"; }

    // ---- the parts (pure): a tone, a sweep and a silence put in a list of samples
    // adds a tone: `freq` Hz from `start` ms for `len` ms, amplitude `amp` (0..1000), a soft start of 4 ms and a decay that dies with the rate `decay` (per second, 0 = none)
    static void tone(double[] s, i64 start_ms, i64 len_ms, double freq, i64 amp, double decay) {
        i64 from = start_ms * 22050 / 1000;
        i64 n = len_ms * 22050 / 1000;
        for i = 0 < n; i++ {
            i64 at = from + i;
            if at >= s.len { break; }
            double t = (double)i / 22050.0;
            double attack = 1.0;
            if i < 88 { attack = (double)i / 88.0; }
            double fade = 1.0;
            if decay > 0.0 { fade = Math::exp(0.0 - decay * t); }
            double tail = 1.0;
            i64 left = n - i;
            if left < 110 { tail = (double)left / 110.0; }                      // the last 5 ms go to zero: no click
            s[at] = s[at] + Math::sin(6.283185307 * freq * t) * (double)amp * attack * fade * tail;
        }
    }

    // a sweep from f0 to f1 (Hz) in len ms; `wobble` is the depth of a tremolo (0..1) of 14 Hz
    static void sweep(double[] s, i64 start_ms, i64 len_ms, double f0, double f1, i64 amp, double wobble) {
        i64 from = start_ms * 22050 / 1000;
        i64 n = len_ms * 22050 / 1000;
        double phase = 0.0;
        for i = 0 < n; i++ {
            i64 at = from + i;
            if at >= s.len { break; }
            double p = (double)i / (double)n;
            double f = f0 + (f1 - f0) * p;
            phase = phase + 6.283185307 * f / 22050.0;
            double env = Math::sin(3.141592653 * p);                              // up and down
            double trem = 1.0 - wobble + wobble * (0.5 + 0.5 * Math::sin(6.283185307 * 14.0 * (double)i / 22050.0));
            s[at] = s[at] + Math::sin(phase) * (double)amp * env * trem;
        }
    }

    static i64 length_ms(String name) {
        if name == "radar_ping" { return 1500; }
        if name == "radar_tick" { return 90; }
        if name == "radar_sweep" { return 900; }
        if name == "sonar_ping" { return 1100; }
        if name == "scanner_sweep" { return 700; }
        if name == "target_lock" { return 700; }
        if name == "target_acquired" { return 450; }
        if name == "target_lost" { return 600; }
        if name == "proximity_alert" { return 900; }
        if name == "biometric_scan" { return 1000; }
        if name == "signal_detected" { return 350; }
        return 0;
    }

    // the samples of a sound as numbers in -32000..32000
    static double[] make(String name) {
        i64 ms = Sfx::length_ms(name);
        double[] s = arr(1);
        if ms == 0 { return s; }
        s = arr(ms * 22050 / 1000 + 1);
        for i = 0 < ms * 22050 / 1000; i++ { s.push(0.0); }
        if name == "radar_ping" {
            // the ping of a radar that finds a signal: a bright tone with a short drop in pitch, then the echoes that come back one after another, each weaker and lower
            Sfx::tone(s, 0, 700, 1000.0, 8500, 4.5);                           // the body of the ping: a clear tone that rings and fades slowly
            Sfx::tone(s, 0, 500, 500.0, 3500, 5.0);                            // an octave below: it makes the ping round
            Sfx::tone(s, 0, 380, 2000.0, 2200, 8.0);                           // the bright overtone
            Sfx::tone(s, 0, 220, 3000.0, 900, 14.0);                           // the click of the start
            Sfx::tone(s, 330, 600, 980.0, 4200, 5.5);                          // the echoes come back, each weaker, lower and later
            Sfx::tone(s, 700, 500, 940.0, 2200, 6.0);
            Sfx::tone(s, 1060, 420, 900.0, 1100, 7.0);
        } else if name == "radar_sweep" {
            Sfx::sweep(s, 0, 900, 350.0, 1100.0, 7000, 0.35);
        } else if name == "radar_tick" {
            // one quiet, short blip (not a tone that rings on): a radar page that stays up plays this every turn of the sweep, softer than radar_ping
            Sfx::tone(s, 0, 70, 1800.0, 14000, 18.0);
        } else if name == "sonar_ping" {
            Sfx::tone(s, 0, 500, 880.0, 9000, 5.0);
            Sfx::tone(s, 0, 500, 1760.0, 1800, 7.0);
            Sfx::tone(s, 520, 560, 880.0, 3000, 5.0);                          // the echo that comes back
        } else if name == "scanner_sweep" {
            Sfx::sweep(s, 0, 350, 300.0, 1500.0, 6500, 0.0);
            Sfx::sweep(s, 350, 350, 1500.0, 300.0, 5000, 0.0);
        } else if name == "target_lock" {
            Sfx::tone(s, 0, 70, 1500.0, 7000, 0.0);
            Sfx::tone(s, 130, 70, 1500.0, 7000, 0.0);
            Sfx::tone(s, 260, 70, 1500.0, 7000, 0.0);
            Sfx::tone(s, 390, 300, 2000.0, 7000, 4.0);
        } else if name == "target_acquired" {
            Sfx::tone(s, 0, 140, 880.0, 8000, 6.0);
            Sfx::tone(s, 150, 280, 1320.0, 8000, 7.0);
        } else if name == "target_lost" {
            Sfx::sweep(s, 0, 600, 900.0, 300.0, 7500, 0.2);
        } else if name == "proximity_alert" {
            for k = 0 < 4; k++ { Sfx::tone(s, k * 220, 110, 1000.0, 7500, 0.0); }
        } else if name == "biometric_scan" {
            Sfx::sweep(s, 0, 500, 500.0, 1400.0, 5500, 0.5);
            Sfx::sweep(s, 500, 400, 1400.0, 500.0, 5500, 0.5);
            Sfx::tone(s, 880, 110, 1900.0, 6000, 12.0);                       // the beep that says it is done
        } else if name == "signal_detected" {
            Sfx::tone(s, 0, 110, 1760.0, 8000, 9.0);
            Sfx::tone(s, 120, 200, 2217.0, 8000, 8.0);
        }
        for i = 0 < s.len; i++ {
            if s[i] > 30000.0 { s[i] = 30000.0; }
            if s[i] < 0.0 - 30000.0 { s[i] = 0.0 - 30000.0; }
        }
        return s;
    }

    static i64 samples(String name) { return Sfx::make(name).len; }

    static void le16(String o, i64 v) { o.push((char)(v & 255)); o.push((char)((v >> 8) & 255)); }
    static void le32(String o, i64 v) { Sfx::le16(o, v & 65535); Sfx::le16(o, (v >> 16) & 65535); }

    // the bytes of the WAV file ("" for an unknown name)
    static String wav(String name) {
        double[] s = Sfx::make(name);
        if s.len < 2 { return ""; }
        i64 n = s.len;
        String o = "";
        o = o + "RIFF";
        Sfx::le32(o, 36 + n * 2);
        o = o + "WAVEfmt ";
        Sfx::le32(o, 16);
        Sfx::le16(o, 1);                                  // PCM
        Sfx::le16(o, 1);                                  // mono
        Sfx::le32(o, 22050);
        Sfx::le32(o, 22050 * 2);
        Sfx::le16(o, 2);
        Sfx::le16(o, 16);
        o = o + "data";
        Sfx::le32(o, n * 2);
        for i = 0 < n; i++ {
            i64 v = (i64)s[i];
            if v < 0 { v = v + 65536; }
            Sfx::le16(o, v);
        }
        return o;
    }

    static String file(String name) {
        String body = Sfx::wav(name);
        if body.len == 0 { return ""; }
        String dir = Env::get("TMPDIR").or("/tmp");
        String path = dir + "/animsfx-" + name + ".wav";
        if Fs::exists(path) { return path; }
        Result<i64, Error> w = Fs::write_bytes(path, body);
        if !w.is_ok() { return ""; }
        return path;
    }

    // a program that plays a WAV file where the app cmf is not there (Termux and other terminals): the first that is found in the folders of PATH ("" none). The words after the
    // file name hide what the player says. Termux: `termux-media-player` (the app Termux:API), `play` of sox, `mpv`; Linux: `paplay`, `aplay`; macOS: `afplay`; `ffplay` anywhere.
    static String player() {
        if g_sfx_player_set { return g_sfx_player; }
        g_sfx_player_set = true;
        g_sfx_player = "";
        String path = Env::get("PATH").or("");
        String[] dirs = path.split(":");
        String[] names = "paplay aplay afplay play mpv ffplay termux-media-player".split(" ");
        for n = 0 < names.len; n++ {
            for d = 0 < dirs.len; d++ {
                String cand = dirs[d] + "/" + names[n];
                if g_sfx_player.len == 0 && Fs::exists(cand) { g_sfx_player = names[n] + ""; }
            }
        }
        return g_sfx_player;
    }

    // true when a sound can really be heard: in the app cmf, or with a player (a plain bell is not "real": the tick of a radar would only click)
    static bool real() {
        if Ex::inside() { return true; }
        String pl = Sfx::player();
        return pl.len > 0;
    }

    static bool play(String name) {
        if Ex::inside() {
            String p = Sfx::file(name);
            if p.len == 0 { return false; }
            return Ex::play(p);
        }
        String pl = Sfx::player();
        bool screen = Sys::isatty(1) == 0 || Sys::isatty(2) == 0;                 // a person is there (a pipe or a script hears nothing)
        if pl.len > 0 && screen {
            String p2 = Sfx::file(name);
            if p2.len == 0 { return false; }
            String quiet = " >/dev/null 2>&1";
            String cmd = pl + " " + p2 + quiet;
            if pl == "play" { cmd = "play -q " + p2 + quiet; }
            if pl == "mpv" { cmd = "mpv --really-quiet --no-video " + p2 + quiet; }
            if pl == "ffplay" { cmd = "ffplay -nodisp -autoexit -loglevel quiet " + p2 + quiet; }
            if pl == "termux-media-player" { cmd = "termux-media-player play " + p2 + quiet; }
            i64 pid = Sys::fork();
            if pid < 0 { return false; }
            if pid == 0 {                                                  // the player runs in a process of its own: the picture does not wait for the sound
                String[] sa = arr(2);
                sa.push("-c"); sa.push(cmd);
                Proc::run("sh", sa);
                Sys::exit(0);
            }
            return true;
        }
        if Sys::isatty(1) == 0 { jout << "\x07"; return true; }                // a plain terminal: the bell
        return false;
    }

    // the check found a file: a sound (only when the file is really there)
    static bool found(String path) {
        if !Fs::exists(path) { return false; }
        return Sfx::play("signal_detected");
    }
}
