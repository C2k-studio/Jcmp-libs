// sysinfo 0.1.0 -- one place to ask about the machine and to run things on it: who and where you are, how much memory and disk, which processor, and run a program: a facade over <host>, <process>, <cpuinfo> and the std Env / Time.   #import <sysinfo>   (license: MPL-2.0)
//   using Sysinfo;   // the short form: then write the calls without Sysinfo::   (the full form Sysinfo::name(...) always works)
//   SysFacts i = Sysinfo::info();                   // i.os ("linux", "android", "windows"), i.arch ("aarch64", "x86_64" ...), i.cpus, i.mem_total_kb, i.mem_free_kb, i.pid, i.uid, i.home, i.cwd, i.hostname, i.kernel, i.uptime_s, i.disk_free_kb (of the folder you are in)
//   jout << Sysinfo::report() << "\n";                // the same as lines of text, one fact on each line (a value that cannot be read is "unknown")
//   Output o = Sysinfo::run_line("echo hi | tr a-z A-Z");     // a line for /bin/sh: o.status, o.out, o.err; status 127 when it could not start   (Sysinfo::run(cmd, args) runs one program without a shell)
//   String v = Sysinfo::env("EDITOR", "vi");   Sysinfo::now_ms();   Sysinfo::sleep_ms(50);
// The std library already has a module <system> (Env, Proc, Term, Input, Log): this one is named sysinfo because of that. This is a door, not a new implementation: every call forwards to the library that owns the work (<host> for files and numbers of the machine, <process> for programs, <cpuinfo> for the processor). Read their pages for the details and the limits
// (on Android some files of /proc are closed to apps: hostname, kernel and uptime then say "unknown" / -1). Linux and Android; on Windows the numbers of /proc are -1 and run answers an Error.
#import <stdlib>
#import <host>
#import <process>
#import <cpuinfo>

struct SysFacts {
    String os;
    String arch;
    i64 cpus;
    i64 mem_total_kb;
    i64 mem_free_kb;
    i64 pid;
    i64 uid;
    String home;
    String cwd;
    String hostname;
    String kernel;
    i64 uptime_s;
    i64 disk_free_kb;
    void free(self) { self.os.free(); self.arch.free(); self.home.free(); self.cwd.free(); self.hostname.free(); self.kernel.free(); }
}

struct Sysinfo {
    static String os_name() {
#if OS == "win"
        return "windows";
#else
        if Host::is_dir("/system/bin") { return "android"; }
        return "linux";
#end
    }
    static SysFacts info() {
        SysFacts i;
        i.os = Sysinfo::os_name();
        Cpuinfo c = Cpuinfo::read();
        i.arch = c.arch + "";
        c.free();
        i.cpus = Host::cpu_count();
        i.mem_total_kb = Host::mem_total_kb();
        i.mem_free_kb = Host::mem_available_kb();
        i.pid = Host::pid();
        i.uid = Host::uid();
        i.home = Host::home();
        i.cwd = Host::cwd();
        i.hostname = Host::hostname();
        i.kernel = Host::kernel();
        i.uptime_s = Host::uptime_s();
        i.disk_free_kb = Host::disk_free_kb(i.cwd);
        return i;
    }
    static String unknown(String s) { if s.len == 0 { return "unknown"; } return s + ""; }
    static String report() {
        SysFacts i = Sysinfo::info();
        String o = "os          " + Sysinfo::unknown(i.os) + "\n";
        o = o + "arch        " + Sysinfo::unknown(i.arch) + "\n";
        o = o + "cpus        " + stg(i.cpus) + "\n";
        o = o + "memory      " + stg(i.mem_total_kb) + " kB, available " + stg(i.mem_free_kb) + " kB\n";
        o = o + "disk free   " + stg(i.disk_free_kb) + " kB\n";
        o = o + "pid         " + stg(i.pid) + "\n";
        o = o + "uid         " + stg(i.uid) + "\n";
        o = o + "home        " + Sysinfo::unknown(i.home) + "\n";
        o = o + "cwd         " + Sysinfo::unknown(i.cwd) + "\n";
        o = o + "hostname    " + Sysinfo::unknown(i.hostname) + "\n";
        o = o + "kernel      " + Sysinfo::unknown(i.kernel) + "\n";
        o = o + "uptime      " + stg(i.uptime_s) + " s\n";
        i.free();
        return o;
    }
    // runs one program (no shell); an Output always: when it cannot be started the status is 127 and err says why
    static Output run(String cmd, String[] args) {
        String[] none = arr(1);
        Result<Output, Error> r = Process::run(cmd, args, none, "", "", 0);
        none.free();
        Output o;
        o.status = 127;
        o.out = "";
        o.err = "cannot run " + cmd;
        o.timed_out = false;
        switch r { Result::Ok(v): { return v; } Result::Err(e): { o.err = e.message + ""; } }
        return o;
    }
    // a line for /bin/sh -c; an Output always
    static Output run_line(String line) {
        String[] a = arr(2);
        a.push("-c");
        a.push(line);
        Output o = Sysinfo::run("/bin/sh", a);
        a.free();
        return o;
    }
    static String env(String name, String fallback) { return Host::env_or(name, fallback); }
    static i64 now_ms() { return Time::now_ms(); }
    static void sleep_ms(i64 ms) { Time::sleep_ms(ms); }
}
