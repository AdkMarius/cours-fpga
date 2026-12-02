"""Generate the SVG diagrams of chapter 4.  Run:  python tools/gen_ch4.py"""
import os

from diagrams import Svg, timing, GREY, ORANGE, GREEN, BLUE, INK

OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "assets", "ch4")
os.makedirs(OUT, exist_ok=True)
P = lambda name: os.path.join(OUT, name)
RED = "#c62828"
YEL = "#fff3c4"


def cloud(s, x, y, w, h, text_lines, color="#b8860b"):
    """Combinational logic drawn as a rounded 'cloud' box."""
    s.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="22" fill="{YEL}" stroke="{color}" '
          f'stroke-width="1.8" stroke-dasharray="6 3"/>')
    for i, t in enumerate(text_lines):
        s.text(x + w / 2, y + h / 2 + 5 + 15 * (i - (len(text_lines) - 1) / 2), t,
               anchor="middle", size=12, color="#7a5a00", bold=True)
    return (x, y + h / 2), (x + w, y + h / 2)


def register(s, x, y, w=60, h=80, label="State\nregister"):
    s.rect(x, y, w, h, fill="#ffe1c4", stroke=ORANGE, width=1.8)
    s.wire((x, y + h - 22), (x + 10, y + h - 15), (x, y + h - 8), color=ORANGE)
    for i, t in enumerate(label.split("\n")):
        s.text(x + w / 2, y + 30 + 14 * i, t, anchor="middle", size=11, color=ORANGE, bold=True)
    return (x, y + h / 2), (x + w, y + h / 2), (x, y + h - 15)


# ---------------------------------------------------------------- Moore / Mealy architecture
def fsm_architecture(sync_outputs=False, name="fsm-architecture.svg"):
    W = 760 if sync_outputs else 660
    s = Svg(W, 230)
    s.text(40, 95, "Inputs", anchor="end", bold=True)
    s.text(40, 175, "Clk", anchor="end", bold=True)
    i1, o1 = cloud(s, 80, 60, 130, 70, ["Next-state", "logic"])
    s.line(45, 95, i1[0], i1[1], arrow=True)
    ri, ro, rc = register(s, 270, 55, label="State\nregister")
    s.line(o1[0], o1[1], ri[0], ri[1], arrow=True)
    s.text(240, 85, "next", anchor="middle", size=11, color=GREY)
    s.wire((45, 175), (250, 175), (250, rc[1]), rc, arrow=True)
    i2, o2 = cloud(s, 400, 60, 120, 70, ["Output", "logic"])
    s.line(ro[0], ro[1], i2[0], i2[1], arrow=True)
    s.text(370, 112, "current", anchor="middle", size=11, color=GREY)
    # feedback current state -> next-state logic
    s.wire((360, 95), (360, 30), (145, 30), (145, 58), arrow=True)
    # Mealy path
    s.wire((60, 95), (60, 205), (460, 205), (460, 132), color=RED, width=2, arrow=True)
    s.dot(60, 95, color=RED)
    s.text(250, 222, "Mealy only: inputs also go to the output logic", anchor="middle", size=11,
           color=RED, bold=True)
    if sync_outputs:
        ri2, ro2, rc2 = register(s, 570, 55, label="Output\nregister")
        s.line(o2[0], o2[1], ri2[0], ri2[1], arrow=True)
        s.wire((250, 175), (550, 175), (550, rc2[1]), rc2, arrow=True)
        s.line(ro2[0], ro2[1], 700, ro2[1], arrow=True)
        s.text(705, 100, "Outputs", bold=True)
    else:
        s.line(o2[0], o2[1], 590, o2[1], arrow=True)
        s.text(595, 100, "Outputs", bold=True)
    s.save(P(name), pad_l=20, pad_r=20)


# ---------------------------------------------------------------- combinational vs sequential example
def comb_example():
    s = Svg(470, 190)
    d = s.port_in(50, 35, "d"); b = s.port_in(50, 75, "b")
    c = s.port_in(50, 125, "c"); a = s.port_in(50, 165, "a")
    gi, oi = s.gate("not", 70, 35)
    s.wire(d, gi[0])
    go, oo = s.gate("or", 150, 60)
    s.wire(oi, (130, 35), (130, 45.3), go[0]); s.wire(b, (130, 75), (130, 74.7), go[1])
    s.text(215, 50, "b + d̄", size=11, color=GREY)
    ga, oa = s.gate("not", 70, 165)
    s.wire(a, ga[0])
    g2, o2 = s.gate("and", 150, 140)
    s.wire(c, (130, 125), (130, 125.3), g2[0]); s.wire(oa, (130, 165), (130, 154.7), g2[1])
    s.text(215, 165, "ā·c", size=11, color=GREY)
    g3, o3 = s.gate("and", 260, 100)
    s.wire(oo, (240, 60), (240, 85.3), g3[0]); s.wire(o2, (240, 140), (240, 114.7), g3[1])
    s.port_out(380, 100, "N")
    s.wire(o3, (380, 100))
    s.text(235, 188, "N = ā·c·(b + d̄): depends only on the inputs NOW", anchor="middle",
           size=11, color=GREY, italic=True)
    s.save(P("comb-example.svg"))


