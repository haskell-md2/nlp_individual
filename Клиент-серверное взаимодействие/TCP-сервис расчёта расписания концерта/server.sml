structure ConcertServer = struct

  val port = 8080

  fun timestamp () =
    Time.toString (Time.now ())

  fun log msg =
    print ("[" ^ timestamp () ^ "] " ^ msg ^ "\n")

  fun trim s =
    let
      val chars = explode s
      fun dropLeft [] = []
        | dropLeft (c :: cs) =
            if Char.isSpace c then dropLeft cs else c :: cs
      val left = dropLeft chars
      val right = dropLeft (List.rev left)
    in
      implode (List.rev right)
    end

  fun splitOnChar sep s =
    let
      fun go acc cur [] =
            List.rev (implode (List.rev cur) :: acc)
        | go acc cur (c :: cs) =
            if c = sep then
              go (implode (List.rev cur) :: acc) [] cs
            else
              go acc (c :: cur) cs
    in
      go [] [] (explode s)
    end

  fun parseInt s =
    case Int.fromString (trim s) of
      SOME n => n
    | NONE => raise Fail ("Bad integer: " ^ s)

  fun parseDurations s =
    List.map parseInt (splitOnChar #"," s)

  fun parseStart s =
    case splitOnChar #":" (trim s) of
      [h, m] => parseInt h * 60 + parseInt m
    | _ => raise Fail "Bad start time"

  fun pad2 n =
    if n < 10 then "0" ^ Int.toString n else Int.toString n

  fun fmtTime total =
    let
      val day = total div 1440
      val mins = total mod 1440
      val h = mins div 60
      val m = mins mod 60
      val base = pad2 h ^ ":" ^ pad2 m
    in
      if day = 0 then base
      else base ^ " (+" ^ Int.toString day ^ "d)"
    end

  fun addrToString sa =
    let
      val (ip, p) = INetSock.fromAddr sa
    in
      NetHostDB.toString ip ^ ":" ^ Int.toString p
    end

  fun buildSchedule startMin durations =
    let
      val startTime = fmtTime startMin

      fun loop (i, t, ds, acc) =
        case ds of
          [] => (List.rev acc, t)
        | d :: rest =>
            let
              val numStart = t
              val numEnd = t + d
              val numberLine =
                "Number " ^ Int.toString i ^ ": " ^
                fmtTime numStart ^ " - " ^ fmtTime numEnd
            in
              case rest of
                [] => loop (i + 1, numEnd, [], numberLine :: acc)
              | p :: rest' =>
                  let
                    val pauseEnd = numEnd + p
                    val pauseLine =
                      "Pause: " ^ fmtTime numEnd ^ " - " ^
                      fmtTime pauseEnd
                  in
                    loop (i + 1, pauseEnd, rest',
                          pauseLine :: numberLine :: acc)
                  end
            end

      val (lines, endT) = loop (1, startMin, durations, [])
    in
      String.concatWith "\n"
        (["Concert schedule",
          "Start: " ^ startTime] @
         lines @
         ["End: " ^ fmtTime endT,
          "Total duration: " ^
            Int.toString (endT - startMin) ^ " min"])
      ^ "\n"
    end

  fun closeQuietly sock =
    (Socket.close sock) handle _ => ()

  fun handleClient client addr =
    let
      val clientAddr = addrToString addr
      val () = log ("Client connected: " ^ clientAddr)
    in
      let
        val request =
          Byte.bytesToString (Socket.recvVec (client, 4096))
        val req = trim request

        val () = log ("Received raw request: " ^ req)

        val (startStr, durStr) =
          case splitOnChar #"|" req of
            [a, b] => (a, b)
          | _ => raise Fail "Bad request format"

        val startMin = parseStart startStr
        val durations = parseDurations durStr

        val () = log
          ("Parsed start: " ^ fmtTime startMin ^
           ", durations/pauses: " ^
           Int.toString (length durations) ^ " values")

        val response = buildSchedule startMin durations

        val () = log
          ("Calculated schedule, response size: " ^
           Int.toString (String.size response) ^ " bytes")

        val () = log ("Sending response to " ^ clientAddr)

        val () = ignore
          (Socket.sendVec
            (client,
             Word8VectorSlice.full
               (Byte.stringToBytes response)))

        val () = log ("Response sent to " ^ clientAddr)
        val () = log ("Closing connection: " ^ clientAddr)
      in
        Socket.close client
      end
      handle e =>
        (log ("Client error (" ^ clientAddr ^ "): " ^
              General.exnMessage e);
         closeQuietly client)
    end

  fun loop listener =
    let
      val (client, addr) = Socket.accept listener
    in
      handleClient client addr;
      loop listener
    end
    handle e =>
      (log ("Accept error: " ^ General.exnMessage e);
       loop listener)

  fun main () =
    let
      val listener = INetSock.TCP.socket()
    in
      log ("Starting TCP server on port " ^ Int.toString port);

      Socket.Ctl.setREUSEADDR (listener, true);
      Socket.bind (listener, INetSock.any port);
      Socket.listen (listener, 5);

      log ("Server is listening on 0.0.0.0:" ^
           Int.toString port ^ ", waiting for clients...");

      loop listener
    end

end

val () = ConcertServer.main ()