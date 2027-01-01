"""The buttons of the telephone version (godot/scripts/fingers.gd), all in one sheet of 5 x 4 cells of 128 points: godot/art/ui/touch.svg.   python art/touch_icons.py
Walking and running man, hand and torch follow Google's Material Icons (Apache License 2.0); the rest is ours."""
C = "#f6ecd2"; D = "#1a110b"
def glyph(d, k=1.0):                       # a 24-point drawing in the middle of a cell, with a dark edge so it reads on white walls too
    s = 3.3 * k
    return f'<g transform="translate({64-12*s:.2f} {64-12*s:.2f}) scale({s:.3f})">{d.replace("@", f"stroke={chr(34)}{D}{chr(34)} stroke-width={chr(34)}1.6{chr(34)} stroke-linejoin={chr(34)}round{chr(34)} stroke-linecap={chr(34)}round{chr(34)} fill={chr(34)}{D}{chr(34)}")}{d.replace("@", f"fill={chr(34)}{C}{chr(34)}")}</g>'
def fill(p): return f'<path d="{p}" @/>'
def line(p, w):                            # a thick stroke; the dark edge is a thicker one underneath
    return lambda k=1.0: f'<g transform="translate({64-12*3.3*k:.2f} {64-12*3.3*k:.2f}) scale({3.3*k:.3f})" fill="none" stroke-linecap="round" stroke-linejoin="round"><path d="{p}" stroke="{D}" stroke-width="{w+1.6}"/><path d="{p}" stroke="{C}" stroke-width="{w}"/></g>'
HAND = "M23 5.5V20c0 2.2-1.8 4-4 4h-7.3c-1.08 0-2.1-.43-2.85-1.19L1 14.83s1.26-1.23 1.3-1.25c.22-.19.49-.29.79-.29.22 0 .42.06.6.16.04.01 4.31 2.46 4.31 2.46V4c0-.83.67-1.5 1.5-1.5S11 3.17 11 4v7h1V1.5c0-.83.67-1.5 1.5-1.5S15 .67 15 1.5V11h1V2.5c0-.83.67-1.5 1.5-1.5s1.5.67 1.5 1.5V11h1V5.5c0-.83.67-1.5 1.5-1.5s1.5.67 1.5 1.5z"
WALK = "M13.5 5.5c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zM9.8 8.9L7 23h2.1l1.8-8 2.1 2v6h2v-7.5l-2.1-2 .6-3C14.8 12 16.8 13 19 13v-2c-1.9 0-3.5-1-4.3-2.4l-1-1.6c-.4-.6-1-1-1.7-1-.3 0-.5.1-.8.1L6 8.3V13h2V9.6l1.8-.7"
RUN = "M13.49 5.48c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm-3.6 13.9l1-4.4 2.1 2v6h2v-7.5l-2.1-2 .6-3c1.3 1.5 3.3 2.5 5.5 2.5v-2c-1.9 0-3.5-1-4.3-2.4l-1-1.6c-.4-.6-1-1-1.7-1-.3 0-.5.1-.8.1l-5.2 2.2v4.7h2v-3.4l1.8-.7-1.6 8.1-4.9-1-.4 2 7 1.4z"
two = lambda *q: "".join(q)
torch = f'<g transform="translate(-7 7) rotate(45 64 64)">{glyph(fill("M7 8.2h10v2.6l-2.2 3V22a1.2 1.2 0 0 1-1.2 1.2h-3.2A1.2 1.2 0 0 1 9.2 22v-8.2L7 10.8z"), .82)}</g>' \
        + "".join(f'<path d="{p}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round"/>' for c, w in ((D, 11), (C, 5.6)) for p in ["M88 40L99 29", "M75 33L78 19", "M95 53L109 50"])
torch += f'<circle cx="53" cy="75" r="3.4" fill="{D}"/>'
crouch = glyph('<circle cx="14.6" cy="5" r="2.5" @/>', .95) + line("M12.2 9.6L7.4 13.6L13.8 15L11.4 20.6H15.2", 2.6)(.95) + line("M12.4 10.2L17.6 12.4", 2.0)(.95)
stand = glyph('<circle cx="12" cy="3.4" r="2.4" @/>', .95) + line("M12 8v7M12 15l-2.2 7M12 15l2.2 7", 2.6)(.95) + line("M12 9l-3.4 5M12 9l3.4 5", 2.0)(.95)
notes = glyph(fill("M5 3.4h3.6a3.5 3.5 0 0 1 6.8 0H19a1.6 1.6 0 0 1 1.6 1.6v16A1.6 1.6 0 0 1 19 22.6H5A1.6 1.6 0 0 1 3.4 21V5A1.6 1.6 0 0 1 5 3.4z"), .9) \
        + f'<g transform="translate(28.4 28.4) scale(2.97)" fill="none" stroke="{D}" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M6.4 10.2l1.3 1.3 2.2-2.6M12.6 10.4h5M6.4 16.4l1.3 1.3 2.2-2.6M12.6 16.6h5"/></g>'
