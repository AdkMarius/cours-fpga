"""Generate the SVG diagrams of chapter 2.  Run:  python tools/gen_ch2.py"""
import os

from diagrams import Svg, timing, GREY, ORANGE, GREEN, BLUE

OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "assets", "ch2")
os.makedirs(OUT, exist_ok=True)
P = lambda name: os.path.join(OUT, name)


# ---------------------------------------------------------------- RTL idea
def rtl_register():
    s = Svg(470, 190)
    s.rect(70, 20, 150, 120, fill="#f7f9fc", stroke=GREY, dash="5 4", width=1)
    s.rect(240, 20, 120, 120, fill="#fff7ef", stroke=GREY, dash="5 4", width=1)
    s.text(145, 158, "Combinational logic", anchor="middle", color=GREY, size=12)
    s.text(300, 158, "Register (flip-flop)", anchor="middle", color=GREY, size=12)
    ins, out = s.gate("not", 115, 60)
    ff = s.dff(258, 40, w=80, h=86)
    s.wire(out, ff["d"])
    s.wire(ff["q"], (395, 60))
    s.dot(380, 60)
    s.wire((380, 60), (380, 32), (95, 32), (95, 60), ins[0])
    s.port_out(395, 60, "Q")
    s.port_in(60, 96, "clk")
    s.wire((60, 96), ff["clk"])
    s.text(235, 182, "Each clock edge: Q ← not Q  (data transferred register → logic → register)",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("rtl-register.svg"))


# ---------------------------------------------------------------- Example circuit
def example_circuit():
    s = Svg(440, 190)
    a = s.port_in(50, 40, "A")
    b = s.port_in(50, 85, "B")
    c = s.port_in(50, 150, "C")
    g1, o1 = s.gate("nand", 150, 50, label="Y1 = not(A and B)")
    g2, o2 = s.gate("and", 150, 140, neg_in=(1,), label="Y2 = B and not C")
    s.wire(a, (100, 40), g1[0])
    s.wire(b, (110, 85), (110, 64.7), g1[1])
    s.dot(110, 85)
    s.wire((110, 85), (110, 125.3), g2[0])
    s.wire(c, (100, 150), (100, 154.7), g2[1])
    g3, o3 = s.gate("or", 270, 95)
    s.wire(o1, (250, 50), (250, 80.3), g3[0])
    s.wire(o2, (250, 140), (250, 109.7), g3[1])
    s.port_out(370, 95, "Y")
    s.wire(o3, (370, 95))
    s.save(P("example-circuit.svg"))


# ---------------------------------------------------------------- port modes
def port_modes():
    s = Svg(420, 200)
    s.rect(140, 25, 130, 150, fill="#f4f6fb", stroke=BLUE, width=2)
    s.text(205, 105, "entity", anchor="middle", color=BLUE, bold=True)
    s.line(60, 100, 138, 100, arrow=True)
    s.text(55, 104, "in", anchor="end", bold=True, color=BLUE)
    s.line(272, 50, 350, 50, arrow=True)
    s.text(356, 54, "out", bold=True, color=BLUE)
    s.line(272, 100, 350, 100, arrow=True)
    s.line(350, 100, 274, 100, arrow=True)
    s.text(356, 104, "inout", bold=True, color=BLUE)
    s.line(272, 150, 350, 150, arrow=True)
    s.wire((300, 150), (300, 165), (255, 165), (255, 152), arrow=True)
    s.text(356, 154, "buffer", bold=True, color=BLUE)
    s.text(210, 192, "buffer = output that can also be read inside (avoid it for synthesis)",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("port-modes.svg"))


# ---------------------------------------------------------------- 2-to-1 mux
def mux_symbol():
    s = Svg(380, 160)
    s.port_in(60, 55, "A")
    s.port_in(60, 95, "B")
    ins, sel, out = s.mux(130, 75, n=2, h=90)
    s.wire((60, 55), ins[0])
    s.wire((60, 95), ins[1])
    s.port_in(149, 150, "S0")
    s.wire((149, 150), (149, 140), (149, 127), (149, 128))
    s.line(149, 143, 149, 112)
    s.port_out(200, 75, "Z")
    s.wire(out, (200, 75))
    s.rect(270, 40, 90, 80, fill="#fff", stroke=GREY, width=1)
    s.line(270, 66, 360, 66, color=GREY, width=1)
    s.line(315, 40, 315, 120, color=GREY, width=1)
    s.text(292, 58, "S0", anchor="middle", bold=True)
    s.text(337, 58, "Z", anchor="middle", bold=True)
    s.text(292, 88, "0", anchor="middle"); s.text(337, 88, "A", anchor="middle")
    s.text(292, 112, "1", anchor="middle"); s.text(337, 112, "B", anchor="middle")
    s.save(P("mux-symbol.svg"))


