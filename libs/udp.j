// udp 0.1.0 -- UDP datagrams over IPv4: bind a port, send a datagram to an address, receive one (with a wait limit) and know who sent it.   #import <udp>   (license: MPL-2.0)
//   using Udp;   // the short form: then write the calls without Udp::   (the full form Udp::name(...) always works)
//   Result<UdpSocket, Error> r = Udp::bind(9000);   UdpSocket u = r.take();        // port 0: the system picks one, u.port() tells which; 9000 takes it for this program
//   u.send_to("127.0.0.1", 9001, "hello");                              // Result<i64, Error>: the bytes sent (one datagram; at most 65507 bytes)
//   Result<String, Error> d = u.recv(2);   // waits at most 2 seconds; an Io error "no datagram came in N s" when nothing came; then u.from_ip() and u.from_port() say who sent it
//   u.close();                                                          // gives 0 or the system error; a Udp is not closed by itself
// The socket is a `UdpSocket`; `Udp` holds the call that makes one (a struct cannot carry a Result of itself). A datagram is kept whole or lost: a send of 100 bytes arrives as one piece of 100 bytes (or not at all, or twice, or after a later one: UDP promises nothing more). Bytes of any value are allowed in the data.
// Only IPv4 addresses ("a.b.c.d"; use Net::dns_lookup for a name). IPv6 is not here: the std library has no socket call for it yet. The data is read with a buffer of 65536 bytes. A very big datagram (about 60000 bytes) can be refused by a system that is short of memory (error 105): keep a datagram under 1400 bytes on a network.
#import <stdlib>
#import <net>

struct UdpSocket {
    i64 fd;
    i64[] peer;                      // [0] the address of the last sender, as a.b.c.d in 4 bytes (a is the high byte), [1] its port (an array, because a method gets a copy of the struct)

    i64 port(self) { return Net::port_of(self.fd); }

    // one datagram to ip:port; the number of bytes sent
    Result<i64, Error> send_to(self, String ip, i64 port, String data) {
        i64 a[4];
        if !Net::parse_ip(ip, @a) { return Result<i64, Error>::Err(Error::make(ErrorKind::Invalid, "not an address like 127.0.0.1: " + ip)); }
        if port < 1 || port > 65535 { return Result<i64, Error>::Err(Error::make(ErrorKind::Invalid, "a port is 1 .. 65535")); }
        if data.len > 65507 { return Result<i64, Error>::Err(Error::make(ErrorKind::Invalid, "a datagram is 65507 bytes at most")); }
        char sa[16];
        Net::make_addr(@sa, a[0], a[1], a[2], a[3], port);
        i64 n = Sys::sendto(self.fd, data.c(), data.len, 0, @sa, 16);
        if n < 0 { return Result<i64, Error>::Err(Net::fail("send failed", n)); }
        return Result<i64, Error>::Ok(n);
    }

    // one datagram; waits at most `seconds` (1 or more) for it
    Result<String, Error> recv(self, i64 seconds) {
        if seconds < 1 { seconds = 1; }
        Sys::set_receive_timeout(self.fd, seconds);
        char buf[65536];
        char sa[16];
        i64 len = 16;
        i64 n = Sys::recvfrom(self.fd, @buf, 65536, 0, @sa, @len);
        while n == 0 - 4 { n = Sys::recvfrom(self.fd, @buf, 65536, 0, @sa, @len); }
        if n < 0 {
            if n == 0 - 11 { return Result<String, Error>::Err(Error::make(ErrorKind::Io, "no datagram came in " + stg(seconds) + " s")); }
            return Result<String, Error>::Err(Net::fail("receive failed", n));
        }
        self.peer[0] = ((sa[4] & 255) << 24) | ((sa[5] & 255) << 16) | ((sa[6] & 255) << 8) | (sa[7] & 255);
        self.peer[1] = ((sa[2] & 255) << 8) | (sa[3] & 255);
        String s = "";
        for i = 0 < n; i++ { s.push(buf[i]); }
        return Result<String, Error>::Ok(s);
    }

    String from_ip(self) {
        return stg((self.peer[0] >> 24) & 255) + "." + stg((self.peer[0] >> 16) & 255) + "." + stg((self.peer[0] >> 8) & 255) + "." + stg(self.peer[0] & 255);
    }
    i64 from_port(self) { return self.peer[1]; }

    // closes the socket and gives back the little memory of the sender; do not use the socket after it
    i64 close(self) { self.peer.free(); return Sys::close(self.fd); }
}

struct Udp {
    static Result<UdpSocket, Error> bind(i64 port) {
        if port < 0 || port > 65535 { return Result<UdpSocket, Error>::Err(Error::make(ErrorKind::Invalid, "a port is 0 .. 65535")); }
        i64 fd = Sys::socket_udp();
        if fd < 0 { return Result<UdpSocket, Error>::Err(Net::fail("cannot make a socket", fd)); }
        char sa[16];
        Net::make_addr(@sa, 0, 0, 0, 0, port);
        i64 r = Sys::bind(fd, @sa, 16);
        if r < 0 {
            Sys::close(fd);
            return Result<UdpSocket, Error>::Err(Net::fail("cannot use the port", r));
        }
        UdpSocket u;
        u.fd = fd;
        u.peer = arr(2);
        u.peer.push(0);
        u.peer.push(0);
        return Result<UdpSocket, Error>::Ok(u);
    }
}
