from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from functools import partial


class Handler(SimpleHTTPRequestHandler):
    def end_headers(self):
        # Local builds reuse asset names while the working tree is dirty.
        # Prevent the browser from retaining an older WASM/data bundle.
        self.send_header("Cache-Control", "no-store")
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cross-Origin-Resource-Policy", "same-origin")
        super().end_headers()


handler = partial(Handler, directory="build")
ThreadingHTTPServer(("127.0.0.1", 8000), handler).serve_forever()
