# 6.7 Mail: reading a message

For: someone new to the language. Subject: Mail. Assumes: lesson 14.
Next: [17-gui-layout](17-gui-layout.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Change the subject to plain `Hello` (no encoded word) and run again.

## Read

An e-mail is text with headers, a blank line and a body. `<mime>` reads it: it unfolds the headers, decodes the encoded words (`=?utf-8?B?...?=` is base64 of UTF-8: here the Thai word `สวัสดี`) and decodes the body by `Content-Transfer-Encoding` (`quoted-printable`: `=C3=A9` is the two bytes of `é`, `=E2=9C=93` the three bytes of `✓`). A broken message never stops the read. Check by hand: the body `café ✓` is 3 + 2 + 1 + 3 = 9 bytes. The libraries `<smtp>`, `<imap>`, `<pop3>` and `<oauth>` send and fetch such messages with TLS; they are tested against servers written for the tests, and their pages show every call.

## Show

```jex
#import <stdlib>
#import <mime>

void main() {
    String raw = "From: Ann <ann@example.org>\r\nTo: bob@example.org\r\nSubject: =?utf-8?B?4Liq4Lin4Lix4Liq4LiU4Li1?=\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Transfer-Encoding: quoted-printable\r\n\r\ncaf=C3=A9 =E2=9C=93\r\n";
    MimeMsg m = Mime::parse(raw);
    jout << "subject: " << m.header("subject") << "\n";
    jout << "from: " << m.header("from") << "\n";
    String body = m.first_text("text/plain");
    jout << "body: " << body.trim() << " (" << body.trim().len << " bytes)\n";
    m.free();
}
```

Run it: `jexcmp 16-mail-message.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
subject: สวัสดี
from: Ann <ann@example.org>
body: café ✓ (9 bytes)
```
