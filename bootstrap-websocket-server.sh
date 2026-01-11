#!/bin/bash

##
#
# The python package `websockets` is doing most
# of the work.
# The cli program `websocat` is just for testing (think of it like curl but for
# websockets)
# 
##

set -ex

WEBSOCKET_SERVER_HOST=0.0.0.0
WEBSOCKET_SERVER_PORT=8765

trap clean_exit EXIT

function clean_exit() {
    echo performing clean exit
    kill $(cat SOCKET_SERVER_PID)
}

if [ ! -f websocat ]; then
    wget https://github.com/vi/websocat/releases/download/v4.0.0-alpha3/websocat.x86_64-unknown-linux-musl
    chmod +x websocat.x86_64-unknown-linux-musl
    mv websocat.x86_64-unknown-linux-musl websocat
fi

if [ ! -f venv ]; then
    python3 -m venv venv
fi

. venv/bin/activate
pip install websockets

cat << EOF > websocket-server.py

import asyncio
from websockets.asyncio.server import serve

import logging

logging.basicConfig(
    format="%(asctime)s %(message)s",
    level=logging.DEBUG,
)


async def echo(websocket):
    async for message in websocket:
        await websocket.send(message)


async def main():
    async with serve(echo, "$WEBSOCKET_SERVER_HOST", $WEBSOCKET_SERVER_PORT) as server:
        await server.serve_forever()


if __name__ == "__main__":
    asyncio.run(main())
EOF


cat << EOF > client-example.js
const wsURI = "ws://127.0.0.1:8765/";
const websocket = new WebSocket(wsURI);

websocket.addEventListener("error", (e) => {
  console.error(`ERROR: ${e}`);
});

websocket.addEventListener("open", () => {
  console.log("websocket is CONNECTED");
});

websocket.addEventListener("message", (e) => {
  console.log(\`RECEIVED: \${e.data}\`);
});
EOF

function heartbeat() {
    set +x
    while true; do
        sleep 4
        echo $(date): Heartbeat: socket server listening on $WEBSOCKET_SERVER_HOST:$WEBSOCKET_SERVER_PORT
    done
}

heartbeat &
python websocket-server.py &
SOCKET_SERVER_PID=$!
echo $SOCKET_SERVER_PID > SOCKET_SERVER_PID
wait

