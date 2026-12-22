# Lesson: send and receive a datagram

1. `#import <udp>`; `UdpSocket u = Udp::bind(9000).take();` (port 0: any).
2. `u.send_to("127.0.0.1", 9001, "hello");`
3. `u.recv(2)` waits at most 2 seconds; `u.from_ip()` tells who sent it.
4. `u.close();`
