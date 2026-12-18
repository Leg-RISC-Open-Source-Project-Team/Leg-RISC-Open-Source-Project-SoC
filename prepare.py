"""Populate the original simulation layout with verified core sources."""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parent
source = Path(sys.argv[1]).resolve() if len(sys.argv)>1 else root / ".ip"
url = "https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP.git"
if len(sys.argv)==1:
    rev = (root / "IP_REVISION").read_text().strip()
    if not source.exists():
        subprocess.run(["git", "init", "-q", str(source)], check=True)
    git = ["git", "-C", str(source)]
    if subprocess.run(git+["cat-file", "-e", rev+"^{commit}"], stderr=subprocess.DEVNULL).returncode:
        subprocess.run(git+["fetch","--depth=1",url,rev],check=True)
files = json.loads((root / "ip-lock.json").read_text())
pending = {}
for name,digest in files.items():
    dest = root / ("socs/" + name[len("cores/"):] if name.startswith("cores/") else name)
    data = (source/name).read_bytes() if len(sys.argv)>1 else subprocess.check_output(git+["show",rev+":"+name])
    data = data.replace(b"\r\n",b"\n")
    if hashlib.sha256(data).hexdigest()!=digest:
        raise SystemExit("IP version mismatch: "+name)
    if dest.exists() and dest.read_bytes().replace(b"\r\n",b"\n")!=data:
        raise SystemExit("Preserving modified local file: "+name)
    pending[dest]=data
for dest,data in pending.items():
    dest.parent.mkdir(exist_ok=True,parents=True)
    if not dest.exists():
        dest.write_bytes(data)
print("Verified",len(files),"IP sources")
