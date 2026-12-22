# Lesson: work with files and folders

1. `#import <host>`.
2. `String d = Host::temp_dir("job");` is a folder only you use.
3. `Host::copy(a, b)`, `Host::chmod(b, 384)`, `Host::size(b)`.
4. `String[] all = Host::walk(d);` lists the tree.
5. At the end `Host::remove_all(d);`.
