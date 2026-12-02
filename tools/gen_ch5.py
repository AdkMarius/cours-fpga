"""Generate the SVG diagrams of chapter 5.  Run:  python tools/gen_ch5.py"""
import os

from diagrams import Svg, GREY, ORANGE, GREEN, BLUE, INK

OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "assets", "ch5")
os.makedirs(OUT, exist_ok=True)
P = lambda name: os.path.join(OUT, name)
RED = "#c62828"
HPS_FILL, HPS_INK = "#dbe7f7", BLUE
FPGA_FILL, FPGA_INK = "#e3f1dc", GREEN


# ---------------------------------------------------------------- SoC structure
def soc_structure():
    s = Svg(820, 330)
    # chip
    s.rect(200, 20, 420, 230, fill="#f4f6fb", stroke=INK, rx=8, width=2)
    s.text(410, 240, "Cyclone V SoC (one chip)", anchor="middle", bold=True, color=GREY)
    # HPS
    s.rect(225, 50, 160, 160, fill=HPS_FILL, stroke=HPS_INK, rx=6, width=1.8)
    s.text(305, 80, "HPS", anchor="middle", bold=True, size=16, color=HPS_INK)
    for i, t in enumerate(["ARM Cortex-A9", "dual core", "up to 800 MHz", "(software)"]):
        s.text(305, 110 + 20 * i, t, anchor="middle", size=12, color=HPS_INK)
    # FPGA
    s.rect(435, 50, 160, 160, fill=FPGA_FILL, stroke=FPGA_INK, rx=6, width=1.8)
    s.text(515, 80, "FPGA", anchor="middle", bold=True, size=16, color=FPGA_INK)
    for i, t in enumerate(["32 000 ALM", "128 000 flip-flops", "≈ 550 KB memory", "(your VHDL)"]):
        s.text(515, 110 + 20 * i, t, anchor="middle", size=12, color=FPGA_INK)
    # bridge
    s.line(387, 130, 431, 130, width=2.2, arrow=True)
    s.line(433, 140, 389, 140, width=2.2, arrow=True)
    s.text(410, 165, "bridges", anchor="middle", size=11, color=GREY)
    # HPS side peripherals
    for i, t in enumerate(["DDR3 1 GB", "Ethernet", "USB host", "UART-to-USB", "micro SD"]):
        y = 45 + 34 * i
        s.rect(20, y, 130, 26, fill=HPS_FILL, stroke=HPS_INK, rx=4, width=1.2)
        s.text(85, y + 18, t, anchor="middle", size=12, color=HPS_INK)
        s.line(152, y + 13, 223, 130, color=HPS_INK, width=1)
    # FPGA side peripherals
    for i, t in enumerate(["SDRAM 64 MB", "4 KEY, 10 SW", "10 LEDR, 6 HEX", "2 × GPIO (40 pins)",
                           "VGA, audio, ADC, PS/2, IR"]):
        y = 45 + 34 * i
        s.rect(670, y, 170, 26, fill=FPGA_FILL, stroke=FPGA_INK, rx=4, width=1.2)
        s.text(755, y + 18, t, anchor="middle", size=12, color=FPGA_INK)
        s.line(668, y + 13, 597, 130, color=FPGA_INK, width=1)
    # legend
    s.rect(220, 280, 14, 14, fill=HPS_FILL, stroke=HPS_INK, width=1.2)
    s.text(240, 292, "processor side (used next year)", size=12, color=HPS_INK)
    s.rect(470, 280, 14, 14, fill=FPGA_FILL, stroke=FPGA_INK, width=1.2)
    s.text(490, 292, "FPGA side (this module)", size=12, color=FPGA_INK)
    s.save(P("soc-structure.svg"), pad_l=10, pad_r=40)


