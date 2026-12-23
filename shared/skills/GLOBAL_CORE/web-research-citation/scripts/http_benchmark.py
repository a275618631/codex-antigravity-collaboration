"""Loopback-only HTTP integration benchmark. No external network is used."""
import csv
import io
import json
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from time import perf_counter
from urllib.error import HTTPError
from urllib.request import Request, urlopen

from ledger import record, unchanged, plan

NOW = "2026-12-21T00:00:00Z"
EXP = "2026-12-22T00:00:00Z"
PAGES = {"/1": "alpha", "/2": "beta", "/3": "gamma"}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        value = PAGES.get(self.path)
        if value is None:
            self.send_response(403)
            self.end_headers()
            return
        tag = '"' + value + '"'
        if self.headers.get("If-None-Match") == tag:
            self.send_response(304)
            self.send_header("ETag", tag)
            self.end_headers()
            return
        self.send_response(200)
        self.send_header("ETag", tag)
        self.end_headers()
        self.wfile.write(value.encode())


def run():
    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    base = "http://127.0.0.1:" + str(server.server_port)
    rows = []
    entries = {}

    def fetch(path, previous=None):
        headers = {"If-None-Match": previous["etag"]} if previous else {}
        try:
            response = urlopen(Request(base + path, headers=headers), timeout=5)
        except HTTPError as exc:
            response = exc
        with response:
            body = response.read()
            status = response.code
            etag = response.headers.get("ETag")
            # Count response body bytes. HTTP header bytes are excluded.
            state = {200: "ok", 304: "not_modified", 403: "forbidden"}[status]
            result = record(base + path, NOW, "catalog", path, "v1", EXP,
                            state, content=body.decode(), etag=etag,
                            coverage=[path] if status == 200 else [])
            if status == 304:
                result = unchanged(previous, result)
            return result, status, len(body)

    def round_trip(label, paths, conditional):
        started = perf_counter()
        count = size = ok = unchanged_count = forbidden = 0
        for path in paths:
            prior = entries.get(path) if conditional else None
            entry, status, length = fetch(path, prior)
            count += 1
            size += length
            ok += status == 200
            unchanged_count += status == 304
            forbidden += status == 403
            entries[path] = entry
        rows.append([label, count, size, ok, unchanged_count, forbidden,
                     round((perf_counter() - started) * 1000, 3)])
        return rows[-1]

    try:
        cold = round_trip("cold", ["/1", "/2", "/3"], False)
        assert cold[1:6] == [3, 14, 3, 0, 0], cold
        warm = round_trip("warm_revalidate", ["/1", "/2", "/3"], True)
        assert warm[1:6] == [3, 0, 0, 3, 0], warm
        PAGES["/2"] = "changed"
        PAGES["/4"] = "delta"
        changed = round_trip("changed_new_forbidden", ["/1", "/2", "/3", "/4", "/denied"], True)
        assert changed[1:6] == [5, 12, 2, 2, 1], changed
        assert entries["/2"]["excerpt"] == ""  # bodies are hashed
        assert entries["/2"]["hash"] != entries["/1"]["hash"]
        assert entries["/denied"]["status"] == "forbidden"
        wanted = [(base + p, p) for p in ("/1", "/2", "/3", "/4", "/denied")]
        assert plan(wanted, list(entries.values()), "catalog", "v1", NOW) == [wanted[-1]]
        return rows
    finally:
        server.shutdown()
        server.server_close()
        thread.join(timeout=5)
        PAGES["/2"] = "beta"
        PAGES.pop("/4", None)


if __name__ == "__main__":
    output = io.StringIO()
    writer = csv.writer(output, lineterminator="\n")
    writer.writerow(["round", "requests", "response_body_bytes", "http_200",
                     "http_304", "http_403", "elapsed_ms"])
    writer.writerows(run())
    print(output.getvalue(), end="")
