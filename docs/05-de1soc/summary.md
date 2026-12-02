# ★ Chapter 5 summary

## The board

| Item | Remember |
|---|---|
| SoC | **HPS** (ARM Cortex-A9 dual core, 800 MHz, software) + **FPGA** (32 000 ALM, 128 000 FF) on one chip. This module uses only the FPGA |
| `CLOCK_50` | 50 MHz = 20 ns, pin AF14 |
| `KEY(3:0)` | pull-up, **'0' when pressed**, debounced on the board → `Reset <= not KEY(0);` |
| `SW(9:0)` | **not debounced** |
| `LEDR(9:0)` | '1' = on |
| `HEX0`…`HEX5` | 7 bits `"gfedcba"`, **'0' = segment on** |
| `GPIO_0`, `GPIO_1` | 2 × 40 pins: 36 I/O, 5 V (pin 11), 3.3 V (pin 29), GND (pins 12, 30). **3.3 V logic only** |
| Pins | assigned in the Pin Planner / `.qsf` (`code/ch5/de1soc_pins.tcl`), clock declared in an `.sdc` |

## Serial communication

- **Serial** beats parallel: higher frequencies (no skew between wires, better noise immunity) and lower cost (fewer pins).
- Interfaces: SPI, I2C, FireWire, USB, RS-232.
- **UART** = Universal **Asynchronous** Receiver Transmitter: parallel ⇄ serial, lines **TX** and **RX**, no shared clock.
- PC ⇄ FPGA through a **USB-serial converter** on GPIO pins: **TX → RX, RX ← TX, common GND**.

## The frame (8N1)

```text
 idle | start | D0 D1 D2 D3 D4 D5 D6 D7 | (parity) | stop | idle
  1   |   0   |      LSB first          | optional |  1   |  1
```

- Start bit **always 0**, stop bit(s) **1** (1 or 2), 7/8/9 data bits, **LSB first**.
- **Baud rate** = bits per second. 115200 baud → **8.68 µs per bit** → **434 cycles** of 50 MHz.
- **Reception**: wait for '0', wait **½ bit**, then sample every bit time, **in the middle** of each bit.
- **Parity**: even = total number of 1s (data + parity) even; parity bit = XOR of the data bits.

## The VHDL templates

| Part | Built with |
|---|---|
| Bit timing | counter `0 … CLK_FREQ/BAUD − 1` (generics) |
| TX | FSM `Idle → StartBit → DataBits → StopBit`, shift register shifting **right**, `Tx <= Shreg(0)`, `Tx` registered |
| RX | **2-FF synchronizer**, same FSM, first wait = **half** a bit, `Shreg <= Rx_sync & Shreg(7 downto 1)`, `Valid` = one-cycle pulse |
| Echo | `Start => RxValid`, `Data => RxData` |

```vhdl
-- synchronizer: for EVERY asynchronous input (Rx, buttons, switches, sensors)
Rx_meta <= Rx;
Rx_sync <= Rx_meta;     -- only Rx_sync is used
```

## Classic mistakes

| Mistake | Effect |
|---|---|
| `Reset <= KEY(0);` | design always in reset (buttons are active low) |
| 7-seg patterns written active high | the display shows the "negative" of the digit |
| TX wired to TX | nothing received |
| MSB sent first | wrong characters |
| Sampling at the beginning of each bit | random errors (no margin) |
| Rx used without synchronizer | rare, random failures (metastability) |
| Combinational `Tx` | glitches read as start bits |
| Testbench that sends then listens | misses the echo, which starts during the stop bit |