# ---------------------------------------------------------------- Example4 RTL (2 muxes)
def example4_rtl():
    s = Svg(470, 200)
    s.port_in(50, 40, "B")
    s.port_in(50, 130, "A")
    s.text(118, 89, "'0'", size=12, color=GREY)
    i1, sel1, o1 = s.mux(140, 100, n=2, h=80, label="Y~0", labels=["0", "1"])
    s.wire((136, 85), i1[0])
    s.bubble(135.5, 113.3)
    s.wire((50, 130), (100, 130), (100, 113.3), (131, 113.3))
    s.wire((50, 40), (159, 40), sel1)
    i2, sel2, o2 = s.mux(280, 120, n=2, h=80, label="Y~1", sel_neg=True)
    s.wire(o1, (240, 100), (240, 105), i2[0])
    s.dot(100, 130)
    s.wire((100, 130), (100, 165), (250, 165), (250, 133.3), i2[1])
    s.dot(159, 40)
    s.wire((159, 40), (299, 40), sel2)
    s.port_out(380, 120, "Y")
    s.wire(o2, (380, 120))
    s.text(235, 192, "B=0 → 2nd mux takes input 1 = A      B=1 → input 0 = 1st mux = not A",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("example4-rtl.svg"))


# ---------------------------------------------------------------- MUX41 RTL (selected)
def mux41_symbol():
    s = Svg(360, 170)
    for k, y in enumerate((35, 65, 95, 125)):
        s.port_in(70, y, f"I({k})")
    ins, sel, out = s.mux(150, 80, n=4, h=140, labels=["00", "01", "10", "11"])
    for (x, y), yy in zip(ins, (35, 65, 95, 125)):
        s.wire((70, yy), (x, y))
    s.port_in(169, 165, "SEL")
    s.line(169, 165, 169, 17)
    s.port_out(240, 80, "Y")
    s.wire(out, (240, 80))
    s.save(P("mux41-symbol.svg"))


# ---------------------------------------------------------------- half adder with NANDs
def halfadder():
    s = Svg(520, 260)
    s.rect(70, 15, 360, 225, fill="#fafafa", stroke=GREY, dash="5 4", width=1)
    s.text(78, 32, "HALFADDER", color=GREY, bold=True, size=12)
    x = s.port_in(50, 70, "X")
    y = s.port_in(50, 190, "Y")
    ga, oa = s.gate("nand", 120, 130, label="NANDA")
    gb, ob = s.gate("nand", 230, 70, label="NANDB")
    gc, oc = s.gate("nand", 230, 190, label="NANDC")
    gd, od = s.gate("nand", 340, 130, label="NANDD")
    s.wire(x, (95, 70), (95, 115.3), ga[0])
    s.dot(95, 70)
    s.wire((95, 70), (200, 70), (200, 55.3), gb[0])
    s.wire(y, (105, 190), (105, 144.7), ga[1])
    s.dot(105, 190)
    s.wire((105, 190), (200, 190), (200, 204.7), gc[1])
    s.wire(oa, (205, 130), (205, 84.7), gb[1])
    s.dot(205, 130)
    s.wire((205, 130), (205, 175.3), gc[0])
    s.text(188, 125, "S3", size=11, color=GREY)
    s.wire(ob, (320, 70), (320, 115.3), gd[0])
    s.text(296, 64, "S1", size=11, color=GREY)
    s.wire(oc, (320, 190), (320, 144.7), gd[1])
    s.text(296, 210, "S2", size=11, color=GREY)
    s.port_out(470, 130, "S")
    s.wire(od, (470, 130))
    s.dot(185, 130)
    s.wire((185, 130), (185, 228), (470, 228))
    s.port_out(470, 228, "C")
    s.save(P("halfadder-nand.svg"))