phone = glyph(fill("M14.8 0.6h1.6v2H17a1.6 1.6 0 0 1 1.6 1.6V21a2.4 2.4 0 0 1-2.4 2.4H7.8A2.4 2.4 0 0 1 5.4 21V4.2A1.6 1.6 0 0 1 7 2.6h7.8z"), .92) \
        + f'<g transform="translate(27.6 27.6) scale(3.036)" fill="{D}"><rect x="7.4" y="4.8" width="9.2" height="6.4" rx=".8"/>' + "".join(f'<rect x="{7.6+3.2*i}" y="{13.2+2.7*j}" width="2.4" height="1.6" rx=".6"/>' for i in range(3) for j in range(3)) + "</g>"
nxt = glyph(fill("M3.4 5.2v13.6a1 1 0 0 0 1.6.8L12 14.6v4.2a1 1 0 0 0 1.6.8l8.4-6.8a1 1 0 0 0 0-1.6L13.6 4.4a1 1 0 0 0-1.6.8v4.2L5 4.4a1 1 0 0 0-1.6.8z"), .86)
pause = glyph(two(fill("M6.4 4h3a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z"), fill("M14.6 4h3a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z")), .82)
near = line("M10.2 3.2a7 7 0 1 0 0 14a7 7 0 1 0 0-14M15.4 15.4L21.4 21.4", 2.2)(.86) + line("M10.2 7.2v6M7.2 10.2h6", 2.0)(.86)
far = line("M10.2 3.2a7 7 0 1 0 0 14a7 7 0 1 0 0-14M15.4 15.4L21.4 21.4", 2.2)(.86) + line("M7.2 10.2h6", 2.0)(.86)
disc = f'<circle cx="64" cy="64" r="60" fill="{D}" fill-opacity=".62"/><circle cx="64" cy="64" r="58" fill="none" stroke="{C}" stroke-opacity=".75" stroke-width="4"/>'
lit = f'<circle cx="64" cy="64" r="60" fill="#c4502c" fill-opacity=".85"/><circle cx="64" cy="64" r="58" fill="none" stroke="#ffd68a" stroke-width="5"/>'
ring = f'<circle cx="64" cy="64" r="60" fill="{D}" fill-opacity=".42"/><circle cx="64" cy="64" r="60.5" fill="none" stroke="{C}" stroke-opacity=".8" stroke-width="2.6"/><circle cx="64" cy="64" r="44" fill="none" stroke="{C}" stroke-opacity=".34" stroke-width="1.6" stroke-dasharray="3.5 5.7"/>' \
       + "".join(f'<path d="M58.5 13.5L64 8l5.5 5.5" fill="none" stroke="{C}" stroke-opacity=".85" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" transform="rotate({a} 64 64)"/>' for a in (0, 90, 180, 270))
knob = f'<circle cx="64" cy="64" r="58" fill="{C}" fill-opacity=".30"/><circle cx="64" cy="64" r="57" fill="none" stroke="{C}" stroke-width="5"/>'
CELLS = [disc, lit, ring, knob, glyph(fill(HAND), .86), crouch, stand, torch, notes, phone, nxt, pause, line("M5 5l14 14M19 5L5 19", 3.2)(.82), near, far, glyph(fill(WALK), .92) ]
RUNNER = glyph(fill(RUN), .92)
CELLS += [RUNNER]
CELLS += [line("M3.2 14.5C3.2 7.6 7 3.6 12 3.6s8.8 4 8.8 10.9M3.2 14.5h17.6", 2.3)(.92) + glyph('<path d="M12 9.4c2.6 2.6 3.2 4 3.2 5.1H8.8c0-1.1.6-2.5 3.2-5.1z" @/>', .92) + line("M6.2 18.6h11.6", 2.3)(.92)]      # cover the lamp (Chapter 1 and 2)
CELLS += [glyph('<path d="M12 3.4c4.4 4.6 6 7.4 6 10.4a6 6 0 0 1-12 0c0-3 1.6-5.8 6-10.4z" @/>', .92) + line("M7.4 21.4h9.2", 2.3)(.92)]      # show it again
out = '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="512" viewBox="0 0 640 512">'      # 5 across, 4 down
for i, c in enumerate(CELLS): out += f'<g transform="translate({i%5*128} {i//5*128})">{c}</g>'
import os
open(os.path.join(os.path.dirname(__file__), "..", "godot", "art", "ui", "touch.svg"), "w", encoding="utf8", newline="\n").write(out + "</svg>\n")
