from http.server import BaseHTTPRequestHandler, HTTPServer
import urllib.parse
from datetime import datetime

class SimpleHandler(BaseHTTPRequestHandler):
    def do_POST(self):
        content_length = int(self.headers['Content-Length'])
        body = self.rfile.read(content_length).decode('utf-8')
        data = urllib.parse.parse_qs(body)
        username = data.get('username', [''])[0]
        computername = data.get('computername', [''])[0]

        # Добавляем дату и время
        now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        log_entry = f"[{now}] {username} - {computername}\n"

        with open("info.txt", "a", encoding="utf-8") as f:
            f.write(log_entry)

        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"OK")

if __name__ == "__main__":
    server_address = ('0.0.0.0', 5001)
    httpd = HTTPServer(server_address, SimpleHandler)
    print("Server running on port 5001...")
    httpd.serve_forever()
