"""Generate the SVG diagrams of chapter 3.  Run:  python tools/gen_ch3.py"""
import os

from diagrams import Svg, GREY, ORANGE, GREEN, BLUE, INK

OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "assets", "ch3")
os.makedirs(OUT, exist_ok=True)
P = lambda name: os.path.join(OUT, name)
RED = "#c62828"


def tristate(s, x, y, en_from=None, label=None):
    """Tri-state buffer: input at (x, y), output returned; enable enters from the top."""
    ins, out = s.gate("buf", x, y)
    if label:
        s.text(x - 6, y - 14, label, size=11, anchor="end", color=GREY)
    en = (x + 16, y - 8)
    s.text(x + 22, y - 12, "OE", size=10, color=GREY)
    return ins[0], out, en


# ---------------------------------------------------------------- tri-state symbol + table
def tristate_symbol():
    s = Svg(470, 150)
    s.port_in(60, 80, "Input")
    i, o, en = tristate(s, 100, 80)
    s.wire((60, 80), i)
    s.port_in(116, 30, "En")
    s.wire((116, 30), (116, 40), en)
    s.port_out(190, 80, "Output")
    s.wire(o, (190, 80))
    # table
    x0, y0 = 300, 30
    s.rect(x0, y0, 160, 104, fill="#fff", stroke=GREY, width=1)
    for k, (a, b, c) in enumerate((("En", "Input", "Output"), ("0", "X", "Z"), ("1", "0", "0"), ("1", "1", "1"))):
        yy = y0 + 18 + 26 * k
        for j, t in enumerate((a, b, c)):
            col = RED if (k == 1 and j == 2) else INK
            s.text(x0 + 27 + 53 * j, yy, t, anchor="middle", bold=(k == 0), color=col)
        if k < 3:
            s.line(x0, y0 + 26 * (k + 1), x0 + 160, y0 + 26 * (k + 1), color="#ccc", width=1)
    s.text(250, 148, "En = 0 → the output is disconnected (high impedance 'Z')", anchor="middle",
           size=11, color=GREY, italic=True)
    s.save(P("tristate-symbol.svg"))


# ---------------------------------------------------------------- 2 tri-states on one bus
def tristate_bus():
    s = Svg(520, 210)
    s.port_in(60, 30, "ENB1"); s.port_in(60, 80, "D1")
    s.port_in(60, 120, "ENB2"); s.port_in(60, 170, "D2")
    i1, o1, e1 = tristate(s, 150, 80, label="BUSS~1")
    i2, o2, e2 = tristate(s, 150, 170, label="BUSS~0")
    s.wire((60, 80), i1); s.wire((60, 170), i2)
    s.wire((60, 30), (166, 30), e1)
    s.wire((60, 120), (166, 120), e2)
    p = s.box(280, 80, 100, 80, "TRI BUS", fill="#c9e6df", stroke=GREEN, pins_l=("IN0", "IN1"), pins_r=("OUT",), size=12, title_pos="above")
    s.wire(o1, (240, 80), (240, p["IN0"][1]), p["IN0"])
    s.wire(o2, (240, 170), (240, p["IN1"][1]), p["IN1"])
    s.port_out(430, 120, "BUSS")
    s.wire(p["OUT"], (430, 120))
    s.text(260, 205, "BUSS has TWO drivers → its type must be resolved (std_logic)",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("tristate-bus.svg"))


# ---------------------------------------------------------------- conversion map
def conversion_map():
    """Diamond layout: SLV left, signed top, unsigned bottom, integer right.
    Arrows and labels are placed by hand so nothing overlaps."""
    s = Svg(760, 470)
    s.rect(5, 5, 420, 460, fill="#f3f4f6", stroke="#bbb", rx=12, width=1)
    s.text(18, 455, "blue = CAST (same bits, just name the new type)", size=12, color=BLUE, italic=True)
    s.text(750, 455, "orange = conversion FUNCTION", size=12, anchor="end", color=ORANGE, italic=True)

    def node(x, y, name, pkg, above=False):
        s.raw(f'<rect x="{x-72}" y="{y-18}" width="144" height="36" rx="18" fill="#dde3ea" stroke="#556" stroke-width="1.5"/>')
        s.text(x, y + 5, name, anchor="middle", bold=True, size=14)
        s.text(x, y - 24 if above else y + 32, pkg, anchor="middle", size=10, color=GREY)

    def label(x, y, txt, color):
        w = 7.0 * len(txt) + 10
        s.raw(f'<rect x="{x - w/2}" y="{y - 12}" width="{w}" height="19" rx="4" fill="#fff" stroke="{color}" stroke-width="1"/>')
        s.text(x, y + 2, txt, anchor="middle", size=11, color=color, bold=True)

    A = lambda x1, y1, x2, y2, c: s.line(x1, y1, x2, y2, color=c, width=1.7, arrow=True)
    # SLV <-> signed
    A(150, 218, 262, 94, BLUE);  label(232, 172, "signed()", BLUE)
    A(248, 82, 136, 206, BLUE);  label(140, 118, "std_logic_vector()", BLUE)
    # SLV <-> unsigned
    A(136, 264, 248, 388, BLUE); label(228, 298, "unsigned()", BLUE)
    A(262, 376, 150, 252, BLUE); label(140, 356, "std_logic_vector()", BLUE)
    # signed <-> unsigned
    A(290, 82, 290, 388, BLUE);  label(246, 235, "unsigned()", BLUE)
    A(312, 388, 312, 82, BLUE);  label(354, 235, "signed()", BLUE)
    # signed <-> integer
    A(366, 72, 566, 216, ORANGE); label(486, 118, "to_integer()", ORANGE)
    A(570, 228, 360, 80, ORANGE); label(448, 182, "to_signed(x, N)", ORANGE)
    # unsigned <-> integer
    A(360, 398, 566, 254, ORANGE); label(448, 292, "to_integer()", ORANGE)
    A(572, 262, 366, 408, ORANGE); label(500, 362, "to_unsigned(x, N)", ORANGE)

    node(300, 60, "signed", "numeric_std", above=True)
    node(100, 235, "std_logic_vector", "std_logic_1164")
    node(300, 410, "unsigned", "numeric_std")
    node(630, 235, "integer", "std.standard")
    s.text(640, 160, "✗ no direct conversion", size=11, color="#c62828", bold=True, anchor="middle")
    s.text(640, 175, "std_logic_vector ↔ integer", size=11, color="#c62828", bold=True, anchor="middle")
    s.save(P("conversion-map.svg"), pad_l=10, pad_r=10)