# ---------------------------------------------------------------- modulo-4 counter
def mod4_wave():
    # rising edges at 5, 15, 25 ...
    seq = [0, 1, 2, 3, 0, 1, 2]
    qa = [(0, "0")] + [(10 * k + 5, str(seq[k + 1] & 1)) for k in range(6)]
    qb = [(0, "0")] + [(10 * k + 5, str(seq[k + 1] >> 1 & 1)) for k in range(6)]
    st = [(0, "00")] + [(10 * k + 5, f"{seq[k+1]>>1&1}{seq[k+1]&1}") for k in range(6)]
    timing(P("mod4-wave.svg"), [("H", "clock", 5), ("QA", "bit", qa), ("QB", "bit", qb),
                                ("QB QA", "bus", st)], t_end=70,
           title="Modulo-4 counter: the state is stored in 2 flip-flops (QB, QA)",
           notes=["each rising edge moves to the next state: 00 → 01 → 10 → 11 → 00 …"])


# ---------------------------------------------------------------- glitch
def glitch():
    s = Svg(330, 170)
    a = s.port_in(50, 35, "a"); sp = s.port_in(50, 100, "s"); b = s.port_in(50, 150, "b")
    gn, on = s.gate("not", 95, 70)
    s.wire(sp, (80, 100), (80, 70), gn[0]); s.dot(80, 100)
    g1, o1 = s.gate("and", 150, 50, label="c")
    s.wire(a, (130, 35), (130, 35.3), g1[0]); s.wire(on, (140, 70), (140, 64.7), g1[1])
    g2, o2 = s.gate("and", 150, 130, label="d")
    s.wire((80, 100), (130, 100), (130, 115.3), g2[0]); s.wire(b, (130, 150), (130, 144.7), g2[1])
    g3, o3 = s.gate("or", 240, 90)
    s.wire(o1, (225, 50), (225, 75.3), g3[0]); s.wire(o2, (225, 130), (225, 104.7), g3[1])
    s.port_out(320, 90, "y"); s.wire(o3, (320, 90))
    s.save(P("glitch-circuit.svg"))
    # a = b = 1, s falls 1 -> 0 at t=20; each gate = 2 ns
    timing(P("glitch-wave.svg"), [
        ("s", "bit", [(0, "1"), (20, "0")]),
        ("s̄", "bit", [(0, "0"), (22, "1")]),
        ("c = a·s̄", "bit", [(0, "0"), (24, "1")]),
        ("d = s·b", "bit", [(0, "1"), (22, "0")]),
        ("y = c + d", "bit", [(0, "1"), (24, "0"), (26, "1")]),
    ], t_end=40, marks=[(24, "glitch")],
        title="a = b = 1, s goes 1 → 0 (each gate delay = 2 ns)",
        notes=["y should stay 1, but for 2 ns d is already 0 while c is not yet 1"])


# ---------------------------------------------------------------- transient states
def transient():
    timing(P("transient-wave.svg"), [
        ("clk", "clock", 10),
        ("state(1)", "bit", [(0, "0"), (10.6, "1")]),
        ("state(0)", "bit", [(0, "1"), (11.8, "0")]),
        ("state", "bus", [(0, "01"), (10.6, "11"), (11.8, "10")]),
        ("x", "bit", [(0, "1"), (11.0, "0"), (12.2, "1")]),
    ], t_end=30, marks=[(10, "↑")],
        title="State 01 → 10: the two bits don't switch at exactly the same time",
        notes=["for a short moment the state is 11 (where x = 0): x shows a glitch"])