# ---------------------------------------------------------------- push button in pull-up
def button_pullup():
    s = Svg(560, 250)
    # VCC
    s.text(100, 22, "3.3 V", anchor="middle", bold=True)
    s.line(80, 30, 120, 30, width=2)
    s.line(100, 30, 100, 55)
    # resistor (zigzag)
    pts = [(100, 55)]
    for i in range(6):
        pts.append((100 + (10 if i % 2 == 0 else -10), 60 + 7 * i))
    pts.append((100, 103))
    s.wire(*pts)
    s.text(120, 82, "R (pull-up)", size=12, color=GREY)
    s.line(100, 103, 100, 125)
    s.dot(100, 125)
    # to debouncer + FPGA
    s.line(100, 125, 250, 125)
    s.rect(250, 100, 110, 50, fill="#fff3c4", stroke="#b8860b", rx=6)
    s.text(305, 122, "debounce", anchor="middle", size=12, color="#7a5a00", bold=True)
    s.text(305, 138, "circuit", anchor="middle", size=12, color="#7a5a00", bold=True)
    s.line(360, 125, 430, 125, arrow=True)
    s.rect(430, 95, 90, 60, fill=FPGA_FILL, stroke=FPGA_INK, rx=6)
    s.text(475, 122, "FPGA", anchor="middle", bold=True, color=FPGA_INK)
    s.text(475, 140, "KEY(i)", anchor="middle", size=12, color=FPGA_INK)
    # button to GND: two contacts, the lever is open (button released)
    s.line(100, 125, 100, 155)
    s.dot(100, 155, r=3)
    s.dot(100, 190, r=3)
    s.line(100, 190, 122, 160, width=2)          # open lever
    s.line(114, 146, 134, 146, width=2)          # push cap
    s.line(124, 146, 124, 162, width=1.4, dash="3 2")
    s.text(142, 175, "push button", size=12, color=GREY)
    s.line(100, 190, 100, 205)
    for i, w in enumerate((22, 14, 6)):
        s.line(100 - w / 2, 205 + 5 * i, 100 + w / 2, 205 + 5 * i, width=2)
    s.text(100, 240, "GND", anchor="middle", bold=True)
    # truth
    s.text(250, 195, "released → resistor pulls the line to 3.3 V → '1'", size=12, color=BLUE)
    s.text(250, 215, "pressed  → line connected to GND → '0'", size=12, color=RED)
    s.save(P("button-pullup.svg"), pad_l=10, pad_r=30)


# ---------------------------------------------------------------- 7-segment display
SEGS = {  # name: (x, y, horizontal?)
    "a": (0, 0, True), "b": (1, 0, False), "c": (1, 1, False), "d": (0, 2, True),
    "e": (0, 1, False), "f": (0, 0, False), "g": (0, 1, True),
}


def digit(s, x0, y0, lit, L=60, T=12, labels=True):
    for name, (cx, cy, horiz) in SEGS.items():
        on = name in lit
        fill = RED if on else "#eee"
        stroke = "#8b1a1a" if on else "#bbb"
        if horiz:
            x, y = x0 + cx * L + 6, y0 + cy * L - T / 2
            pts = f"{x},{y+T/2} {x+T/2},{y} {x+L-12-T/2},{y} {x+L-12},{y+T/2} {x+L-12-T/2},{y+T} {x+T/2},{y+T}"
            lx, ly = x + (L - 12) / 2, y - 6
        else:
            x, y = x0 + cx * L - T / 2, y0 + cy * L + 6
            pts = f"{x+T/2},{y} {x+T},{y+T/2} {x+T},{y+L-12-T/2} {x+T/2},{y+L-12} {x},{y+L-12-T/2} {x},{y+T/2}"
            lx, ly = (x - 12 if cx == 0 else x + T + 12), y + (L - 12) / 2 + 5
        s.raw(f'<polygon points="{pts}" fill="{fill}" stroke="{stroke}" stroke-width="1.2"/>')
        if labels:
            idx = "abcdefg".index(name)
            anchor = "middle" if horiz else ("end" if cx == 0 else "start")
            if horiz and name == "g":
                ly = y + T + 16
            if horiz and name == "d":
                ly = y + T + 16
            s.text(lx, ly, f"{name} = [{idx}]", size=11, anchor=anchor, color=INK, bold=True)


