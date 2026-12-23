# Lesson: what is in a kernel image

1. `#import <elf>`; `Elf e = Elf::parse(Fs::read_bytes("kernel.elf").take());`
2. `e.entry` is where to jump; the `PT_LOAD` headers (`ph_type == 1`) say what to copy where: `ph_vaddr`, `ph_filesz`, `ph_memsz`.
3. `Elf::load_end(@e)` is the first free address after the image.
4. Find a function by name in `sym_name` and read `sym_value`.