# ---------------------------------------------------------------- generate: 4-bit register
def generate_register():
    s = Svg(420, 440)
    s.port_in(60, 20, "clk"); s.port_in(60, 45, "reset")
    s.port_in(60, 70, "D_in(1..4)")
    for k in range(4):
        y = 95 + 85 * k
        f = s.dff(160, y, label=f"bascules({k+1}) : b", w=80, h=56, reset="async")
        s.wire((60, 70), (100, 70), (100, f["d"][1]), f["d"])
        s.text(110, f["d"][1] - 4, f"D_in({k+1})", size=10, color=GREY)
        s.wire((60, 20), (130, 20), (130, f["clk"][1]), f["clk"])
        s.dot(130, f["clk"][1]) if k < 3 else None
        s.wire((60, 45), (120, 45), (120, y + 62), (200, y + 62), (200, y + 56))
        s.wire(f["q"], (300, f["q"][1]), (300, 70))
        s.text(250, f["q"][1] - 4, f"D_out({k+1})", size=10, color=GREY)
    s.port_out(330, 70, "D_out(1..4)")
    s.wire((300, 70), (330, 70))
    s.save(P("generate-register.svg"))


# ---------------------------------------------------------------- edge detector
def edge_detector():
    s = Svg(520, 200)
    e = s.port_in(70, 50, "entree"); clk = s.port_in(70, 150, "clk")
    f1 = s.dff(110, 30, label="Q1", w=70, h=80)
    f2 = s.dff(230, 30, label="Q2", w=70, h=80)
    s.wire(e, f1["d"]); s.wire(f1["q"], f2["d"])
    s.wire(clk, (95, 150), (95, f1["clk"][1]), f1["clk"])
    s.wire((95, 150), (215, 150), (215, f2["clk"][1]), f2["clk"]); s.dot(95, 150)
    g1, o1 = s.gate("and", 360, 60, neg_in=(1,))
    g2, o2 = s.gate("and", 360, 150, neg_in=(0,))
    s.dot(200, 50)
    s.wire((200, 50), (200, 15), (340, 15), (340, 45.3), g1[0])
    s.wire(f2["q"], (320, 50), (320, 74.7), g1[1])
    s.dot(320, 74.7)
    s.wire((320, 74.7), (320, 164.7), g2[1])
    s.wire((200, 15), (200, 15))
    s.wire((340, 15), (340, 135.3), g2[0])
    s.dot(340, 45.3)
    s.port_out(470, 60, "fm"); s.wire(o1, (470, 60))
    s.port_out(470, 150, "fd"); s.wire(o2, (470, 150))
    s.text(410, 30, "Q1 · not Q2", size=11, color=GREY)
    s.text(410, 185, "Q2 · not Q1", size=11, color=GREY)
    s.save(P("edge-detector.svg"))
    # waveform, edges at 5, 15, ...
    timing(P("edge-detector-wave.svg"), [
        ("clk", "clock", 5),
        ("entree", "bit", [(0, "0"), (22, "1"), (72, "0")]),
        ("Q1", "bit", [(0, "0"), (25, "1"), (75, "0")]),
        ("Q2", "bit", [(0, "0"), (35, "1"), (85, "0")]),
        ("fm", "bit", [(0, "0"), (25, "1"), (35, "0")]),
        ("fd", "bit", [(0, "0"), (75, "1"), (85, "0")]),
    ], t_end=100, title="Edge detector: one pulse of exactly ONE clock cycle per edge")


# ---------------------------------------------------------------- debounce
def debounce():
    s = Svg(560, 250)
    s.port_in(60, 40, "button")
    f1 = s.dff(90, 20, label="FF1", w=60, h=60)
    f2 = s.dff(200, 20, label="FF2", w=60, h=60)
    f3 = s.dff(440, 20, label="FF3", w=60, h=70)
    s.wire((60, 40), f1["d"]); s.wire(f1["q"], f2["d"]); s.wire(f2["q"], f3["d"])
    s.text(448, 80, "ENA", size=10, color=ORANGE)
    s.port_out(540, 40, "result"); s.wire(f3["q"], (540, 40))
    gx, ox = s.gate("xor", 240, 130)
    s.dot(170, 40); s.wire((170, 40), (170, 115.3), gx[0])
    s.dot(280, 40); s.wire((280, 40), (280, 100), (225, 100), (225, 144.7), gx[1])
    p = s.box(330, 110, 90, 70, "Counter", fill="#e3dcff", stroke="#5b3fb0", pins_l=("SCLR", "ENA"),
              pins_r=("Q",), size=12, title_pos="above")
    s.wire(ox, (315, 130), (315, p["SCLR"][1]), p["SCLR"])
    s.raw('<circle cx="473" cy="150" r="13" fill="#fff" stroke="#222" stroke-width="1.6"/>')
    s.text(473, 155, "=", anchor="middle", bold=True)
    s.text(473, 125, "stable_time", anchor="middle", size=10, color=GREY)
    s.wire(p["Q"], (460, p["Q"][1]), (460, 150))
    s.wire((486, 150), (520, 150), (520, 105), (430, 105), (430, 76), (440, 76))
    s.dot(520, 150)
    s.wire((520, 150), (520, 205), (300, 205), (300, p["ENA"][1]), (322, p["ENA"][1]))
    s.bubble(326, p["ENA"][1])
    s.text(280, 238, "the counter restarts at every change; result is updated only after a stable period",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("debounce.svg"))
    timing(P("bounce-wave.svg"), [
        ("button", "bit", [(0, "0"), (10, "1"), (12, "0"), (14, "1"), (16, "0"), (18, "1"),
                           (60, "0"), (62, "1"), (64, "0"), (66, "1"), (68, "0")]),
        ("result", "bit", [(0, "0"), (28, "1"), (78, "0")]),
    ], t_end=100, marks=[(18, "last bounce"), (28, "+10 ms"), (68, "last bounce"), (78, "+10 ms")],
        title="A mechanical button bounces; the debouncer waits 10 ms of stability")


