# animsfx: the sounds of the animations (made in code)

```
#import <animsfx>
Sfx::play("radar_ping");                 // the scan is done
if Sfx::found("/sdcard/Music/a.mp3") { }  // plays signal_detected when the file is really there
```

The ten sounds (owner, 2026-12-15), made of tones and sweeps, 16 bit mono 22050 Hz, no sound files:

| Name | What it says | How it sounds |
|---|---|---|
| `radar_ping` | a radar finds a signal | a short ping (1300 Hz) and a weak echo |
| `radar_sweep` | the sweep of a radar | a soft sweep up (350 to 1100 Hz) |
| `sonar_ping` | a sonar under the water | a long low ping (880 Hz) and the echo that comes back |
| `scanner_sweep` | a scanner passes | a sweep up and down (300 to 1500 Hz) |
| `target_lock` | the lock on a target | three quick beeps and a steady tone |
| `target_acquired` | a target is found | two notes going up (880, 1320 Hz) |
| `target_lost` | a target is lost | a sweep going down (900 to 300 Hz) |
| `proximity_alert` | something comes near | four fast beeps (1000 Hz) |
| `biometric_scan` | a finger or a face is scanned | a sweep up and down with a beep at the end |
| `signal_detected` | a signal is found | two quick blips (1760, 2217 Hz) |

* `Sfx::names()`, `Sfx::wav(name)` (the bytes of the file), `Sfx::samples(name)`, `Sfx::file(name)` (written once in `$TMPDIR`).
* `Sfx::play(name)`: inside the app cmf it is played by the `play` of the app (library `exapi`); on a plain terminal the bell (BEL) rings; no terminal: nothing.
* `Sfx::found(path)`: "if the check finds a file, there is a sound": plays `signal_detected` when the file is there.
* The tool decides where a sound goes: `cnf search` plays `target_acquired` at the first hit and `radar_ping` at the end of a scan.
