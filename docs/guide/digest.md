**Md5 and sha-1**

```
Md5::hex("abc")    // 900150983cd24fb0d6963f7d28e17f72
Sha1::hex("abc")   // a9993e364706816aba3e25717850c26c9cd0d89d
```
Old hashes, for checking files, ETags, git names and the WebSocket handshake. Not for passwords or secrets: use `Sha256` from stdlib.
