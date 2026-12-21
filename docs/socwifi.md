# `<socwifi>` — the WiFi networks around you: a scan, with the strength, the channel and the kind of security of each

Version 0.1.0 · source: [`libs/socwifi.j`](../libs/socwifi.j) · license MPL-2.0

## Install and use

```
jex install socwifi exapi        # fetch it (once)
jex list                   # every library; a * marks the ones installed
jex remove socwifi         # take it away
```

In your program:

```
#import <exapi>
#import <socwifi>
```

Build: `jexcmp program.jex -o program`

It uses: [`<exapi>`](exapi.md) (installed with the same command above).

## About (the header of the library)

```
socwifi 0.1.0 -- the WiFi networks around you: a scan, with the strength, the channel and the kind of security of each.   #import <socwifi>   (license: MPL-2.0)
using Socwifi;   // the short form: then write the calls without Socwifi::   (the full form Socwifi::name(...) always works)
Socwifi w = Socwifi::scan();
if !w.ok() { jout << w.why() << "\n"; }
for i in 0..w.count() { jout << w.ssid(i) << "  " << w.dbm(i) << " dBm  ch " << w.channel(i) << "  " << w.security(i) << "\n"; }
w.strongest()                           // the number of the strongest network, -1 when there is none
It works inside the app cmf (the app has the permission of the phone: Android lets only an app scan) and on Linux where nmcli is (NetworkManager). Each way is tried in that
order; when none works, ok() is false and why() says in words what is needed. The reading of the answers is its own function (parse_app, parse_nmcli) so that it is tested
without a radio. A network that has no name (a hidden one) has the ssid "". The strength is in dBm (-30 very strong .. -90 very weak).
```

## Example

File `examples/socwifi.jex`; build and run it:

```
jexcmp examples/socwifi.jex -o socwifi && ./socwifi
```

```jex
// the WiFi networks around: the strength, the channel and the security of each (inside the app cmf, or on Linux with nmcli)
#import <stdlib>
#import <socwifi>
using Socwifi;

fnv main() {
    Socwifi w = scan();
    if !w.ok() { jout << w.why() << "\n"; return; }
    for i in 0..w.count() { jout << w.ssid(i) << "  " << w.dbm(i) << " dBm  ch " << w.channel(i) << "  " << w.security(i) << "\n"; }
    i64 s = w.strongest();
    if s >= 0 { jout << "the strongest: " << w.ssid(s) << "\n"; }
}
```

What it prints:

```
a WiFi scan needs the app cmf (the phone lets only an app scan) or nmcli (NetworkManager on Linux); neither is here
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Socwifi`

| field | type | what it is |
|---|---|---|
| `ss` | `String[]` | the names |
| `bs` | `String[]` | the addresses of the access points (BSSID) |
| `sc` | `String[]` | the words about security as they came (WPA2-PSK, [WPA2-PSK-CCMP][ESS] ...) |
| `dbm_` | `i64[]` | the strength in dBm |
| `mhz_` | `i64[]` | the frequency in MHz |
| `err` | `String` | "" when the scan worked; else why not |

| call | gives | what it does |
|---|---|---|
| `x.free()` | `void` |  |
| `Socwifi::empty()` | `Socwifi` |  |
| `Socwifi::num(String t, i64 fallback)` | `i64` | a whole number from a text ("-61", " 2412 "); `fallback` when it is not one |
| `x.add(String ssid, String bssid, i64 dbm, i64 mhz, String caps)` | `fnv` |  |
| `Socwifi::parse_app(String text)` | `Socwifi` | the lines that the app cmf gives:  SSID\|BSSID\|dBm\|MHz\|SECURITY  (a line with fewer than 5 parts is skipped) |
| `Socwifi::parse_nmcli(String text)` | `Socwifi` | the lines of  nmcli -t -f SSID,BSSID,SIGNAL,FREQ,SECURITY dev wifi list  (the colons inside a BSSID are written \: ; the signal is a percent: 0..100 % = -100..-50 dBm) |
| `Socwifi::have(String prog)` | `bool` | true when the program is on the machine (the shell finds it) |
| `Socwifi::scan()` | `Socwifi` | look around: the app cmf first, then nmcli |
| `x.ok()` | `bool` |  |
| `x.why()` | `String` |  |
| `x.count()` | `i64` |  |
| `x.ssid(i64 i)` | `String` |  |
| `x.bssid(i64 i)` | `String` |  |
| `x.dbm(i64 i)` | `i64` |  |
| `x.mhz(i64 i)` | `i64` |  |
| `x.caps(i64 i)` | `String` |  |
| `Socwifi::channel_of(i64 mhz)` | `i64` | the number of the channel (IEEE 802.11: 2.4 GHz 1..14, 5 GHz 32..177, 6 GHz 1..233); 0 when the frequency is none of them |
| `x.channel(i64 i)` | `i64` |  |
| `Socwifi::security_of(String caps)` | `String` | "open", "WEP", "WPA", "WPA2" or "WPA3" from the words about security (the best one that is named) |
| `x.security(i64 i)` | `String` |  |
| `x.strongest()` | `i64` | the number of the strongest network (the largest dBm); -1 when there is none |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
