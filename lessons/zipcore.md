# Lesson: a ZIP file

1. `#import <zipcore>`. Read: `String z = ...bytes...; if zip_list(z) { ... }`, then `zn_name[i]`, `zn_usize[i]` and `zip_extract(z, i, "")`.
2. A password: `zip_extract(z, i, "pass")`; `zip_err` is "password" when it is needed or wrong.
3. Write: `zw_start(); zw_add("a.txt", "text", false, ""); zw_add("dir/", "", true, ""); String out = zw_finish();`.
4. A check sum: `crc32_of(data, 0, data.len)` (or `Zipcore::crc32(data)`).