# ---------------------------------------------------------------- LOGIC = 2 x ANDOR
def logic_andor():
    s = Svg(560, 330)
    # inner ANDOR
    s.rect(20, 15, 240, 120, fill="#fafafa", stroke=GREY, dash="5 4", width=1)
    s.text(28, 32, "ANDOR", color=GREY, bold=True, size=12)
    a = s.port_in(70, 55, "A"); b = s.port_in(70, 80, "B"); c = s.port_in(70, 115, "C")
    g1, o1 = s.gate("and", 100, 67)
    s.wire(a, (85, 55), (85, 52.3), g1[0]); s.wire(b, (85, 80), (85, 81.7), g1[1])
    g2, o2 = s.gate("or", 160, 90)
    s.wire(o1, (150, 67), (150, 75.3), g2[0]); s.wire(c, (150, 115), (150, 104.7), g2[1])
    s.port_out(230, 90, "F"); s.wire(o2, (230, 90))
    s.text(140, 150, "F = (A and B) or C", anchor="middle", size=12, color=GREY, italic=True)
    # LOGIC
    s.rect(60, 170, 450, 150, fill="#fafafa", stroke=GREY, dash="5 4", width=1)
    s.text(68, 187, "LOGIC", color=GREY, bold=True, size=12)
    pins = {}
    for n, yy in zip("JKLMN", (200, 225, 250, 275, 300)):
        pins[n] = s.port_in(110, yy, n)
    b1 = s.box(150, 192, 90, 66, "ANDOR1", pins_l=("A", "B", "C"), pins_r=("F",), size=12)
    b2 = s.box(330, 232, 90, 76, "ANDOR2", pins_l=("A", "B", "C"), pins_r=("F",), size=12)
    s.wire(pins["J"], (130, 200), (130, b1["A"][1]), b1["A"])
    s.wire(pins["K"], (135, 225), b1["B"])
    s.wire(pins["L"], (140, 250), (140, b1["C"][1]), b1["C"])
    s.wire(b1["F"], (290, b1["F"][1]), (290, b2["A"][1]), b2["A"])
    s.dot(290, b1["F"][1])
    s.text(262, b1["F"][1] - 6, "S", size=12, color=GREY, bold=True)
    s.wire((290, b1["F"][1]), (290, 200), (470, 200))
    s.port_out(470, 200, "P")
    s.wire(pins["M"], (300, 275), (300, b2["B"][1]), b2["B"])
    s.wire(pins["N"], (310, 300), (310, b2["C"][1]), b2["C"])
    s.wire(b2["F"], (470, b2["F"][1]))
    s.port_out(470, b2["F"][1], "Q")
    s.save(P("logic-andor.svg"))


# ---------------------------------------------------------------- latch vs flip-flop
def latch_vs_ff():
    timing(P("latch-waveform.svg"), [
        ("C (enable)", "bit", [(0, "0"), (20, "1"), (40, "0"), (60, "1"), (80, "0")]),
        ("D", "bit", [(0, "0"), (10, "1"), (26, "0"), (31, "1"), (48, "0"), (52, "1"),
                      (66, "0"), (70, "1"), (90, "0")]),
        ("Q", "bit", [(0, "U"), (20, "1"), (26, "0"), (31, "1"), (66, "0"), (70, "1")]),
    ], t_end=100, title="Latch (verrou): transparent while C = 1, holds while C = 0",
        marks=[(20, "open"), (40, "hold"), (60, "open"), (80, "hold")])
    # flip-flop: clock period 20, rising edges at 10, 30, 50, 70, 90
    d = [(0, "0"), (24, "1"), (44, "0"), (47, "1"), (75, "0")]
    timing(P("ff-waveform.svg"), [
        ("CK", "clock", 10),
        ("D", "bit", d),
        ("Q", "bit", [(0, "U"), (10, "0"), (30, "1"), (90, "0")]),
    ], t_end=100, title="Flip-flop (bascule D): Q copies D only on rising edges ↑",
        marks=[(10, "↑"), (30, "↑"), (50, "↑"), (70, "↑"), (90, "↑")],
        notes=["the short dip of D between 44 and 47 is ignored: no rising edge"])


