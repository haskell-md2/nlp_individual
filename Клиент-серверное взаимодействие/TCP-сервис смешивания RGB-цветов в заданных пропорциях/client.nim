import net, os, strutils

when isMainModule:
  var host = "localhost"
  var port = 5000
  var request = ""

  let args = commandLineParams()
  if args.len >= 1:
    request = args.join(" ")
  else:

    echo "Введите запрос (например: 255,0,0 0,0,255 0.3):"
    request = stdin.readLine()

  if request.len == 0:
    stderr.writeLine("ERROR: empty request")
    quit(1)

  let sock = newSocket()
  try:
    sock.connect(host, Port(port))
    sock.send(request & "\n")
    let response = sock.recvLine()
    echo response
  except CatchableError as e:
    stderr.writeLine("ERROR: ", e.msg)
    quit(1)
  finally:
    sock.close()