
from std.net import SocketAddrV4, Ipv4Addr
from std.experimental.net.blocking import TCPStream
from std.collections import List

def main() raises:

    var addr = SocketAddrV4(Ipv4Addr.localhost, 8080)
    var stream = TCPStream(connect=.v4(addr))

    var request = (
        "GET /time HTTP/1.1\r\n"
        "Host: 127.0.0.1\r\n"
        "Connection: close\r\n"
        "\r\n"
    )

    stream.write_all(request.as_bytes())

    var response = List[Byte]()
    var buffer = List[Byte](length=1024, fill=0)

    while True:
        var n = stream.read(buffer)

        if n == 0:
            break
        response.extend(buffer[0:n])

    var text = String(from_utf8=response)

    print(text)
