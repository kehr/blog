import socket
import sys

# Print the first port at or after argv[1] that a server can actually bind
# on 127.0.0.1 — the same bind a dev server will perform, so a port held by
# another listener is skipped instead of crashing the server at startup.
start = int(sys.argv[1])
port = start
while True:
    with socket.socket() as s:
        try:
            s.bind(("127.0.0.1", port))
            print(port)
            break
        except OSError:
            port += 1
