"""Several pictures on one page.   python tools/sheet.py out.jpg columns picture..."""
import sys; from PIL import Image
P = [Image.open(p).convert("RGB") for p in sys.argv[3:]]; c = int(sys.argv[2]); w, h = 640, 480
s = Image.new("RGB", (c*w, -(-len(P)//c)*h)); [s.paste(p.resize((w, h), Image.LANCZOS), (i % c*w, i//c*h)) for i, p in enumerate(P)]; s.save(sys.argv[1], quality=88)
