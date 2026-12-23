# Lesson: ask the machine

1. `#import <sysinfo>`.
2. `jout << Sysinfo::report();` shows what it has.
3. `SysFacts i = Sysinfo::info();` then `i.cpus`, `i.mem_total_kb`.
4. Run a command: `Output o = Sysinfo::run_line("ls");` and read `o.out`.