# ---------------------------------------------------------------- setup / hold / tco / tpd
def timing_budget():
    """Times are exaggerated (not to scale) so every interval is readable."""
    s = Svg(780, 320)
    # circuit on the left
    cloud(s, 0, 40, 50, 40, [""])
    f1 = s.dff(70, 30, label="D1", w=56, h=60)
    s.line(50, 60, 70, 50)
    cloud(s, 150, 40, 70, 40, ["tpd"])
    s.wire(f1["q"], (150, 50))
    f2 = s.dff(240, 30, label="D2", w=56, h=60)
    s.wire((220, 60), (230, 60), (230, 50), f2["d"])
    s.port_in(30, 130, "Clk")
    s.wire((30, 130), (60, 130), (60, f1["clk"][1]), f1["clk"])
    s.wire((60, 130), (230, 130), (230, f2["clk"][1]), f2["clk"])
    s.dot(60, 130)
    s.text(150, 175, "(times not to scale)", anchor="middle", size=11, color=GREY, italic=True)
    # waveforms on the right
    x0, sc = 380, 3.4
    X = lambda t: x0 + t * sc
    rows = (("Clk", 55), ("D1", 105), ("Q", 155), ("D2", 205))
    for name, y in rows:
        s.text(x0 - 10, y + 5, name, anchor="end", bold=True)
    # clock rises at 15 and 95 (Tclk = 80)
    s.wire((X(0), 70), (X(15), 70), (X(15), 40), (X(55), 40), (X(55), 70), (X(95), 70), (X(95), 40),
           (X(110), 40), color=BLUE, width=2)
    s.rect(X(7), 93, X(21) - X(7), 24, fill="#c8f0dc", stroke=GREEN, width=1)     # D1 stable
    s.text((X(7) + X(21)) / 2, 109, "stable", anchor="middle", size=10, color=GREEN)
    s.rect(X(23), 143, X(80) - X(23), 24, fill="#c8f0dc", stroke=GREEN, width=1)  # Q new value
    s.text((X(23) + X(80)) / 2, 159, "new Q", anchor="middle", size=10, color=GREEN)
    s.rect(X(48), 193, X(100) - X(48), 24, fill="#c8f0dc", stroke=GREEN, width=1) # D2 valid
    s.text((X(48) + X(100)) / 2, 209, "D2 valid", anchor="middle", size=10, color=GREEN)

    def dim(t1, t2, y, label):
        s.line(X(t1), y, X(t2), y, color=INK, width=1, arrow=True)
        s.line(X(t2), y, X(t1), y, color=INK, width=1, arrow=True)
        s.text((X(t1) + X(t2)) / 2, y - 6, label, anchor="middle", size=12, bold=True)
    for t in (7, 15, 21, 23, 48, 87, 95):
        s.line(X(t), 25, X(t), 235, color="#999", width=1, dash="3 3")
    dim(7, 15, 22, "tsu"); dim(15, 21, 22, "th")
    dim(15, 23, 255, "tco"); dim(23, 48, 255, "tpd"); dim(48, 87, 255, "slack"); dim(87, 95, 255, "tsu")
    dim(15, 95, 285, "Tclk")
    s.text(390, 315, "Tclk > tco + tpd + tsu      ⇒      Fmax = 1 / (tco + tpd + tsu)",
           anchor="middle", bold=True, size=13, color=RED)
    s.save(P("timing-budget.svg"), pad_l=20, pad_r=20)


