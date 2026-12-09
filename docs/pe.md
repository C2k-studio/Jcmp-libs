# pe: small 64-bit Windows programs

```
#import <pe>
String[] imp = arr(1);
imp.push("KERNEL32.dll:GetStdHandle,WriteFile,ExitProcess");
String exe = pe_write(code, data, imp);        // code: x86-64 bytes, entry at the first byte
Fs::write_text("a.exe", exe);

String f = pe_load("a.exe");
PeFile p;
pe_parse(f, @p);                               // p.ok, p.entry, p.base, p.sections, p.imports
```
For the code: `pe_iat_rva(imp, code_len, k)` is where the address of function k will be; your data begins at `pe_data_rva(code_len) + pe_imports(imp, code_len).len`; code begins at RVA `pe_text_rva()`.

Limits: PE32+ x86-64 only, fixed image base 0x400000, one code and one data section, no relocations or resources, imports by name only.
