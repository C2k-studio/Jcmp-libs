// process 0.1.0 -- run another program and get everything back: its output, its error text, its exit code; give it input, a folder, its own environment, a time limit.   #import <process>   (license: MPL-2.0)
//   using Process;   // the short form: then write the calls without Process::   (the full form Process::name(...) always works)
//   String[] args = arr(2);  args.push("-l");  args.push("/tmp");
//   Result<Output, Error> r = Process::run("ls", args, empty_list, "", "", 0);   Output o = r.take();     // command, arguments, extra environment, folder, input text, time limit in seconds (0: none)
//   o.status (the exit code; 128 + n when the program was killed by signal n; 127 when it could not be started)   o.out (what it wrote)   o.err (what it wrote as errors)   o.timed_out (true when the limit ended it)
//   Process::sh("echo hi | tr a-z A-Z")      // Result<Output, Error>: a line for /bin/sh -c
//   Process::which("python3")                // the full path of a program found in PATH, or ""
//   Process::run("cat", none, none, "", "hello", 5)   // the input text is written to the program; here cat gives it back in o.out
// The environment of the new program is yours plus the entries you give as "NAME=value" (an entry with a name that exists replaces it). Output and errors are read at the same time (a program that writes a lot cannot get stuck),
// bytes of any value come back. Linux and Android only (Windows: an Error). A program that is killed by the time limit has o.timed_out true and status 137.
#import <stdlib>

struct Output {
    i64 status;
    String out;
    String err;
    bool timed_out;
    void free(self) { self.out.free(); self.err.free(); }
}

struct Process {
    // the full path of a program: as it is when it has a /, else the first PATH folder that has it as a file you can run; "" when none
    static String which(String name) {
        if name.len == 0 { return ""; }
        for i = 0 < name.len; i++ { if name[i] == '/' { if Sys::access(name.c()) == 0 { return name; } return ""; } }
        String path = "/usr/bin:/bin";
        Option<String> p = Env::get("PATH");
        switch p { Option::Some(v): { if v.len > 0 { path = v; } } Option::None: { } }
        i64 start = 0;
        for i = 0 < path.len + 1; i++ {
            if i == path.len || path[i] == ':' {
                String dir = path.slice(start, i);
                if dir.len == 0 { dir = "."; }
                String full = dir + "/" + name;
                if Sys::access(full.c()) == 0 { return full; }
                start = i + 1;
            }
        }
        return "";
    }

    static i64 now_ms() { i64 ts[2]; Sys::clock_gettime(1, @ts); return ts[0] * 1000 + ts[1] / 1000000; }

    // the environment of this program as "NAME=value" pointers, then yours (a name that is there is replaced)
    static i64^ make_env(String[] extra) {
        i64 ne = 0;
        i64^ gg1 = (i64^)__gl();
        while gg1[0] != 0 && arg(argc() + 1 + ne) != null { ne += 1; }
        i64^ envp = (i64^)Mem::alloc(8 * (ne + extra.len + 1));
        i64 k = 0;
        for i = 0 < ne; i++ {
            char^ e = arg(argc() + 1 + i);
            bool replaced = false;
            for x = 0 < extra.len; x++ {
                i64 eq = extra[x].find("=");
                if eq > 0 {
                    bool same = true;
                    for c = 0 < eq + 1; c++ { if e[c] != extra[x][c] { same = false; break; } }
                    if same { replaced = true; }
                }
            }
            if !replaced { envp[k] = (i64)e; k += 1; }
        }
        for x = 0 < extra.len; x++ { envp[k] = (i64)extra[x].c(); k += 1; }
        envp[k] = 0;
        return envp;
    }

