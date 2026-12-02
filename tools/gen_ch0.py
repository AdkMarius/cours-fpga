"""Generate the SVG diagrams of chapter 0 (digital logic).  Run:  python tools/gen_ch0.py"""
import os

from diagrams import Svg, timing, GREY, ORANGE, GREEN, BLUE, INK

OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "assets", "ch0")
os.makedirs(OUT, exist_ok=True)
P = lambda name: os.path.join(OUT, name)
RED = "#c62828"


# ---------------------------------------------------------------- the 7 basic gates
def gates():
    s = Svg(720, 230)
    items = [("not", "NOT  (NON)", "F = x̄"), ("and", "AND  (ET)", "F = x·y"), ("or", "OR  (OU)", "F = x + y"),
             ("nand", "NAND  (NON ET)", "F = (x·y)‾"), ("nor", "NOR  (NON OU)", "F = (x + y)‾"),
             ("xor", "XOR  (OU EXCLUSIF)", "F = x ⊕ y"), ("xnor", "XNOR", "F = (x ⊕ y)‾")]
    for k, (kind, name, eq) in enumerate(items):
        col, row = k % 4, k // 4
        x, y = 30 + 175 * col, 60 + 110 * row
        ins, out = s.gate(kind, x + 25, y, n=1 if kind == "not" else 2)
        for (ix, iy) in ins:
            s.line(x, iy, ix, iy)
        s.line(out[0], out[1], out[0] + 18, out[1])
        s.text(x + 55, y - 30, name, anchor="middle", bold=True, size=12)
        s.text(x + 55, y + 42, eq, anchor="middle", size=12, color=BLUE)
    s.save(P("gates.svg"), pad_l=10, pad_r=10)


# ---------------------------------------------------------------- XOR with 4 NAND
def xor_nand():
    s = Svg(470, 190)
    x = s.port_in(50, 50, "x"); y = s.port_in(50, 140, "y")
    g1, o1 = s.gate("nand", 120, 95, label="n1")
    s.wire(x, (95, 50), (95, 80.3), g1[0]); s.wire(y, (95, 140), (95, 109.7), g1[1])
    s.dot(95, 50); s.dot(95, 140)
    g2, o2 = s.gate("nand", 230, 45, label="n2")
    g3, o3 = s.gate("nand", 230, 145, label="n3")
    s.wire((95, 50), (95, 30.3), g2[0]); s.wire(o1, (205, 95), (205, 59.7), g2[1])
    s.dot(205, 95); s.wire((205, 95), (205, 130.3), g3[0])
    s.wire((95, 140), (95, 175), (215, 175), (215, 159.7), g3[1])
    g4, o4 = s.gate("nand", 330, 95, label="F")
    s.wire(o2, (315, 45), (315, 80.3), g4[0]); s.wire(o3, (315, 145), (315, 109.7), g4[1])
    s.port_out(430, 95, "F = x ⊕ y"); s.wire(o4, (430, 95))
    s.save(P("xor-nand.svg"), pad_r=110)


# ---------------------------------------------------------------- hazards
def hazard_simple():
    s = Svg(340, 120)
    e = s.port_in(50, 70, "e")
    gn, on = s.gate("not", 110, 45)
    s.dot(80, 70); s.wire(e, (80, 70), (80, 45), gn[0])
    s.text(160, 38, "x = ē", size=11, color=GREY)
    g, o = s.gate("and", 190, 70)
    s.wire(on, (175, 45), (175, 55.3), g[0]); s.wire((80, 70), (80, 84.7), g[1])
    s.port_out(290, 70, "s = e·ē"); s.wire(o, (290, 70))
    s.save(P("hazard-simple.svg"), pad_r=90)
    timing(P("hazard-simple-wave.svg"), [
        ("e", "bit", [(0, "0"), (10, "1"), (30, "0")]),
        ("x = ē", "bit", [(0, "1"), (12, "0"), (32, "1")]),
        ("s = e·x", "bit", [(0, "0"), (12, "1"), (14, "0")]),
    ], t_end=40, marks=[(12, "parasitic pulse")],
        title="s = e·ē should always be 0 … but the inverter is late (τ = 2 ns per gate)")