# ---------------------------------------------------------------- Example7: latch vs AND
def example7_hw():
    s = Svg(600, 150)
    s.text(140, 20, "incomplete if → LATCH", anchor="middle", bold=True, color="#c62828")
    s.port_in(40, 60, "A")
    s.port_in(40, 100, "B")
    p = s.box(80, 40, 120, 80, "LATCH", fill="#fdecea", stroke="#c62828",
              pins_l=("DATAIN", "ENABLE"), pins_r=("Q",), size=12)
    s.wire((40, 60), (60, 60), (60, p["DATAIN"][1]), p["DATAIN"])
    s.bubble(75.5, p["ENABLE"][1])
    s.wire((40, 100), (60, 100), (60, p["ENABLE"][1]), (71, p["ENABLE"][1]))
    s.port_out(230, 80, "Y")
    s.wire(p["Q"], (230, 80))
    s.text(140, 140, "Y keeps its old value when B = 1", anchor="middle", size=11, color=GREY, italic=True)

    s.text(450, 20, "complete if → AND gate", anchor="middle", bold=True, color=GREEN)
    s.port_in(380, 60, "A")
    s.port_in(380, 100, "B")
    g, o = s.gate("and", 420, 80, neg_in=(1,))
    s.wire((380, 60), (400, 60), (400, 65.3), g[0])
    s.wire((380, 100), (400, 100), (400, 94.7), g[1])
    s.port_out(520, 80, "Y")
    s.wire(o, (520, 80))
    s.text(450, 140, "Y = A and not B (no memory)", anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("example7-latch-vs-and.svg"))


# ---------------------------------------------------------------- default assignment muxes
def default_assign():
    s = Svg(430, 190)
    s.port_in(60, 30, "SELB")
    s.port_in(60, 55, "SELA")
    s.text(120, 89, "'0'", size=12, color=GREY)
    s.port_in(60, 125, "A")
    s.port_in(60, 165, "B")
    i1, sel1, o1 = s.mux(150, 105, n=2, h=80, label="F~0")
    s.wire((145, 85), i1[0])
    s.wire((60, 125), i1[1])
    s.wire((60, 55), (169, 55), sel1)
    i2, sel2, o2 = s.mux(270, 125, n=2, h=80, label="F~1")
    s.wire(o1, (230, 105), (230, 105), i2[0])
    s.wire((60, 165), (230, 165), (230, 138.3), i2[1])
    s.wire((60, 30), (289, 30), sel2)
    s.port_out(360, 125, "F")
    s.wire(o2, (360, 125))
    s.save(P("default-assign.svg"))


# ---------------------------------------------------------------- Example10 / 11
def example10_hw():
    s = Svg(640, 200)
    a = s.port_in(50, 50, "A"); b = s.port_in(50, 80, "B"); clk = s.port_in(50, 175, "CLK")
    g, o = s.gate("and", 80, 65)
    s.wire(a, (70, 50), (70, 50.3), g[0]); s.wire(b, (70, 80), (70, 79.7), g[1])
    fp = s.dff(170, 45, label="P")
    fq = s.dff(300, 45, label="Q")
    fr = s.dff(440, 45, label="R", d_neg=True)
    s.wire(o, (150, 65), fp["d"])
    s.wire(fp["q"], fq["d"])
    s.wire(fq["q"], (400, 65), fr["d"])
    s.port_out(570, 65, "R")
    s.wire(fr["q"], (570, 65))
    s.wire(clk, (150, 175), (150, 101), fp["clk"])
    s.dot(150, 175)
    s.wire((150, 175), (285, 175), (285, 101), fq["clk"])
    s.dot(285, 175)
    s.wire((285, 175), (420, 175), (420, 101), fr["clk"])
    s.text(320, 196, "3 assignments in a clocked process = 3 flip-flops (each one clock cycle later)",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("example10-rtl.svg"))

    s = Svg(470, 170)
    a = s.port_in(50, 50, "A"); b = s.port_in(50, 80, "B"); clk = s.port_in(50, 140, "CLK")
    g, o = s.gate("and", 80, 65)
    s.wire(a, (70, 50), (70, 50.3), g[0]); s.wire(b, (70, 80), (70, 79.7), g[1])
    fp = s.dff(170, 45, label="P")
    s.wire(o, (150, 65), fp["d"])
    s.wire(clk, (150, 140), (150, 101), fp["clk"])
    gi, oi = s.gate("not", 290, 65)
    s.wire(fp["q"], gi[0])
    s.text(262, 58, "Q", size=12, color=GREY, bold=True)
    s.port_out(380, 65, "R")
    s.wire(oi, (380, 65))
    s.text(235, 165, "Q <= P and R <= not Q outside the process: plain wires, no flip-flop",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("example11-rtl.svg"))


