import os,sys
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
root=sys.argv[1]
class Handler(SimpleHTTPRequestHandler):
 def end_headers(self):
  self.send_header('Content-Security-Policy',"default-src 'self' data: blob:; script-src 'self' 'unsafe-inline' 'unsafe-eval' blob:; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:; connect-src 'self' data: blob:")
  super().end_headers()
os.chdir(root)
ThreadingHTTPServer(('127.0.0.1',8811),Handler).serve_forever()
