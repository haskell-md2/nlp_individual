structure ConcertClient = struct

  val port = 8080

  fun getHost () =
    case OS.Process.getEnv "SERVER_HOST" of
      SOME h => h
    | NONE => "127.0.0.1"

  fun resolve host =
    case NetHostDB.fromString host of
      SOME a => a
    | NONE =>
        (case NetHostDB.getByName host of
           SOME e => NetHostDB.addr e
         | NONE => raise Fail ("Cannot resolve host: " ^ host))

  fun readRequest () =
    case TextIO.inputLine TextIO.stdIn of
      SOME line => line
    | NONE => raise Fail "No input"

  fun main () =
    let
      val () = print
        "Enter start and durations (example: 19:00|5,2,4,1,6):\n"

      val request = readRequest ()
      val host = getHost ()
      val sock = INetSock.TCP.socket()
      val addr = INetSock.toAddr (resolve host, port)

      val () = Socket.connect (sock, addr)

      val () = ignore
        (Socket.sendVec
          (sock,
           Word8VectorSlice.full
             (Byte.stringToBytes request)))

      val response =
        Byte.bytesToString (Socket.recvVec (sock, 65536))

      val () = print response
      val () = Socket.close sock
    in
      ()
    end

end

val () = ConcertClient.main ()