# `<udp>` — UDP datagrams over IPv4

Version 0.1.0 · source: [`libs/udp.j`](../libs/udp.j) · license MPL-2.0

## Install and use

```
jex install udp        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove udp         # take it away
```

In your program:

```
#import <udp>
```

Build: `jexcmp program.jex -o program`

## What it is

UDP datagrams over IPv4 on the std socket calls: bind a port, send a datagram to `ip:port`, receive one with a wait limit and learn who sent it.

## The first minute

```
#import <udp>
Result<UdpSocket, Error> r = Udp::bind(0);
UdpSocket u = r.take();
u.send_to("127.0.0.1", 9001, "hello");
Result<String, Error> d = u.recv(2);
u.close();
```

## The calls you need

| call | what it does |
|---|---|
| `Udp::bind(port)` | a `UdpSocket` on the port (0: the system picks; `u.port()` tells) |
| `u.send_to(ip, port, data)` | one datagram; the bytes sent |
| `u.recv(seconds)` | one datagram; an Io error "no datagram came in N s" after the wait |
| `u.from_ip()` `u.from_port()` | the sender of the last datagram |
| `u.close()` | closes the socket and frees its memory |

## Mistakes that people make

* UDP can lose, repeat and reorder datagrams: a program that needs every byte in order uses TCP.
* A name is not an address: use `Net::dns_lookup(name)` first.
* A datagram over about 1400 bytes is cut up by a real network; about 60000 bytes can be refused (error 105) by a system short of memory.
* `from_ip` / `from_port` are those of the **last** `recv`.
* Not closing the socket leaks its descriptor and a small array.

## Memory

A small array of 2 numbers for the sender, freed by `close()`; a receive uses a buffer of 65536 bytes on the stack.

## Cost

One system call for each send and each receive; a receive copies the datagram into a String byte by byte.

## See also

`<net>` (TCP, DNS, HTTP in the std library), `<web>`, `<exapi>`. IPv6 is not here: the std library has no socket call for it.

## About (the header of the library)

```
udp 0.1.0 -- UDP datagrams over IPv4: bind a port, send a datagram to an address, receive one (with a wait limit) and know who sent it.   #import <udp>   (license: MPL-2.0)
  using Udp;   // the short form: then write the calls without Udp::   (the full form Udp::name(...) always works)
  Result<UdpSocket, Error> r = Udp::bind(9000);   UdpSocket u = r.take();        // port 0: the system picks one, u.port() tells which; 9000 takes it for this program
  u.send_to("127.0.0.1", 9001, "hello");                              // Result<i64, Error>: the bytes sent (one datagram; at most 65507 bytes)
  Result<String, Error> d = u.recv(2);   // waits at most 2 seconds; an Io error "no datagram came in N s" when nothing came; then u.from_ip() and u.from_port() say who sent it
  u.close();                                                          // gives 0 or the system error; a Udp is not closed by itself
The socket is a `UdpSocket`; `Udp` holds the call that makes one (a struct cannot carry a Result of itself). A datagram is kept whole or lost: a send of 100 bytes arrives as one piece of 100 bytes (or not at all, or twice, or after a later one: UDP promises nothing more). Bytes of any value are allowed in the data.
Only IPv4 addresses ("a.b.c.d"; use Net::dns_lookup for a name). IPv6 is not here: the std library has no socket call for it yet. The data is read with a buffer of 65536 bytes. A very big datagram (about 60000 bytes) can be refused by a system that is short of memory (error 105): keep a datagram under 1400 bytes on a network.
```

## Example

File `examples/udp.jex`; build and run it:

```
jexcmp examples/udp.jex -o udp && ./udp
```

```jex
// two UDP sockets in one program: one sends a datagram, the other receives it and answers
#import <stdlib>
#import <net>
#import <udp>

fnv main() {
    Result<UdpSocket, Error> ra = Udp::bind(0);
    UdpSocket a = ra.take();
    Result<UdpSocket, Error> rb = Udp::bind(0);
    UdpSocket b = rb.take();
    b.send_to("127.0.0.1", a.port(), "ping");
    Result<String, Error> g = a.recv(2);
    String got = g.take();
    jout << "a received " << got << " from " << a.from_ip() << "\n";
    a.send_to(a.from_ip(), a.from_port(), "pong");
    Result<String, Error> g2 = b.recv(2);
    String back = g2.take();
    jout << "b received " << back << "\n";
    a.close();
    b.close();
}
```

Output:

```
a received ping from 127.0.0.1
b received pong
```
