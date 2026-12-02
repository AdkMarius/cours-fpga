# 5.1 The DE1-SoC board

*La carte DE1-SoC*

## What is a SoC?

A **SoC** (*System on Chip*, *système sur puce*) is a **complete system on one single chip**. The DE1-SoC board is built around a **Cyclone V SoC**, which contains two very different parts:

![SoC structure](../assets/ch5/soc-structure.svg)

| Part | What it is | Key figures |
|---|---|---|
| **HPS** (*Hard Processor System*) | a real processor, running software (C, Linux…) | ARM **Cortex-A9 dual core**, up to **800 MHz** |
| **FPGA** | programmable logic, configured by your VHDL | **32 000 ALM** (logic blocks), **128 000 flip-flops**, up to **≈ 550 KB** of internal memory |

Each part also has its own external memory: **1 GB of DDR3** for the processor and **64 MB of SDRAM** for the FPGA. Both parts are linked by internal **bridges**, so they can exchange data.

### Why put a processor next to an FPGA?

- The FPGA is excellent at running **many small tasks in parallel** on data streams (filtering, counting, protocols…).
- An application with a **large control part** (menus, decisions, file handling…) would **use up a huge amount of hardware** if it were built in logic. That part is **more efficient in software**, on a processor.
- Having both on the same chip covers **many more applications**: the processor runs the complex control, and the FPGA runs the fast parallel parts. This is **hardware/software co-design** (*co-design matériel/logiciel*).

> [!NOTE]
> In this module we work **only on the FPGA part**: the whole application is built in hardware, in VHDL. The processor side and hardware/software co-design come the following year.

---

## The board's inputs and outputs

The DE1-SoC carries many peripherals. The ones wired **directly to the FPGA** and used in this module are:

| Peripheral | Number | Name in VHDL / pin table | Logic level |
|---|:-:|---|---|
| 50 MHz clock | 1 (+3 others) | `CLOCK_50` | – |
| Push buttons (*boutons poussoirs*) | **4** | `KEY(3 downto 0)` | **'0' when pressed** |
| Slide switches (*interrupteurs à glissière*) | **10** | `SW(9 downto 0)` | '1' = up |
| Red LEDs | **10** | `LEDR(9 downto 0)` | '1' = on |
| 7-segment displays (*afficheurs 7 segments*) | **6** | `HEX0` … `HEX5`, 7 bits each | **'0' = segment on** |
| GPIO headers | **2** × 40 pins | `GPIO_0(35 downto 0)`, `GPIO_1(35 downto 0)` | 3.3 V |

Other peripherals also connected to the FPGA: an **audio CODEC** (line-in, line-out, microphone-in jacks), a **VGA output**, a **TV decoder** (NTSC/PAL/SECAM), a **PS/2** connector (mouse, keyboard), an **infrared** receiver and transmitter, an **analog-to-digital converter** (ADC) and an **SPI** interface (*Serial Peripheral Interface*).

### Push buttons: `KEY`

![Button in pull-up](../assets/ch5/button-pullup.svg)

- The 4 buttons are wired in **pull-up** (*câblés en pull-up*): a resistor pulls the line to 3.3 V, and pressing the button connects it to ground. So the signal is **'1' when the button is released** and **'0' when it is pressed**. They are **active low**.
- Each button has a **hardware debouncing circuit** (*circuit anti-rebond*): no bounce problem, you can use them directly (after synchronization, see below).
- Typical use: a **reset**, a "next" or "start" command…

```vhdl
Reset <= not KEY(0);     -- pressed ('0') -> Reset = '1'
```

> [!WARNING]
> Forgetting that the buttons are active low is the classic first-session bug: the design stays **in reset all the time**, because `Reset <= KEY(0)` is '1' as long as nobody presses the button.

### Slide switches: `SW`