def hazard_consensus():
    s = Svg(520, 240)
    a = s.port_in(50, 40, "a"); b = s.port_in(50, 80, "b"); c = s.port_in(50, 160, "c")
    g1, o1 = s.gate("and", 190, 55, label="x = a·b")
    s.wire(a, (100, 40), (100, 40.3), g1[0]); s.wire(b, (170, 80), (170, 69.7), g1[1])
    gn, on = s.gate("not", 110, 120)
    s.dot(100, 40); s.wire((100, 40), (100, 120), gn[0])
    g2, o2 = s.gate("and", 190, 135, label="y = ā·c")
    s.wire(on, (175, 120), (175, 120.3), g2[0]); s.wire(c, (175, 160), (175, 149.7), g2[1])
    g3, o3 = s.gate("and", 190, 205)
    s.text(265, 228, "w = b·c (consensus)", size=11, color=GREEN, bold=True)
    s.dot(150, 80); s.wire((150, 80), (150, 190.3), g3[0])
    s.dot(160, 160); s.wire((160, 160), (160, 219.7), g3[1])
    g4, o4 = s.gate("or", 330, 130, n=3, h=60)
    s.wire(o1, (300, 55), (300, 115), g4[0])
    s.wire(o2, (300, 135), (300, 130), g4[1])
    s.wire(o3, (300, 205), (300, 145), g4[2], color=GREEN, width=2)
    s.port_out(440, 130, "F"); s.wire(o4, (440, 130))
    s.save(P("hazard-consensus.svg"))
    timing(P("hazard-consensus-wave.svg"), [
        ("a", "bit", [(0, "1"), (10, "0")]),
        ("x = a·b", "bit", [(0, "1"), (12, "0")]),
        ("ā", "bit", [(0, "0"), (12, "1")]),
        ("y = ā·c", "bit", [(0, "0"), (14, "1")]),
        ("F = x + y", "bit", [(0, "1"), (14, "0"), (16, "1")]),
        ("F with b·c", "bit", [(0, "1")]),
    ], t_end=30, marks=[(14, "hazard")],
        title="b = c = 1, a: 1 → 0 : F = a·b + ā·c should stay 1",
        notes=["adding the consensus term b·c (always 1 here) removes the hazard"])


# ---------------------------------------------------------------- mux function generator
def mux_function():
    s = Svg(430, 200)
    s.port_in(60, 40, "0"); s.port_in(60, 80, "x"); s.port_in(60, 120, "x̄"); s.port_in(60, 160, "1")
    ins, sel, out = s.mux(150, 100, n=4, h=160, labels=["D0", "D1", "D2", "D3"])
    for (px, py), yy in zip(ins, (40, 80, 120, 160)):
        s.wire((60, yy), (110, yy), (110, py), (px, py))
    s.text(200, 12, "S1 = z, S0 = y", anchor="middle", size=12, color=GREY)
    s.line(169, 15, 169, sel[1])
    s.port_out(260, 100, "F"); s.wire(out, (260, 100))
    s.text(215, 196, "F = x·y·z̄ + x̄·ȳ·z + y·z with ONE multiplexer", anchor="middle", size=11,
           color=GREY, italic=True)
    s.save(P("mux-function.svg"))


# ---------------------------------------------------------------- RS NOR latch
def rs_latch():
    s = Svg(420, 190)
    R = s.port_in(50, 45, "R"); S = s.port_in(50, 145, "S")
    g1, o1 = s.gate("nor", 150, 60)
    g2, o2 = s.gate("nor", 150, 130)
    s.wire(R, (130, 45), (130, 45.3), g1[0])
    s.wire(S, (130, 145), (130, 144.7), g2[1])
    s.port_out(330, 60, "Q"); s.wire(o1, (330, 60))
    s.port_out(330, 130, "Q̄"); s.wire(o2, (330, 130))
    # cross feedback
    s.dot(260, 60); s.wire((260, 60), (260, 90), (120, 100), (120, 115.3), g2[0], color=BLUE, width=2)
    s.dot(280, 130); s.wire((280, 130), (280, 100), (110, 85), (110, 74.7), g1[1], color=BLUE, width=2)
    s.text(210, 185, "each output is fed back to the other gate: that's the MEMORY", anchor="middle",
           size=11, color=GREY, italic=True)
    s.save(P("rs-latch.svg"))
    timing(P("rs-latch-wave.svg"), [
        ("R", "bit", [(0, "0"), (50, "1"), (65, "0")]),
        ("S", "bit", [(0, "0"), (15, "1"), (30, "0")]),
        ("Q", "bit", [(0, "0"), (16, "1"), (51, "0")]),
        ("Q̄", "bit", [(0, "1"), (17, "0"), (52, "1")]),
    ], t_end=80, marks=[(15, "t1 SET"), (30, "t2 memory"), (50, "t3 RESET"), (65, "t4 memory")],
        title="RS latch (NOR): S sets, R resets, S = R = 0 remembers")