def seg7():
    s = Svg(620, 230)
    s.text(110, 18, "Segment names and HEXn bits", anchor="middle", bold=True)
    digit(s, 80, 50, lit="", labels=True)
    s.text(350, 18, "Digit 2", anchor="middle", bold=True)
    digit(s, 320, 50, lit="abdeg", labels=False)
    s.text(350, 200, 'HEX0 <= "0100100"', anchor="middle", size=12, color=BLUE, bold=True)
    s.text(350, 218, "g f e d c b a", anchor="middle", size=11, color=GREY)
    s.text(530, 18, "Digit A", anchor="middle", bold=True)
    digit(s, 500, 50, lit="abcefg", labels=False)
    s.text(530, 200, 'HEX0 <= "0001000"', anchor="middle", size=12, color=BLUE, bold=True)
    s.text(530, 218, "'0' = segment ON", anchor="middle", size=11, color=RED)
    s.save(P("seg7.svg"), pad_l=30, pad_r=50)


# ---------------------------------------------------------------- serial vs parallel
def serial_parallel():
    s = Svg(760, 230)
    s.text(170, 18, "Serial: 1 wire, bit after bit", anchor="middle", bold=True)
    s.box(20, 85, 90, 50, "Sender", fill=HPS_FILL, stroke=HPS_INK)
    s.box(230, 85, 90, 50, "Receiver", fill=FPGA_FILL, stroke=FPGA_INK)
    s.line(110, 110, 228, 110, arrow=True)
    s.text(170, 100, "1 0 1 1 0 0 0 1", anchor="middle", size=12, color=BLUE, bold=True)
    s.text(170, 165, "8 bits = 8 bit times", anchor="middle", size=12, color=GREY)
    s.text(570, 18, "Parallel: 8 wires, 8 bits at once", anchor="middle", bold=True)
    s.box(420, 30, 90, 190, "Sender", fill=HPS_FILL, stroke=HPS_INK)
    s.box(630, 30, 90, 190, "Receiver", fill=FPGA_FILL, stroke=FPGA_INK)
    for i, b in enumerate("10110001"):
        y = 45 + 22 * i
        s.line(510, y, 628, y, arrow=True)
        s.text(570, y - 4, b, anchor="middle", size=11, color=BLUE, bold=True)
        s.text(515, y - 4, f"D{7-i}", size=10, color=GREY)
    s.save(P("serial-parallel.svg"), pad_l=10, pad_r=20)


# ---------------------------------------------------------------- UART wiring
def uart_wiring():
    s = Svg(800, 250)
    s.box(10, 70, 110, 100, "PC", fill="#eee", stroke=INK)
    s.text(65, 150, "terminal", anchor="middle", size=11, color=GREY)
    s.line(120, 120, 200, 120, width=3)
    s.text(160, 110, "USB", anchor="middle", size=12, bold=True)
    pins = s.box(200, 40, 170, 160, "USB-serial", fill="#fff3c4", stroke="#b8860b",
                 pins_r=("TXD", "RXD", "VCC", "GND"), title_pos="above")
    s.text(260, 130, "converter", anchor="middle", size=11, color="#7a5a00")
    fp = s.box(560, 40, 200, 160, "FPGA (DE1-SoC)", fill=FPGA_FILL, stroke=FPGA_INK,
               pins_l=("UART_RXD (GPIO_0[0])", "UART_TXD (GPIO_0[1])", "(not connected)", "GND"),
               title_pos="above")
    tx, rx, vcc, gnd = pins["TXD"], pins["RXD"], pins["VCC"], pins["GND"]
    frx, ftx, fnc, fgnd = (fp["UART_RXD (GPIO_0[0])"], fp["UART_TXD (GPIO_0[1])"],
                           fp["(not connected)"], fp["GND"])
    # crossed data lines
    s.wire(tx, (450, tx[1]), (480, frx[1]), frx, color=GREEN, width=2.2, arrow=True)
    s.wire(ftx, (480, ftx[1]), (450, rx[1]), rx, color="#d4a000", width=2.2, arrow=True)
    s.line(gnd[0], gnd[1], fgnd[0], fgnd[1], width=2.2)
    s.line(vcc[0], vcc[1], 420, vcc[1], color=RED, width=2.2, dash="5 4")
    s.text(430, vcc[1] + 4, "✗", color=RED, bold=True)
    s.text(465, 235, "TX of one side → RX of the other side. GND always shared.", anchor="middle",
           size=12, color=GREY, italic=True)
    s.save(P("uart-wiring.svg"), pad_l=10, pad_r=20)


