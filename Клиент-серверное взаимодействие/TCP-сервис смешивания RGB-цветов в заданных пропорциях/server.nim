import net, strutils, math

proc parseColor(s: string): tuple[r, g, b: int] =
  let parts = s.split(',')
  if parts.len != 3:
    raise newException(ValueError, "invalid color format, expected R,G,B")
  result.r = parseInt(parts[0].strip())
  result.g = parseInt(parts[1].strip())
  result.b = parseInt(parts[2].strip())

proc roundInt(x: float): int =
  int(floor(x + 0.5))

proc mixColors(c1, c2: tuple[r, g, b: int], ratio: float): string =
  let r = roundInt(c1.r.float * ratio + c2.r.float * (1.0 - ratio))
  let g = roundInt(c1.g.float * ratio + c2.g.float * (1.0 - ratio))
  let b = roundInt(c1.b.float * ratio + c2.b.float * (1.0 - ratio))
  result = $r & "," & $g & "," & $b

proc handleClient(client: Socket) =
  try:
    while true:
      let line = client.recvLine()
      if line.len == 0: break
      echo "[server] received: ", line

      let parts = line.strip().splitWhitespace()
      if parts.len != 3:
        client.send("ERROR: expected: R,G,B R,G,B ratio\n")
        continue

      try:
        let c1    = parseColor(parts[0])
        let c2    = parseColor(parts[1])
        let ratio = parseFloat(parts[2])
        let res   = mixColors(c1, c2, ratio)
        echo "[server] result: ", res
        client.send(res & "\n")
      except CatchableError as e:
        client.send("ERROR: " & e.msg & "\n")
  except CatchableError:
    discard
  finally:
    client.close()

when isMainModule:
  const PortNum = 5000
  let server = newSocket()
  server.setSockOpt(OptReuseAddr, true)
  server.bindAddr(Port(PortNum), "0.0.0.0")
  server.listen()
  echo "[server] listening on 0.0.0.0:", PortNum

  while true:
    var client: Socket
    server.accept(client)
    echo "[server] client connected"
    handleClient(client)