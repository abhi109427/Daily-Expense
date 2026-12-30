"""Serve the bundled Daily Expense Tracker preview on this computer only."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import webbrowser


class PreviewHandler(SimpleHTTPRequestHandler):
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map,
                      ".wasm": "application/wasm", ".js": "text/javascript"}

    def log_request(self, code="-", size="-"):
        if str(code) not in {"200", "304"}:
            super().log_request(code, size)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--no-open", action="store_true", help="Print the URL without opening a tab")
    args = parser.parse_args()
    here = Path(__file__).resolve().parent
    site = here / "site"
    if not site.is_dir():
        site = here.parent / "build" / "web"
    if not all((site / name).is_file() for name in ("index.html", "app.html", "main.dart.js")):
        parser.error("Missing preview files. See the browser preview instructions in README.md.")
    handle = partial(PreviewHandler, directory=str(site))
    with ThreadingHTTPServer(("127.0.0.1", 0), handle) as server:
        url = f"http://127.0.0.1:{server.server_port}/"
        print("Daily Expense Tracker\n" + url, flush=True)
        print("Leave this window open while using the preview. Press Control+C to stop.", flush=True)
        if not args.no_open:
            webbrowser.open(url)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            print("\nPreview stopped.")


if __name__ == "__main__":
    main()
