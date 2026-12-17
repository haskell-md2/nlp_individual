
from std.net import SocketAddrV4, Ipv4Addr
from std.experimental.net.blocking import TCPListener, TCPStream

def handle_client(stream: TCPStream) raises:
    var buffer = List[Byte](length=1024, fill=0)
    var n = stream.read(buffer)

    var request = String(from_utf8=buffer[0:n])

    var response: String

    if request.startswith("GET /time HTTP/1.1\r\n") or request.startswith("GET /time HTTP/1.0\r\n"):
        response = (
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: text/plain\r\n"
            "Content-Length: 20\r\n"
            "Connection: close\r\n"
            "\r\n"
            "2025-01-15 12:34:56\n"
        )
    else:
        response = (
            "HTTP/1.1 404 Not Found\r\n"
            "Content-Type: text/plain\r\n"
            "Content-Length: 10\r\n"
            "Connection: close\r\n"
            "\r\n"
            "Not Found\n"
        )

    stream.write_all(response.as_bytes())

def main() raises:
    var addr = SocketAddrV4(Ipv4Addr(0, 0, 0, 0), 8080)
    var listener = TCPListener(bind=.v4(addr))

    print("HTTP test server listening on port 8080")

    while True:
        var stream, _ = listener.accept()
        handle_client(stream)