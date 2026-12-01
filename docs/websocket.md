# `<websocket>` — a WebSocket client (RFC 6455) over ws and wss

Version 0.2.0 · source: [`libs/websocket.j`](../libs/websocket.j) · license MPL-2.0

## Install and use

```
jex install websocket        # fetch it (once)
jex list               # every library; a * marks the ones installed
jex remove websocket         # take it away
```

In your program:

```
#import <websocket>
```

Build: `jexcmp program.jex -o program`

## Guide

A WebSocket client (RFC 6455) over `ws://` and `wss://`. `#import <websocket>` (needs `net`).

```jk
switch Ws::connect("wss://gateway.discord.gg/?v=10&encoding=json", "") {
    Result::Ok(ws): {
        ws.send_text("{\"op\":1,\"d\":null}");
        WsMessage m = ws.recv();          // blocks for the next whole message
        cout << m.kind << " " << m.text << "\n";   // 1 text, 2 binary, 8 closed (text = the reason)
        ws.close();
    }
    Result::Err(e): { cout << e.message << "\n"; }
}
```
* `Ws::connect(url, headers)`: the handshake; `headers` are extra lines separated by `\r\n` ("" for none). A server that does not answer 101 is an `Error`.
* `ws.send_text(s)`, `ws.send_binary(s)`: masked frames, any size. `ws.recv()`: pings are answered, pongs skipped, fragments joined; a close frame (or a lost connection) gives `kind` 8. `ws.close()`.
* `ws.recv_wait(ms)` waits at most `ms` milliseconds: `kind` 0 when nothing came (the connection stays open). `ws.fd()` is the socket below.
* `recv` blocks: put it in a thread (`<tasks>`) when the program has other work. `Sec-WebSocket-Accept` is not checked yet (no SHA-1 in the standard library); the status 101 is.
Tested against a pretend server: text both ways (Thai too), ping/pong, fragments, a 70000-byte message, close.

## About (the header of the library)

```
websocket 0.2.0 -- a WebSocket client (RFC 6455) over ws and wss.   #import <websocket>   (needs <net>; license: MPL-2.0)
WebSocket ws = Ws::connect("wss://gateway.discord.gg/?v=10&encoding=json", "")?;
ws.send_text("{\"op\":1}");
WsMessage m = ws.recv()?;           // m.kind: 1 text, 2 binary, 8 closed (m.text = the reason); pings are answered by recv itself
WsMessage w = ws.recv_wait(500);    // waits at most 500 ms: kind 0 when nothing came (to send a heartbeat in between)
ws.close();
recv waits for the next whole message (fragments are put together). It is blocking: use a thread (<tasks>) when the program has other work.
The answer "Sec-WebSocket-Accept" is not checked (no SHA-1 yet); the status 101 is.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `WsMessage`

| field | type | what it is |
|---|---|---|
| `kind` | `i64` | 1 text, 2 binary, 8 the connection was closed |
| `text` | `String` | the bytes of the message |

### struct `WebSocket`

| field | type | what it is |
|---|---|---|
| `secure` | `i64` |  |
| `h` | `i64` |  |
| `open` | `bool` |  |
| `buf` | `String` | bytes read but not used yet |

| call | gives | what it does |
|---|---|---|
| `WebSocket::msg(i64 kind, String text)` | `WsMessage` |  |
| `x.need(i64 n)` | `bool` | more bytes in buf until it has n; false when the connection is gone |
| `x.send_frame(i64 op, String data)` | `bool` | one frame: opcode 1 text, 2 binary, 8 close, 9 ping, 10 pong; the bytes are masked as a client must |
| `x.send_text(String text)` | `bool` |  |
| `x.send_binary(String data)` | `bool` |  |
| `x.recv()` | `WsMessage` | the next message; ping is answered, pong is skipped; a close frame (or a lost connection) gives kind 8 |
| `x.fd()` | `i64` | the file number under the connection (for a TLS connection: the socket below it) |
| `x.recv_wait(i64 ms)` | `WsMessage` | like recv, but waits at most ms milliseconds for something to arrive: kind 0 and text "" when nothing came (the connection stays open) |
| `x.close()` | `void` |  |

### struct `Ws`

Ws::connect makes a WebSocket (a separate struct: a struct cannot give a Result of itself from its own functions)

| call | gives | what it does |
|---|---|---|
| `Ws::bad(ErrorKind k, String why)` | `Result<WebSocket, Error>` |  |
| `Ws::connect(String url, String headers)` | `Result<WebSocket, Error>` | headers: extra lines for the handshake, separated by \r\n ("" for none) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
