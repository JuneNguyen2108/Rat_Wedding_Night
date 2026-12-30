# Fetches only the web templates out of the big archive on the official GitHub release.
import io, os, sys, urllib.request, zipfile
url, out = sys.argv[1:3]
class R(io.RawIOBase):
    def __init__(s):
        r = urllib.request.urlopen(urllib.request.Request(url, method="HEAD")); s.u = r.url; s.n = int(r.headers["Content-Length"]); s.p = 0
    def seekable(s): return True
    def readable(s): return True
    def tell(s): return s.p
    def seek(s, o, w=0): s.p = o if w == 0 else (s.p + o if w == 1 else s.n + o); return s.p
    def readinto(s, b):
        if s.p >= s.n: return 0
        e = min(s.p + len(b), s.n) - 1
        d = urllib.request.urlopen(urllib.request.Request(s.u, headers={"Range": f"bytes={s.p}-{e}"})).read()
        b[:len(d)] = d; s.p += len(d); return len(d)
z = zipfile.ZipFile(io.BufferedReader(R(), 8 << 20))
os.makedirs(out, exist_ok=True)
for n in z.namelist():
    if n.endswith("version.txt") or ("web_nothreads" in n):
        d = z.read(n); open(os.path.join(out, os.path.basename(n)), "wb").write(d); print(n, len(d))
