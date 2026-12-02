"""Tiny SVG toolkit for logic diagrams and timing diagrams.

Every drawing has a white background so it stays readable in dark themes.
Usage: see tools/gen_ch2.py.
"""
from __future__ import annotations

FONT = "Helvetica, Arial, sans-serif"
INK = "#222"
BLUE = "#2457a6"
ORANGE = "#b35c00"
GREEN = "#2e7d32"
GREY = "#777"


class Svg:
    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.items: list[str] = []
        self.marker = False

    # ---------- basic shapes ----------
    def raw(self, s: str):
        self.items.append(s)

    def text(self, x, y, s, size=13, anchor="start", color=INK, bold=False, italic=False):
        w = ' font-weight="bold"' if bold else ""
        it = ' font-style="italic"' if italic else ""
        s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        self.raw(f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{anchor}" fill="{color}"{w}{it}>{s}</text>')

    def line(self, x1, y1, x2, y2, color=INK, width=1.6, dash=None, arrow=False):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        a = ' marker-end="url(#arr)"' if arrow else ""
        if arrow:
            self.marker = True
        self.raw(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="{width}"{d}{a}/>')

    def wire(self, *pts, color=INK, width=1.6, arrow=False, dash=None):
        p = " ".join(f"{x},{y}" for x, y in pts)
        a = ' marker-end="url(#arr)"' if arrow else ""
        d = f' stroke-dasharray="{dash}"' if dash else ""
        if arrow:
            self.marker = True
        self.raw(f'<polyline points="{p}" fill="none" stroke="{color}" stroke-width="{width}"{a}{d}/>')

    def dot(self, x, y, r=3.2, color=INK):
        self.raw(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')

    def rect(self, x, y, w, h, fill="#f4f6fb", stroke=INK, rx=0, dash=None, width=1.6):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"{d}/>')

    def bubble(self, x, y, r=4.5):
        self.raw(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#fff" stroke="{INK}" stroke-width="1.6"/>')

    # ---------- I/O ports ----------
    def port_in(self, x, y, name):
        """Input pin: label on the left, wire starts at (x, y)."""
        self.raw(f'<polygon points="{x-22},{y-7} {x-8},{y-7} {x},{y} {x-8},{y+7} {x-22},{y+7}" fill="#e8f0ff" stroke="{BLUE}" stroke-width="1.4"/>')
        self.text(x - 27, y + 5, name, anchor="end", color=BLUE, bold=True)
        return (x, y)

    def port_out(self, x, y, name):
        """Output pin: wire ends at (x, y), label on the right."""
        self.raw(f'<polygon points="{x},{y-7} {x+14},{y-7} {x+22},{y} {x+14},{y+7} {x},{y+7}" fill="#e8f0ff" stroke="{BLUE}" stroke-width="1.4"/>')
        self.text(x + 27, y + 5, name, color=BLUE, bold=True)
        return (x, y)

    # ---------- gates ----------
    def gate(self, kind, x, y, n=2, neg_in=(), label=None, h=44):
        """Draw a gate whose left edge is at x and vertical centre at y.

        kind: and, nand, or, nor, xor, xnor, not, buf
        neg_in: indexes of inputs drawn with an inversion bubble
        Returns (inputs, output) pin coordinates.
        """
        w = 56
        top, bot = y - h / 2, y + h / 2
        fill = "#d7e8f7"
        if kind in ("not", "buf"):
            self.raw(f'<polygon points="{x},{y-16} {x},{y+16} {x+32},{y}" fill="{fill}" stroke="{INK}" stroke-width="1.6"/>')
            out_x = x + 32
            if kind == "not":
                self.bubble(out_x + 4.5, y)
                out_x += 9
            ins = [(x, y)]
        else:
            if kind in ("and", "nand"):
                self.raw(f'<path d="M{x},{top} L{x+w/2},{top} A{h/2},{h/2} 0 0 1 {x+w/2},{bot} L{x},{bot} Z" fill="{fill}" stroke="{INK}" stroke-width="1.6"/>')
                out_x = x + w / 2 + h / 2
                in_x = x
            else:  # or / nor / xor / xnor
                self.raw(f'<path d="M{x},{top} Q{x+18},{y} {x},{bot} Q{x+w*0.75},{bot} {x+w+6},{y} Q{x+w*0.75},{top} {x},{top} Z" fill="{fill}" stroke="{INK}" stroke-width="1.6"/>')
                if kind in ("xor", "xnor"):
                    self.raw(f'<path d="M{x-7},{top} Q{x+11},{y} {x-7},{bot}" fill="none" stroke="{INK}" stroke-width="1.6"/>')
                out_x = x + w + 6
                in_x = x + 6
            if kind in ("nand", "nor", "xnor"):
                self.bubble(out_x + 4.5, y)
                out_x += 9
            step = h / (n + 1)
            ins = []
            for i in range(n):
                iy = top + step * (i + 1)
                if i in neg_in:
                    self.bubble(in_x - 4.5, iy)
                    ins.append((in_x - 9, iy))
                else:
                    ins.append((in_x, iy))
        if label:
            self.text(x + 8, top - 6, label, size=12, color=GREY)
        return ins, (out_x, y)

    def mux(self, x, y, n=2, h=None, label=None, sel_neg=False, labels=None):
        """2^k-to-1 multiplexer, left edge at x, centre y. Returns (inputs, sel, out)."""
        h = h or 30 * n + 20
        w = 38
        top, bot = y - h / 2, y + h / 2
        self.raw(f'<polygon points="{x},{top} {x+w},{top+14} {x+w},{bot-14} {x},{bot}" fill="#c9e6df" stroke="{INK}" stroke-width="1.6"/>')
        step = h / (n + 1)
        ins = []
        for i in range(n):
            iy = top + step * (i + 1)
            self.text(x + 5, iy + 4, (labels[i] if labels else str(i)), size=11, color=GREY)
            ins.append((x, iy))
        sel = (x + w / 2, top + 7)
        if sel_neg:
            self.bubble(sel[0], sel[1] - 4.5)
            sel = (sel[0], sel[1] - 9)
        if label:
            self.text(x + w / 2, top - 8, label, size=12, anchor="middle", color=GREY)
        return ins, sel, (x + w, y)

    def dff(self, x, y, label=None, w=78, h=86, reset=None, clk_neg=False, d_neg=False, d_label="D"):
        """D flip-flop box, top-left (x, y). reset: None | 'async' | 'sync'."""
        self.rect(x, y, w, h, fill="#ffe1c4", stroke=ORANGE, width=1.8)
        self.text(x + 8, y + 24, d_label, color=ORANGE, bold=True, size=13 if len(d_label) < 3 else 11)
        self.text(x + w - 8, y + 24, "Q", anchor="end", color=ORANGE, bold=True)
        cy = y + 56
        self.wire((x, cy - 7), (x + 10, cy), (x, cy + 7), color=ORANGE)
        self.text(x + 14, cy + 4, "CLK", size=11, color=ORANGE)
        clk = (x, cy)
        if clk_neg:
            self.bubble(x - 4.5, cy)
            clk = (x - 9, cy)
        d = (x, y + 20)
        if d_neg:
            self.bubble(x - 4.5, y + 20)
            d = (x - 9, y + 20)
        rst = None
        if reset:
            txt = "CLRN" if reset == "async" else "SCLR"
            self.text(x + w / 2, y + h - 6, txt, size=10, anchor="middle", color=ORANGE)
            rst = (x + w / 2, y + h)
        if label:
            self.text(x + w / 2, y - 8, label, size=12, anchor="middle", color=GREY, bold=True)
        return {"d": d, "q": (x + w, y + 20), "clk": clk, "rst": rst}

    def box(self, x, y, w, h, title, fill="#eef3ea", stroke=GREEN, pins_l=(), pins_r=(), size=13,
            title_pos="center"):
        """Generic block with named pins. Returns dict pin -> coordinate.

        title_pos: 'center' (inside) or 'above' (outside, above the box).
        """
        self.rect(x, y, w, h, fill=fill, stroke=stroke, width=1.8)
        ty = y + h / 2 + 5 if title_pos == "center" else y - 8
        self.text(x + w / 2, ty, title, anchor="middle", color=stroke, bold=True, size=size)
        pins = {}
        for i, p in enumerate(pins_l):
            py = y + h * (i + 1) / (len(pins_l) + 1)
            self.text(x + 5, py + 4, p, size=11, color=stroke)
            pins[p] = (x, py)
        for i, p in enumerate(pins_r):
            py = y + h * (i + 1) / (len(pins_r) + 1)
            self.text(x + w - 5, py + 4, p, size=11, anchor="end", color=stroke)
            pins[p] = (x + w, py)
        return pins

    # ---------- output ----------
    def save(self, path, pad_l=60, pad_r=70, pad_v=8):
        """Margins are added around the drawing so pin labels are never clipped."""
        defs = ""
        if self.marker:
            defs = ('<defs><marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" '
                    'markerHeight="7" orient="auto"><path d="M0,0 L10,5 L0,10 z" fill="#333"/></marker></defs>')
        body = "\n    ".join(self.items)
        W, H = self.w + pad_l + pad_r, self.h + 2 * pad_v
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" '
               f'height="{H}" font-family="{FONT}">\n  {defs}\n  <rect width="{W}" height="{H}" '
               f'fill="#ffffff"/>\n  <g transform="translate({pad_l},{pad_v})">\n    {body}\n  </g>\n</svg>\n')
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(svg)


def timing(path, signals, t_end, width=760, row=38, left=90, ticks=None, marks=(), title=None,
           notes=()):
    """Timing diagram.

    signals: list of (name, kind, data)
      kind 'clock': data = half period (clock starts low at t=0)
      kind 'bit'  : data = list of (t, v) with v in '0','1','U','X','Z'
      kind 'bus'  : data = list of (t, text)
    marks: list of (t, label) vertical dashed lines
    notes: list of strings, printed under the diagram (one per line)
    """
    top = 30 if title else 12
    h = top + row * len(signals) + 34 + 18 * (1 if marks else 0) + 18 * len(notes)
    s = Svg(width, h)
    if title:
        s.text(width / 2, 20, title, anchor="middle", bold=True)
    scale = (width - left - 20) / t_end
    X = lambda t: left + t * scale

    for i, (name, kind, data) in enumerate(signals):
        y0 = top + i * row
        hi, lo = y0 + 8, y0 + row - 12
        mid = (hi + lo) / 2
        s.text(left - 10, mid + 4, name, anchor="end", bold=True)
        s.line(left, lo + 6, width - 20, lo + 6, color="#eee", width=1)
        if kind == "clock":
            half = data
            pts = []
            t, v = 0.0, 0
            while t < t_end:
                yv = hi if v else lo
                pts += [(X(t), yv), (X(min(t + half, t_end)), yv)]
                t += half
                v ^= 1
            s.wire(*pts, color=BLUE, width=1.8)
        elif kind == "bit":
            evts = list(data) + [(t_end, None)]
            for (t, v), (t2, _) in zip(evts, evts[1:]):
                x1, x2 = X(t), X(t2)
                if v in ("0", "1"):
                    yv = hi if v == "1" else lo
                    s.line(x1, yv, x2, yv, color=GREEN, width=1.8)
                else:  # U / X / Z: hatched band
                    col = "#d32f2f" if v in ("U", "X") else "#f9a825"
                    s.rect(x1, hi, x2 - x1, lo - hi, fill="#fdecea" if v != "Z" else "#fff8e1", stroke=col, width=1)
                    s.text((x1 + x2) / 2, mid + 4, v, size=11, anchor="middle", color=col)
            # vertical edges
            prev = None
            for t, v in data:
                if prev in ("0", "1") and v in ("0", "1") and prev != v:
                    s.line(X(t), hi, X(t), lo, color=GREEN, width=1.8)
                prev = v
        elif kind == "bus":
            evts = list(data) + [(t_end, None)]
            for (t, v), (t2, _) in zip(evts, evts[1:]):
                x1, x2 = X(t), X(t2)
                s.raw(f'<polygon points="{x1+3},{hi} {x2-3},{hi} {x2},{mid} {x2-3},{lo} {x1+3},{lo} {x1},{mid}" '
                      f'fill="#eef3ea" stroke="{GREEN}" stroke-width="1.4"/>')
                s.text((x1 + x2) / 2, mid + 4, str(v), size=11, anchor="middle")
    bottom = top + row * len(signals)
    s.line(left, bottom + 2, width - 20, bottom + 2, color=GREY, width=1)
    if ticks:
        t = 0
        while t <= t_end + 1e-9:
            s.line(X(t), bottom, X(t), bottom + 5, color=GREY, width=1)
            s.text(X(t), bottom + 18, f"{t:g}", size=10, anchor="middle", color=GREY)
            t += ticks
    for t, label in marks:
        s.line(X(t), top, X(t), bottom + 2, color="#d32f2f", width=1.2, dash="4 3")
        s.text(X(t), bottom + 32, label, size=11, anchor="middle", color="#d32f2f", bold=True)
    y = bottom + (50 if marks else 32)
    for txt in notes:
        s.text(width / 2, y, txt, size=12, anchor="middle", color=GREY, italic=True)
        y += 18
    s.save(path, pad_l=10, pad_r=10)