def example10_wave():
    # inputs change at t = 0, 10, 20, ... ; rising edges at 5, 15, ...
    ab = [(0, 1), (1, 0), (0, 1), (0, 0), (1, 1), (0, 0), (0, 0)]
    A = [(10 * k, str(a)) for k, (a, b) in enumerate(ab)]
    B = [(10 * k, str(b)) for k, (a, b) in enumerate(ab)]
    Pv, Qv, Rv = "U", "U", "U"
    Pw, Qw, Rw = [(0, "U")], [(0, "U")], [(0, "U")]
    for k, (a, b) in enumerate(ab):
        t = 10 * k + 5
        nP = str(a & b)
        nQ = Pv
        nR = {"0": "1", "1": "0"}.get(Qv, "U")
        Pv, Qv, Rv = nP, nQ, nR
        Pw.append((t, Pv)); Qw.append((t, Qv)); Rw.append((t, Rv))
    timing(P("example10-wave.svg"), [
        ("CLK", "clock", 5), ("A", "bit", A), ("B", "bit", B),
        ("P", "bit", Pw), ("Q", "bit", Qw), ("R", "bit", Rw),
    ], t_end=70, marks=[(10 * k + 5, str(k + 1)) for k in range(7)],
        title="Example10: P = A and B, Q = old P, R = not (old Q)")


# ---------------------------------------------------------------- resets
def reset_wave():
    # clock period 10, rising edges at 5, 15, 25, ...
    timing(P("reset-wave.svg"), [
        ("CLK", "clock", 5),
        ("D", "bit", [(0, "1")]),
        ("Reset", "bit", [(0, "0"), (18, "1"), (32, "0")]),
        ("Q1 async", "bit", [(0, "U"), (5, "1"), (18, "0"), (35, "1")]),
        ("Q2 sync", "bit", [(0, "U"), (5, "1"), (25, "0"), (35, "1")]),
    ], t_end=50, marks=[(5, "↑"), (15, "↑"), (25, "↑"), (35, "↑"), (45, "↑")],
        title="Asynchronous vs synchronous reset",
        notes=["Q1 drops as soon as Reset = 1; Q2 waits for the next rising edge ↑"])


# ---------------------------------------------------------------- shift register
def shift_register():
    s = Svg(700, 190)
    si = s.port_in(50, 60, "serial_in")
    clk = s.port_in(50, 140, "clk")
    rst = s.port_in(50, 175, "rst")
    xs = (90, 230, 370, 510)
    names = ("Q1", "Q2", "Q3", "serial_out")
    prev = si
    ffs = []
    for x, n in zip(xs, names):
        f = s.dff(x, 40, label=n, w=80, h=80, reset="async")
        s.wire(prev, f["d"])
        prev = f["q"]
        ffs.append(f)
    s.port_out(640, 60, "serial_out")
    s.wire(prev, (640, 60))
    for f in ffs:
        x, y = f["clk"]
        s.wire((x - 15, 140), (x - 15, y), (x, y))
        s.dot(x - 15, 140)
        rx, ry = f["rst"]
        s.wire((rx, 175), (rx, ry))
        s.dot(rx, 175)
    s.line(50, 140, 495, 140)
    s.line(50, 175, 550, 175)
    s.save(P("shift-register.svg"))


def shift_wave():
    # reproduces code/ch2/06-testbench/shift_tb.vhd
    sin = [(0, "0"), (10, "1"), (20, "1"), (30, "0"), (40, "1")]
    def val(sig, t):
        v = "U"
        for tt, vv in sig:
            if tt <= t:
                v = vv
        return v
    q = ["U", "U", "U", "U"]
    out = [(0, "U"), (2, "0")]
    for edge in range(5, 100, 10):
        if edge < 4:
            continue
        q = [val(sin, edge - 0.1)] + q[:3]
        out.append((edge, q[3] if q[3] != "U" else "0"))
    # merge identical consecutive values
    merged = []
    for t, v in out:
        if not merged or merged[-1][1] != v:
            merged.append((t, v))
    timing(P("shift-wave.svg"), [
        ("clk", "clock", 5),
        ("rst", "bit", [(0, "0"), (2, "1"), (4, "0")]),
        ("s_in", "bit", sin),
        ("s_out", "bit", merged),
    ], t_end=90, ticks=10, title="shift_tb: each bit of s_in comes out 3 clock edges later",
        marks=[(5, "b0"), (15, "b1"), (25, "b2"), (35, "b3"), (45, "b4")])


