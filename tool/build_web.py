"""Builds the website and lists its files in the service worker for offline use.

Run from the project folder:  python3 tool/build_web.py [base-href]
"""
import hashlib
import json
import pathlib
import subprocess
import sys

base = sys.argv[1] if len(sys.argv) > 1 else "/"
subprocess.run(
    ["flutter", "build", "web", "--release", "--no-web-resources-cdn", "--base-href", base, *sys.argv[2:]],
    check=True,
)
out = pathlib.Path("build/web")


def needed(name):
    if name.startswith("canvaskit/"):
        return name in ("canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm")
    skip = ("sw.js", "index.html", "version.json", "flutter_service_worker.js", ".last_build_id")
    return name not in skip and not name.endswith((".map", ".symbols", ".deps"))


names = sorted(p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file())
files = [n for n in names if needed(n)]
digest = hashlib.sha256()
for name in ["index.html", *files]:
    digest.update(name.encode() + (out / name).read_bytes())

worker = (out / "sw.js").read_text()
for old, new in (
    ('const VERSION = "dev";', f'const VERSION = "{digest.hexdigest()[:12]}";'),
    ("const FILES = [];", f"const FILES = {json.dumps(['./', *files])};"),
):
    assert old in worker, old
    worker = worker.replace(old, new)
(out / "sw.js").write_text(worker)
size = sum((out / n).stat().st_size for n in files) / 1e6
print(f"{len(files) + 1} files saved for offline use, {size:.1f} MB before compression")
