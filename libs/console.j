// console 0.1.1 -- text on the console of a machine without an OS (a #target with a console line: a byte register of a UART).   #import <console>
//   using Console;   // the short form: then write the calls without Console::   (the full form Console::name(...) always works)
//
//   #target virt { entry 0x40000000; ram 0x40100000 1M; console 0x09000000; exit 0x09100000; }     (the #target line comes first in the file)
//   #import <console>
//   int main() { Console::line("hello"); Console::num(42); Console::put(10); Console::hex(255); return 0; }
//
// Nothing here calls an operating system: every character is one write to the register at TARGET_CONSOLE.

char __console @ TARGET_CONSOLE;

struct Console {
    static fnv put(char c) { __console = c; }

    static fnv print(char^ s) {
        i64 i = 0;
        while s[i] != 0 { __console = s[i]; i += 1; }
    }

    static fnv line(char^ s) {
        Console::print(s);
        __console = 10;
    }

    // a whole number in decimal (a minus sign for a negative one)
    static fnv num(i64 n) {
        if n < 0 {
            __console = '-';
            if n == (1 << 63) { Console::print("9223372036854775808"); return; }
            n = 0 - n;
        }
        Console::unum(n);
    }

    static fnv unum(i64 n) {
        if n >= 10 { Console::unum(n / 10); }
        __console = (char)(48 + n % 10);
    }

    // the number in hexadecimal with 0x in front (the digits of the value only, 0x0 for 0)
    static fnv hex(i64 v) {
        __console = '0';
        __console = 'x';
        bool started = false;
        i64 shift = 60;
        while shift >= 0 {
            i64 d = (v >> shift) & 15;
            if d != 0 || started || shift == 0 {
                started = true;
                if d < 10 { __console = (char)(48 + d); } else { __console = (char)(87 + d); }
            }
            shift -= 4;
        }
    }
}