# ---------------------------------------------------------------- UART frame
FRAME = [("idle", "1"), ("start", "0"), ("D0", "1"), ("D1", "1"), ("D2", "0"), ("D3", "1"),
         ("D4", "0"), ("D5", "0"), ("D6", "1"), ("D7", "0"), ("stop", "1"), ("idle", "1")]


def frame_wave(s, x0, y0, bw, hi_y, lo_y, color=GREEN):
    pts = []
    for i, (_, v) in enumerate(FRAME):
        y = hi_y if v == "1" else lo_y
        pts += [(x0 + i * bw, y), (x0 + (i + 1) * bw, y)]
    s.wire(*pts, color=color, width=2.2)


def uart_frame():
    bw = 58
    x0 = 70
    s = Svg(x0 + 12 * bw + 20, 250)
    s.text(x0 - 10, 85, "Tx", anchor="end", bold=True)
    # slot backgrounds
    for i, (name, v) in enumerate(FRAME):
        x = x0 + i * bw
        fill = {"start": "#fde0dc", "stop": "#dcefdc", "idle": "#f4f4f4"}.get(name, "#e8f0ff")
        s.rect(x, 50, bw, 60, fill=fill, stroke="#ccc", width=0.8)
        s.text(x + bw / 2, 132, name, anchor="middle", size=12, bold=True,
               color=RED if name == "start" else (GREEN if name == "stop" else INK))
        s.text(x + bw / 2, 44, v, anchor="middle", size=13, color=BLUE, bold=True)
    frame_wave(s, x0, 50, bw, 58, 102)
    # brackets
    def bracket(xa, xb, y, label, color=INK):
        s.line(xa, y, xb, y, color=color, width=1.2)
        s.line(xa, y - 5, xa, y + 5, color=color, width=1.2)
        s.line(xb, y - 5, xb, y + 5, color=color, width=1.2)
        s.text((xa + xb) / 2, y + 18, label, anchor="middle", size=12, color=color, bold=True)
    bracket(x0 + 2 * bw, x0 + 10 * bw, 150, "8 data bits, LSB first: 0x4B = 0100 1011 is sent 1 1 0 1 0 0 1 0",
            color=BLUE)
    bracket(x0 + bw, x0 + 11 * bw, 195, "one frame = 10 bits (8N1)")
    s.line(x0 + bw, 16, x0 + 2 * bw, 16, color=ORANGE, width=1.2)
    s.line(x0 + bw, 11, x0 + bw, 21, color=ORANGE, width=1.2)
    s.line(x0 + 2 * bw, 11, x0 + 2 * bw, 21, color=ORANGE, width=1.2)
    s.text(x0 + 2 * bw + 8, 21, "1 bit = 1 / baud = 8.68 µs at 115200 baud = 434 cycles of 50 MHz",
           size=12, color=ORANGE, bold=True)
    s.save(P("uart-frame.svg"), pad_l=10, pad_r=20, pad_v=14)