    static Result<Output, Error> run(String cmd, String[] args, String[] env, String cwd, String input, i64 timeout_s) {
#if OS == "win"
        return Result<Output, Error>::Err(Error::make(ErrorKind::Other, "Process::run is not written for Windows yet"));
#else
        String full = Process::which(cmd);
        i64 fin[1];
        i64 fout[1];
        i64 ferr[1];
        if Sys::pipe(@fin) < 0 { return Result<Output, Error>::Err(Error::make(ErrorKind::Io, "cannot make a pipe")); }
        if Sys::pipe(@fout) < 0 { return Result<Output, Error>::Err(Error::make(ErrorKind::Io, "cannot make a pipe")); }
        if Sys::pipe(@ferr) < 0 { return Result<Output, Error>::Err(Error::make(ErrorKind::Io, "cannot make a pipe")); }
        i64 in_r = fin[0] & 4294967295;
        i64 in_w = fin[0] >> 32;
        i64 out_r = fout[0] & 4294967295;
        i64 out_w = fout[0] >> 32;
        i64 err_r = ferr[0] & 4294967295;
        i64 err_w = ferr[0] >> 32;
        i64 na = args.len;
        i64^ argv = (i64^)Mem::alloc(8 * (na + 2));
        argv[0] = (i64)cmd.c();
        for i = 0 < na; i++ { argv[i + 1] = (i64)args[i].c(); }
        argv[na + 1] = 0;
        i64^ envp = Process::make_env(env);
        i64 pid = Sys::fork();
        if pid == 0 {
            Sys::dup2(in_r, 0);
            Sys::dup2(out_w, 1);
            Sys::dup2(err_w, 2);
            Sys::close(in_r); Sys::close(in_w); Sys::close(out_r); Sys::close(out_w); Sys::close(err_r); Sys::close(err_w);
            if cwd.len > 0 { if Sys::chdir(cwd.c()) < 0 { Sys::exit(127); } }
            if full.len > 0 { Sys::execve(full.c(), argv, envp); }
            Sys::exit(127);
        }
        Mem::free(argv);
        Mem::free(envp);
        Sys::close(in_r); Sys::close(out_w); Sys::close(err_w);
        if pid < 0 {
            Sys::close(in_w); Sys::close(out_r); Sys::close(err_r);
            return Result<Output, Error>::Err(Error::make(ErrorKind::Other, "cannot start " + cmd));
        }
        Signal::ignore(13);                      // a program that closes its input early must not kill this one
        Output o;
        o.out = "";
        o.err = "";
        o.timed_out = false;
        Sys::nonblock(in_w);
        i64 sent = 0;
        bool in_open = true;
        if input.len == 0 { Sys::close(in_w); in_open = false; }
        bool out_open = true;
        bool err_open = true;
        i64 deadline = 0;
        if timeout_s > 0 { deadline = Process::now_ms() + timeout_s * 1000; }
        char buf[8192];
        while out_open || err_open {
            i64 pf[3];
            pf[0] = 4294967295;
            if in_open { pf[0] = in_w | (4 << 32); }
            pf[1] = 4294967295;
            if out_open { pf[1] = out_r | (1 << 32); }
            pf[2] = 4294967295;
            if err_open { pf[2] = err_r | (1 << 32); }
            i64 ts[2];
            ts[0] = 0;
            ts[1] = 50000000;
            Sys::ppoll(@pf, 3, @ts);
            if in_open && ((pf[0] >> 48) & 65535) != 0 {
                char^ ip = input.c();
                i64 w = Sys::write(in_w, @ip[sent], input.len - sent);
                if w > 0 { sent += w; }
                if sent >= input.len || (w < 0 && w != 0 - 11) { Sys::close(in_w); in_open = false; }
            }
            if out_open && ((pf[1] >> 48) & 65535) != 0 {
                i64 n = Sys::read(out_r, @buf, 8192);
                if n > 0 { for i = 0 < n; i++ { o.out.push(buf[i]); } } else { out_open = false; }
            }
            if err_open && ((pf[2] >> 48) & 65535) != 0 {
                i64 n = Sys::read(err_r, @buf, 8192);
                if n > 0 { for i = 0 < n; i++ { o.err.push(buf[i]); } } else { err_open = false; }
            }
            if deadline > 0 && Process::now_ms() > deadline && !o.timed_out {
                o.timed_out = true;
                Sys::kill(pid, 9);
            }
        }
        if in_open { Sys::close(in_w); }
        Sys::close(out_r);
        Sys::close(err_r);
        i64 status = 0;
        Sys::wait(pid, @status);
        Signal::restore(13);
        i64 sig = status & 127;
        if sig != 0 { o.status = 128 + sig; } else { o.status = (status >> 8) & 255; }
        return Result<Output, Error>::Ok(o);
#end
    }

    // a line for /bin/sh -c
    static Result<Output, Error> sh(String line) {
        String[] a = arr(2);
        a.push("-c");
        a.push(line);
        String[] none = arr(1);
        return Process::run("/bin/sh", a, none, "", "", 0);
    }
}
