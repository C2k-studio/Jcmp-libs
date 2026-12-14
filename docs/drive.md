# `<drive>`: the drives of Chemora OS (`h:/docs`, `0:/Download`, `r:/etc`)

Version 0.1.0 · source: [`libs/drive.j`](../libs/drive.j) · license MPL-2.0 · design: `docs/design/44-chemora-filesystem.md` of the Jcmp repository

## Use

```
#import <drive>
Drive::is_path("h:/docs")      // true: NAME:/... or :/...   a URL (https://...) is never a drive path
Drive::real("h:/docs")         // the real place on this machine: /home/you/docs  ("" when the drive does not exist)
Drive::reserved("h")           // true for h s r c t l p d n v, the digits, and f (the old name of h)
Drive::name_ok("music")        // true when a person may make this drive (letters, digits, _, up to 12, not reserved)
```

`h` is home, `f` is the same for three releases, `0` and `u` are the storage of the phone, `r` is the root `/`; the drives that a person made are the lines `NAME /full/path` of `~/.cmsh_drives` (`~/.jsh_drives` is read when there is no new file). A tool turns a drive path into a real one **only** with this library (CLI-STANDARD section 10).

Test: `tests/drive_test.jex` (21 checks).
