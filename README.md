# minimal-websocket-server-websocket-client

Read `bootstrap-websocket-server.sh`

Consider running `./bootstrap-websocket-server.sh`

Need a quick environment to run the above in?

See https://github.com/chrisjsimpson/qemu-system-x86_64-bootstrap-me-an-ubuntu-vm-idempotent

## Debugging / Troubleshooting / Testing

[`websocat`](https://github.com/vi/websocat) is a useful tool ("like netcat (or curl)") for debugging and working with websocker connections.

For example, from where your webstocket server is running you might want to, at source,
verify the websocket server is at least 'speaking' the websocket protocol and running.
The following asks websocat to attempt a connection to the endping (notice we're using the
`/ws` path which (if following this example) Apache will `ProxyPass` the valid Websocket request
from `websocat` to the running (python based) [websockets server](https://websockets.readthedocs.io/)

```bash
./websocat ws://127.0.0.1:80/ws/
```

Alternativly, during debugging/troubleshooting, you might want to bypass the apache proxy entirely
and hit the web socket server directly, in which case you'd do:

```bash
./websocat ws://127.0.0.1:8765
```
The above, will connect to the (python based) [websockets server](https://websockets.readthedocs.io/)
(and assumes you have not changed the port this example uses by default `8765`)