# ---------------------------------------------------------------- RX sampling
def uart_rx_sampling():
    bw = 58
    x0 = 70
    s = Svg(x0 + 12 * bw + 20, 250)
    s.text(x0 - 10, 85, "Rx", anchor="end", bold=True)
    for i, (name, v) in enumerate(FRAME):
        x = x0 + i * bw
        s.line(x, 50, x, 110, color="#ddd", width=0.8)
        s.text(x + bw / 2, 44, name, anchor="middle", size=11, color=GREY)
    frame_wave(s, x0, 50, bw, 58, 102)
    # falling edge detection
    xs = x0 + bw
    s.line(xs, 150, xs, 112, color=RED, width=1.6, arrow=True)
    s.text(xs, 168, "1. '0' detected", anchor="middle", size=12, color=RED, bold=True)
    # half bit
    s.line(xs, 125, xs + bw / 2, 125, color=ORANGE, width=1.4, arrow=True)
    s.text(xs + bw / 4, 140, "½", anchor="middle", size=12, color=ORANGE, bold=True)
    # samples
    for i in range(1, 11):
        x = x0 + i * bw + bw / 2
        s.raw(f'<circle cx="{x}" cy="{58 if FRAME[i][1] == "1" else 102}" r="5" fill="{BLUE}"/>')
        s.line(x, 112, x, 108, color=BLUE)
        if i >= 2:
            s.line(x - bw, 125, x - 2, 125, color=BLUE, width=1, arrow=True)
    s.text(x0 + 6 * bw, 145, "3. then one sample every bit time, in the MIDDLE of each bit", anchor="middle",
           size=12, color=BLUE, bold=True)
    s.text(x0 + 1.5 * bw, 200, "2. wait half a bit: middle of the start bit (check it is still '0')",
           size=12, color=ORANGE, bold=True)
    s.text(x0 + 1.5 * bw, 222, "Sampling in the middle leaves ± ½ bit of margin for the clock difference "
           "between sender and receiver.", size=12, color=GREY, italic=True)
    s.save(P("uart-rx-sampling.svg"), pad_l=10, pad_r=20, pad_v=14)


# ---------------------------------------------------------------- TX datapath
def uart_tx_arch():
    s = Svg(720, 250)
    s.text(20, 75, "Start", anchor="end", bold=True, color=BLUE)
    s.text(20, 195, "Data(7:0)", anchor="end", bold=True, color=BLUE)
    cnt = s.box(260, 20, 170, 60, "bit counter TickCnt", fill="#ffe1c4", stroke=ORANGE, size=12)
    s.text(345, 72, "0 … 433, then restarts", anchor="middle", size=11, color=ORANGE)
    s.box(60, 40, 150, 90, "FSM", fill="#e8f0ff", stroke=BLUE, size=14)
    s.text(135, 108, "Idle, StartBit,", anchor="middle", size=11, color=BLUE)
    s.text(135, 122, "DataBits, StopBit", anchor="middle", size=11, color=BLUE)
    s.line(25, 70, 58, 70, arrow=True)
    s.wire((345, 80), (345, 100), (212, 100), arrow=True)
    s.text(280, 115, "end of bit", anchor="middle", size=11, color=ORANGE)
    s.box(260, 160, 170, 60, "shift register Shreg", fill="#ffe1c4", stroke=ORANGE, size=12)
    s.text(345, 212, "load, then shift right", anchor="middle", size=11, color=ORANGE)
    s.line(25, 190, 258, 190, arrow=True)
    s.wire((210, 120), (240, 120), (240, 170), (258, 170), color=GREY, arrow=True)
    s.text(232, 150, "load / shift", anchor="end", size=11, color=GREY)
    s.mux(500, 120, n=3, labels=("'1'", "'0'", "Shreg(0)"))
    s.text(519, 200, "Tx register", anchor="middle", size=12, color=GREY, bold=True)
    s.wire((430, 190), (470, 190), (470, 152), (500, 152), arrow=True)
    s.wire((135, 40), (135, 6), (519, 6), (519, 70), color=GREY, arrow=True)
    s.text(445, 0, "which value to send", size=11, color=GREY)
    s.line(538, 120, 610, 120, arrow=True, width=2)
    s.text(618, 125, "Tx", bold=True, color=BLUE)
    s.text(490, 245, "Tx comes from a flip-flop: no glitch can ever reach the line.", anchor="middle",
           size=12, color=GREY, italic=True)
    s.save(P("uart-tx-arch.svg"), pad_l=80, pad_r=30)


if __name__ == "__main__":
    soc_structure()
    button_pullup()
    seg7()
    serial_parallel()
    uart_wiring()
    uart_frame()
    uart_rx_sampling()
    uart_tx_arch()
    print("chapter 5 diagrams written to", os.path.abspath(OUT))