# ---------------------------------------------------------------- delta delay
def delta_delay():
    s = Svg(520, 200)
    s.text(260, 20, "process(A, B): B <= A; C <= B;   — A rises at time t", anchor="middle", bold=True, size=12)
    left, x0 = 60, 150
    d = 90
    rows = (("A", 0), ("B", 1), ("C", 2))
    for i, (name, k) in enumerate(rows):
        y = 50 + i * 40
        s.text(left, y + 14, name, anchor="end", bold=True)
        sw = x0 + k * d
        s.wire((left + 10, y + 22), (sw, y + 22), (sw, y), (480, y), color=GREEN, width=2)
    for k, lab in enumerate(("t", "t + δ", "t + 2δ")):
        x = x0 + k * d
        s.line(x, 40, x, 172, color="#d32f2f", dash="4 3", width=1.2)
        s.text(x, 188, lab, anchor="middle", color="#d32f2f", bold=True, size=12)
    s.text(x0 + d / 2, 44, "δ", anchor="middle", color=GREY)
    s.text(x0 + 1.5 * d, 44, "δ", anchor="middle", color=GREY)
    s.save(P("delta-delay.svg"))


# ---------------------------------------------------------------- variable vs signal
def variable_vs_signal():
    s = Svg(660, 190)
    s.text(150, 20, "V is a VARIABLE", anchor="middle", bold=True, color=GREEN)
    a = s.port_in(40, 50, "A"); b = s.port_in(40, 80, "B"); c = s.port_in(40, 120, "C")
    g1, o1 = s.gate("and", 70, 65)
    s.wire(a, (60, 50), (60, 50.3), g1[0]); s.wire(b, (60, 80), (60, 79.7), g1[1])
    g2, o2 = s.gate("or", 145, 92)
    s.wire(o1, (135, 65), (135, 77.3), g2[0]); s.wire(c, (135, 120), (135, 106.7), g2[1])
    g3, o3 = s.gate("not", 220, 92)
    s.wire(o2, g3[0])
    s.port_out(270, 92, "F"); s.wire(o3, (270, 92))
    s.text(150, 160, "F = not((A and B) or C)", anchor="middle", size=12, color=GREY, italic=True)

    s.text(500, 20, "V is a SIGNAL", anchor="middle", bold=True, color="#c62828")
    s.port_in(390, 50, "A"); s.port_in(390, 75, "B")
    s.text(398, 70, "(unused!)", size=11, color="#c62828")
    c2 = s.port_in(390, 120, "C")
    g4, o4 = s.gate("or", 440, 105)
    s.wire(c2, (420, 120), (420, 119.7), g4[1])
    s.wire(o4, (530, 105))
    s.dot(515, 105)
    s.wire((515, 105), (515, 140), (425, 140), (425, 130), (425, 90.3), g4[0])
    s.text(520, 98, "V", size=12, color=GREY, bold=True)
    g5, o5 = s.gate("not", 530, 105)
    s.port_out(590, 105, "F"); s.wire(o5, (590, 105))
    s.text(500, 165, "only the LAST assignment V <= V or C counts:", anchor="middle", size=11, color=GREY, italic=True)
    s.text(500, 180, "V is fed back into itself (combinational loop)", anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("variable-vs-signal.svg"))


if __name__ == "__main__":
    for f in (rtl_register, example_circuit, port_modes, mux_symbol, example4_rtl, mux41_symbol,
              halfadder, logic_andor, latch_vs_ff, example7_hw, default_assign, example10_hw,
              example10_wave, reset_wave, shift_register, shift_wave, delta_delay, variable_vs_signal):
        f()
    print("chapter 2 diagrams written to", os.path.abspath(OUT))