# ---------------------------------------------------------------- Fmax: chain vs tree
def fmax_examples():
    def ffcol(s, x, ys, names):
        outs = []
        for y, n in zip(ys, names):
            s.text(x - 18, y + 24, n, anchor="end", bold=True)
            f = s.dff(x, y, w=40, h=40)
            s.line(x - 15, y + 20, x, y + 20)
            outs.append(f["q"])
        return outs

    s = Svg(720, 290)
    s.text(170, 15, "Example 1: chain of 3 AND gates", anchor="middle", bold=True)
    q = ffcol(s, 40, (30, 85, 140, 195), "abcd")
    g1, o1 = s.gate("and", 140, 175, h=36, label="1 ns")
    s.wire(q[2], (120, q[2][1] + 0), (120, 163), g1[0]); s.wire(q[3], (120, q[3][1]), (120, 187), g1[1])
    g2, o2 = s.gate("and", 205, 120, h=36, label="1 ns")
    s.wire(q[1], (190, q[1][1]), (190, 108), g2[0]); s.wire(o1, (195, 175), (195, 132), g2[1])
    g3, o3 = s.gate("and", 270, 65, h=36, label="1 ns")
    s.wire(q[0], (255, q[0][1]), (255, 53), g3[0]); s.wire(o2, (260, 120), (260, 77), g3[1])
    s.dff(320, 45, w=40, h=40)
    s.wire(o3, (320, 65))
    s.text(170, 275, "tpd = 3 ns → Fmax = 1/(1+3+1) ns = 200 MHz", anchor="middle", size=12, color=RED, bold=True)

    s.text(540, 15, "Example 2: balanced tree", anchor="middle", bold=True)
    q = ffcol(s, 420, (30, 85, 140, 195), "abcd")
    g1, o1 = s.gate("and", 500, 75, h=36, label="1 ns")
    s.wire(q[0], (485, q[0][1]), (485, 63), g1[0]); s.wire(q[1], (485, q[1][1]), (485, 87), g1[1])
    g2, o2 = s.gate("and", 500, 185, h=36, label="1 ns")
    s.wire(q[2], (485, q[2][1]), (485, 173), g2[0]); s.wire(q[3], (485, q[3][1]), (485, 197), g2[1])
    g3, o3 = s.gate("and", 580, 130, h=36, label="1 ns")
    s.wire(o1, (565, 75), (565, 118), g3[0]); s.wire(o2, (565, 185), (565, 142), g3[1])
    s.dff(640, 110, w=40, h=40)
    s.wire(o3, (640, 130))
    s.text(540, 275, "tpd = 2 ns → Fmax = 1/(1+2+1) ns = 250 MHz", anchor="middle", size=12, color=GREEN, bold=True)
    s.save(P("fmax-examples.svg"), pad_l=30, pad_r=30)


# ---------------------------------------------------------------- combinational loop
def comb_loop():
    s = Svg(560, 175)
    s.text(140, 14, "❌ combinational loop", anchor="middle", bold=True, color=RED)
    a = s.port_in(40, 80, "A")
    g, o = s.gate("and", 80, 70, neg_in=(1,))
    s.wire(a, (60, 80), (60, 58.3), g[0])
    s.wire(o, (190, 70))
    s.dot(170, 70)
    s.wire((170, 70), (170, 120), (65, 120), (65, 84.7), (71, 84.7), color=RED, width=2)
    s.text(195, 64, "V", bold=True, color=GREY)
    s.text(140, 165, "V <= (not V) and A   →   oscillates when A = 1", anchor="middle", size=11,
           color=GREY, italic=True)
    s.text(430, 14, "✅ loop broken by a register", anchor="middle", bold=True, color=GREEN)
    p = s.box(330, 45, 50, 50, "+1", fill="#d7e8f7", stroke=BLUE, size=14)
    f = s.dff(420, 45, label="COUNT", w=60, h=70)
    s.wire((380, 70), (400, 70), (400, 65), f["d"])
    s.wire(f["q"], (520, 65))
    s.dot(505, 65)
    s.wire((505, 65), (505, 135), (315, 135), (315, 70), (330, 70), color=GREEN, width=2)
    s.text(430, 165, "COUNT <= COUNT + 1 inside rising_edge: OK", anchor="middle", size=11,
           color=GREY, italic=True)
    s.save(P("comb-loop.svg"))


if __name__ == "__main__":
    fsm_architecture()
    fsm_architecture(sync_outputs=True, name="fsm-sync-outputs.svg")
    for f in (comb_example, mod4_wave, glitch, transient, generate_register, edge_detector,
              debounce, timing_budget, fmax_examples, comb_loop):
        f()
    print("chapter 4 diagrams written to", os.path.abspath(OUT))
