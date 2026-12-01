"""Tiny local bridge between Roblox Studio (HttpService) and files on disk.
GET  /<path>  -> serves files under ~/Desktop/youtube   (Studio pulls Luau sources)
POST /<path>  -> writes the request body to that file    (Studio pushes sources back)
Bound to 127.0.0.1 only."""
import http.server, pathlib
ROOT = pathlib.Path("/Users/macbookm1max/Desktop/youtube").resolve()
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k): super().__init__(*a, directory=str(ROOT), **k)
    def do_POST(self):
        p = (ROOT / self.path.split("?")[0].lstrip("/")).resolve()
        assert str(p).startswith(str(ROOT / "roblox")) or "/projects/" in str(p), "outside allowed folders"
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(self.rfile.read(int(self.headers["Content-Length"])))
        self.send_response(200); self.end_headers(); self.wfile.write(b"ok")
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(("127.0.0.1", 8765), H).serve_forever()