# ---------------------------------------------------------------- dual-port RAM
def dual_port_ram():
    s = Svg(560, 230)
    s.port_in(80, 25, "Clock")
    s.port_in(80, 75, "DataWr")
    s.port_in(80, 105, "AddrRd")
    s.port_in(80, 135, "AddrWr")
    s.port_in(80, 165, "Wr")
    s.port_in(80, 200, "Rd")
    p = s.box(150, 50, 140, 140, "RAM 16×8 (SYNC_RAM)", fill="#e3dcff", stroke="#5b3fb0",
              pins_l=("CLK", "DATAIN", "RADDR", "WADDR", "WE"), pins_r=("DATAOUT",), size=13, title_pos="above")
    for name, y in (("DATAIN", 75), ("RADDR", 105), ("WADDR", 135), ("WE", 165)):
        s.wire((80, y), (120, y), (120, p[name][1]), p[name])
    s.wire((80, 25), (130, 25), (130, p["CLK"][1]), p["CLK"])
    ff = s.dff(360, 80, label="DataRd register", w=90, h=90)
    s.wire(p["DATAOUT"], (330, p["DATAOUT"][1]), (330, ff["d"][1]), ff["d"])
    s.dot(130, 25)
    s.wire((130, 25), (340, 25), (340, ff["clk"][1]), ff["clk"])
    s.text(368, 160, "ENA", size=10, color=ORANGE)
    s.wire((80, 200), (345, 200), (345, 155), (360, 155))
    s.port_out(500, 100, "DataRd")
    s.wire(ff["q"], (500, 100))
    s.save(P("dual-port-ram.svg"))


# ---------------------------------------------------------------- inout / IOBUF
def inout_port():
    s = Svg(560, 225)
    # RAM grid
    x0, y0 = 20, 40
    for r in range(5):
        for c in range(5):
            s.rect(x0 + 26 * c, y0 + 24 * r, 26, 24, fill="#fff", stroke="#555", width=1)
    s.text(x0 + 65, y0 + 140, "RAM", anchor="middle", bold=True)
    # out tristate
    s.text(270, 30, "Rd='1' and Wr='0'", anchor="middle", bold=True, size=12)
    s.line(170, 70, 300, 70, arrow=True)
    s.text(200, 64, "data_out", size=12, bold=True)
    i, o, en = tristate(s, 300, 70)
    s.wire((316, 38), en)
    s.wire(o, (420, 70))
    s.dot(420, 70)
    s.port_out(470, 70, "Data")
    s.wire((420, 70), (470, 70))
    # in buffer (reversed)
    s.raw('<polygon points="380,104 380,136 348,120" fill="#d7e8f7" stroke="#222" stroke-width="1.6"/>')
    s.wire((420, 70), (420, 120), (380, 120))
    s.line(348, 120, 172, 120, arrow=True)
    s.text(260, 140, "written into the RAM", anchor="middle", size=11, color=GREY)
    s.text(440, 115, "inout", size=12, color=BLUE, bold=True)
    s.text(280, 218, "Reading: OE = 1, Data is an OUTPUT.  Writing: OE = 0, Data is an INPUT (driven from outside).",
           anchor="middle", size=11, color=GREY, italic=True)
    s.save(P("inout-port.svg"))


if __name__ == "__main__":
    for f in (tristate_symbol, tristate_bus, conversion_map, dual_port_ram, inout_port):
        f()
    print("chapter 3 diagrams written to", os.path.abspath(OUT))