- **10 switches**, typically used to **choose a mode** among several, or to enter a binary value.
- ⚠️ **No debouncing circuit** on the switches. If you count or detect edges on a switch, add a **debouncer** ([4.3 c](../04-advanced/sync-design-rules.md#c-bouncing-inputs-the-debouncer)).

### Red LEDs: `LEDR`

**10 red LEDs**, active high (`'1'` = on). Used to **show outputs**: a binary value, a state, a "busy" flag…

### 7-segment displays: `HEX0` … `HEX5`

**6 displays**, used to show results in decimal or hexadecimal. Each display is driven by **7 bits**, one per segment, and the segments are **active low** (`'0'` = segment lit):

![7-segment display](../assets/ch5/seg7.svg)

Bit `HEXn(0)` drives segment **a**, `HEXn(1)` drives **b**, … `HEXn(6)` drives **g**. A vector written `"gfedcba"` is therefore read from left (g) to right (a).

**The decoder** (*décodeur 7 segments*) is a purely combinational `with … select` (concurrent statement, [2.3](../02-vhdl-basics/concurrent.md)):

```vhdl
entity seg7 is
  port (Digit : in  std_logic_vector(3 downto 0);
        Seg   : out std_logic_vector(6 downto 0));   -- to HEXn
end entity;

architecture RTL of seg7 is
begin
  with Digit select
    Seg <= "1000000" when "0000",   -- 0 : a b c d e f
           "1111001" when "0001",   -- 1 : b c
           "0100100" when "0010",   -- 2 : a b d e g
           "0110000" when "0011",   -- 3 : a b c d g
           "0011001" when "0100",   -- 4 : b c f g
           "0010010" when "0101",   -- 5 : a c d f g
           "0000010" when "0110",   -- 6 : a c d e f g
           "1111000" when "0111",   -- 7 : a b c
           "0000000" when "1000",   -- 8 : all
           "0010000" when "1001",   -- 9 : a b c d f g
           "0001000" when "1010",   -- A : a b c e f g
           "0000011" when "1011",   -- b : c d e f g
           "1000110" when "1100",   -- C : a d e f
           "0100001" when "1101",   -- d : b c d e g
           "0000110" when "1110",   -- E : a d e f g
           "0001110" when "1111",   -- F : a e f g
           "1111111" when others;   -- all off
end architecture;
```

What it becomes: 7 functions of 4 inputs, so **7 LUTs** (one 4-input function each, chapter 1). To show a two-digit number, use one decoder per display. For a decimal value, first split it into **BCD** digits ([0.2](../00-digital-logic/numbers-codes.md)).

### GPIO headers: `GPIO_0`, `GPIO_1`

**GPIO** = *General-Purpose Input/Output*: pins whose role you choose in VHDL (input, output, or both with a tri-state buffer, [3.2](../03-types/std-logic.md#the-tri-state-buffer)). The board has **two 40-pin headers**, GPIO 0 and GPIO 1. On each one:

| Header pins | Use |
|---|---|
| 1–10, 13–28, 31–40 | **36 digital I/O**: `GPIO_x[0]` (pin 1) … `GPIO_x[35]` (pin 40) |
| 11 | **VCC 5 V** (power output) |
| 29 | **VCC 3.3 V** (power output) |
| 12 and 30 | **GND** |

Odd pins are on one row, even pins on the other: pin 1 = `GPIO_0[0]`, pin 2 = `GPIO_0[1]`, pin 3 = `GPIO_0[2]`, and so on.

They are used to connect **sensors and actuators** (*capteurs et actionneurs*), and the **USB-serial converter** of the UART (next page).

> [!CAUTION]
> The FPGA pins work in **3.3 V**. Never apply 5 V to a GPIO input (a 5 V sensor needs a level shifter or a voltage divider), and never connect the 5 V or 3.3 V power pins to each other or to GND.

---

## From VHDL ports to physical pins

Your top-level entity has ports (`SW`, `LEDR`…), but Quartus doesn't know which **physical pin** of the chip each port corresponds to. You give it this information with **pin assignments** (*affectation des broches*), in the **Pin Planner** or directly in the project's `.qsf` file:

```tcl
set_location_assignment PIN_AF14 -to CLOCK_50
set_location_assignment PIN_AA14 -to KEY[0]
set_location_assignment PIN_AB12 -to SW[0]
set_location_assignment PIN_V16  -to LEDR[0]
set_location_assignment PIN_AE26 -to HEX0[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to SW[*]
```

Main pins of the board (chip **5CSEMA5F31C6**):

| Signal | Pins |
|---|---|
| `CLOCK_50` | AF14 |
| `KEY[0..3]` | AA14, AA15, W15, Y16 |
| `SW[0..9]` | AB12, AC12, AF9, AF10, AD11, AD12, AE11, AC9, AD10, AE12 |
| `LEDR[0..9]` | V16, W16, V17, V18, W17, W19, Y19, W20, W21, Y21 |
| `HEX0[0..6]` | AE26, AE27, AE28, AG27, AF28, AG28, AH28 |
| `HEX1[0..6]` | AJ29, AH29, AH30, AG30, AF29, AF30, AD27 |
| `GPIO_0[0..3]` | AC18, Y17, AD17, Y18 |

The complete list (all 6 displays, and the UART on GPIO_0) is in **`code/ch5/de1soc_pins.tcl`**. Copy its lines into your `.qsf`, or run it from Quartus with *Tools ▸ Tcl Scripts*.

> [!TIP]
> **Name your top-level ports exactly like the board's pin table** (`CLOCK_50`, `KEY`, `SW`, `LEDR`, `HEX0`…). The assignment file can then be reused as is, for every project.

Also give Quartus the clock frequency in an `.sdc` file, so the timing analysis checks your design against 50 MHz ([4.3, rule 7](../04-advanced/sync-design-rules.md#rule-7-keep-combinational-paths-short)):

```tcl
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_clock_uncertainty
```

---

## A first complete design for the board

`code/ch5/01-board-io/board_demo.vhd` uses everything above:

- `LEDR <= SW;` the LEDs copy the switches (pure wiring),
- `HEX0` shows `SW(3 downto 0)` in hexadecimal,
- `HEX1` counts the presses on `KEY(0)`,
- `KEY(1)` is the reset.

```vhdl
architecture RTL of board_demo is
  signal Reset              : std_logic;
  signal Key_meta, Key_sync : std_logic;    -- 2-flip-flop synchronizer
  signal Key_prev           : std_logic;    -- for the edge detector
  signal Count              : unsigned(3 downto 0);
begin
  Reset <= not KEY(1);                      -- active-low button
  LEDR  <= SW;

  process (CLOCK_50, Reset)
  begin
    if Reset = '1' then
      Key_meta <= '1';  Key_sync <= '1';  Key_prev <= '1';
      Count    <= (others => '0');
    elsif rising_edge(CLOCK_50) then
      Key_meta <= KEY(0);                   -- synchronize the button
      Key_sync <= Key_meta;
      Key_prev <= Key_sync;
      if Key_prev = '1' and Key_sync = '0' then   -- falling edge = press
        Count <= Count + 1;
      end if;
    end if;
  end process;

  D0 : entity work.seg7 port map (Digit => SW(3 downto 0),          Seg => HEX0);
  D1 : entity work.seg7 port map (Digit => std_logic_vector(Count), Seg => HEX1);
end architecture;
```

Why so many flip-flops for one button?

1. **`Key_meta`, `Key_sync`**: the button is not synchronized with the clock. These two flip-flops are a **synchronizer** (explained in [5.3](uart-vhdl.md#why-two-flip-flops-on-rx-metastability)).
2. **`Key_prev`**: the value one cycle earlier, for the **edge detector** of [4.3 b](../04-advanced/sync-design-rules.md#b-detecting-an-edge-on-an-input-that-is-not-the-clock). Here we detect the **falling** edge, because the button is active low. Without it, `Count` would increase 50 million times per second while the button is held.

▶ Runnable: `code/ch5/01-board-io/` checks all 16 patterns of the decoder, `LEDR = SW`, and 3 key presses.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Nobody touches KEY(2). What value does the FPGA read?</b></summary>

'1'. The buttons are in pull-up: released = '1', pressed = '0'.

</details>

<details markdown>
<summary><b>2. Which segments are lit by HEX0 = "1111001"?</b></summary>

Bits 6 down to 0 are g f e d c b a. The '0's are at positions 1 and 2, so segments **b** and **c** are lit: the digit **1**.

</details>

<details markdown>
<summary><b>3. You count the changes of SW(0) and the count jumps by 3 or 4 at a time. Why?</b></summary>

The switches have **no debouncing circuit**: each change of position bounces, and every bounce is counted. Add a debouncer before the edge detector.

</details>

<details markdown>
<summary><b>4. Why is the UART link to a PC not made through the board's "UART-to-USB" connector in this module?</b></summary>

That connector is wired to the **processor (HPS)**, not to the FPGA. It is only usable when the processor runs. Here we implement the UART **in hardware** and wire an external USB-serial converter to GPIO pins.

</details>