# ---------------------------------------------------------------- master-slave
def master_slave():
    s = Svg(560, 170)
    s.port_in(60, 60, "D"); s.port_in(60, 140, "CLK")
    m = s.box(110, 30, 120, 80, "MASTER latch", fill="#e3f2fd", stroke=BLUE, pins_l=("D", "E"), pins_r=("Q",), size=12)
    sl = s.box(330, 30, 120, 80, "SLAVE latch", fill="#ffe1c4", stroke=ORANGE, pins_l=("D", "E"), pins_r=("Q",), size=12)
    s.wire((60, 60), (90, 60), (90, m["D"][1]), m["D"])
    s.wire(m["Q"], (290, m["Q"][1]), (290, sl["D"][1]), sl["D"])
    s.text(270, 52, "Q'", size=12, color=GREY, bold=True)
    s.wire((60, 140), (95, 140), (95, m["E"][1]), m["E"])
    s.dot(95, 140)
    gi, oi = s.gate("not", 250, 140)
    s.wire((95, 140), gi[0])
    s.wire(oi, (310, 140), (310, sl["E"][1]), sl["E"])
    s.port_out(500, 70, "Q"); s.wire(sl["Q"], (500, 70))
    s.text(280, 168, "CLK = 1: master copies D, slave frozen   ·   CLK = 0: master frozen, slave copies master",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("master-slave.svg"))


# ---------------------------------------------------------------- counters
def ripple_counter():
    s = Svg(620, 160)
    s.port_in(50, 110, "CLK")
    prev = (50, 110)
    for k, name in enumerate(("QA", "QB", "QC", "QD")):
        x = 90 + 130 * k
        f = s.dff(x, 40, label=f"T flip-flop ({name})", w=80, h=80, clk_neg=True, d_label="T=1")
        s.wire(prev, (x - 20, prev[1]), (x - 20, f["clk"][1]), f["clk"])
        s.wire(f["q"], (x + 105, f["q"][1]))
        s.text(x + 100, 52, name, bold=True, color=BLUE)
        prev = (x + 95, f["q"][1])
        s.dot(*prev)
        s.wire(prev, (x + 95, 140), (x + 110, 140))
        prev = (x + 110, 140)
    s.text(310, 158, "each stage is clocked by the falling edge of the previous one: bits switch one AFTER the other",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("ripple-counter.svg"))
    # 7 -> 8 transition with 2 ns per stage
    timing(P("ripple-wave.svg"), [
        ("CLK", "bit", [(0, "1"), (10, "0")]),
        ("QA", "bit", [(0, "1"), (12, "0")]),
        ("QB", "bit", [(0, "1"), (14, "0")]),
        ("QC", "bit", [(0, "1"), (16, "0")]),
        ("QD", "bit", [(0, "0"), (18, "1")]),
        ("value", "bus", [(0, "7"), (12, "6"), (14, "4"), (16, "0"), (18, "8")]),
    ], t_end=26, marks=[(10, "↓")], title="Ripple counter going from 7 to 8: transient states 6, 4, 0")


def sync_counter():
    s = Svg(700, 230)
    s.port_in(50, 190, "CLK")
    s.text(48, 45, "R = 1", anchor="end", color=GREY, bold=True)
    carry = (50, 40)                          # carry into stage 0 = R (enable)
    for k, name in enumerate(("QA", "QB", "QC", "QD")):
        x = 100 + 150 * k
        f = s.dff(x, 90, label=f"JK ({name})", w=70, h=80, d_label="J=K")
        # carry -> J=K input
        s.wire(carry, (x - 15, carry[1]), (x - 15, f["d"][1]), f["d"])
        # clock (shared)
        s.wire((50, 190), (x - 25, 190), (x - 25, f["clk"][1]), f["clk"])
        if k < 3:
            s.dot(x - 25, 190)
        s.text(x + 82, 104, name, bold=True, color=BLUE)
        s.wire(f["q"], (x + 100, f["q"][1]))
        if k < 3:
            # next carry = carry AND Q  (computed by an AND gate above)
            g, o = s.gate("and", x + 70, 45, h=34)
            s.dot(x - 15, carry[1])
            s.wire((x - 15, carry[1]), (x - 15, 20), (x + 60, 20), (x + 60, 36.3), g[0])
            s.dot(x + 90, f["q"][1])
            s.wire((x + 90, f["q"][1]), (x + 90, 70), (x + 62, 70), (x + 62, 53.7), g[1])
            carry = o
    s.text(350, 225, "all flip-flops share the SAME clock; a bit toggles (J=K=1) when all lower bits are 1 (the carry)",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("sync-counter.svg"))


if __name__ == "__main__":
    for f in (gates, xor_nand, hazard_simple, hazard_consensus, mux_function, rs_latch, master_slave,
              ripple_counter, sync_counter):
        f()
    print("chapter 0 diagrams written to", os.path.abspath(OUT))
