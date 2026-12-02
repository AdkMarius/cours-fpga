# 5.3 A UART in VHDL

*Implémenter une UART en VHDL*

This page builds, step by step, a complete UART with the tools of the previous chapters: a **counter** to measure the bit time, a **shift register** for parallel ⇄ serial conversion, and an **FSM** with synchronised outputs ([4.2](../04-advanced/fsm.md)) to sequence the frame.

Format: **115200 baud, 8 data bits, no parity, 1 stop bit (8N1)**, with the 50 MHz clock of the board.

```mermaid
flowchart LR
    PC["PC<br/>(terminal)"] -- "USB" --> CONV["USB-serial<br/>converter"]
    CONV -- "TX → UART_RXD" --> RX["uart_rx"]
    RX -- "Data, Valid" --> TX["uart_tx"]
    TX -- "UART_TXD → RX" --> CONV
    RX -- "Data" --> DISP["LEDR, HEX1 HEX0"]
    style RX fill:#e3f1dc,color:#000,stroke:#2e7d32
    style TX fill:#e3f1dc,color:#000,stroke:#2e7d32
    style DISP fill:#e3f1dc,color:#000,stroke:#2e7d32
```

The final design, `uart_echo`, **sends back** (echo) every character typed in the PC's terminal, and shows its code on the LEDs and on two 7-segment displays.

---

## Timing: counting cycles instead of seconds

The FPGA only knows its clock. One bit lasts:

```vhdl
constant BIT_TICKS : positive := CLK_FREQ / BAUD;   -- 50_000_000 / 115_200 = 434
```

A counter `TickCnt` goes from 0 to `BIT_TICKS - 1` and restarts: each time it reaches 433, one bit time has passed. `CLK_FREQ` and `BAUD` are **generics** ([4.1](../04-advanced/generics-generate.md)), so the same code works at 9600 baud or with another clock just by changing the instantiation.

> [!TIP]
> In a testbench you can instantiate the UART with small generics (for example `CLK_FREQ => 100, BAUD => 10`, so 10 cycles per bit) to simulate faster. The testbench below keeps the real values to show real timings: one byte takes 87 µs, which is still fast to simulate.

---

## The transmitter `uart_tx`

### Interface

| Port | Dir. | Role |
|---|:-:|---|
| `Clk`, `Reset` | in | 50 MHz clock, asynchronous reset (active high) |
| `Start` | in | `'1'` during **one clock cycle**: "send `Data`" |
| `Data(7:0)` | in | the byte to send, read when `Start = '1'` |
| `Tx` | out | the serial line (idle = `'1'`) |
| `Busy` | out | `'1'` while a frame is being sent: don't start another one |

### Structure

![UART TX architecture](../assets/ch5/uart-tx-arch.svg)

### The FSM

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Idle: Start = 0 / Tx = 1
    Idle --> StartBit: Start = 1 / load Shreg, Tx = 0
    StartBit --> DataBits: 434 cycles / Tx = D0
    DataBits --> DataBits: 434 cycles, BitIdx < 7 / Tx = next bit
    DataBits --> StopBit: 434 cycles, BitIdx = 7 / Tx = 1
    StopBit --> Idle: 434 cycles / Busy = 0
```

### Code

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity uart_tx is
  generic (CLK_FREQ : positive := 50_000_000;   -- Hz
           BAUD     : positive := 115_200);     -- bits per second
  port (Clk, Reset : in  std_logic;
        Start      : in  std_logic;             -- '1' for one cycle: send Data
        Data       : in  std_logic_vector(7 downto 0);
        Tx         : out std_logic;             -- serial line, idle = '1'
        Busy       : out std_logic);
end entity;

architecture RTL of uart_tx is
  constant BIT_TICKS : positive := CLK_FREQ / BAUD;
  type StateType is (Idle, StartBit, DataBits, StopBit);
  signal State   : StateType;
  signal TickCnt : integer range 0 to BIT_TICKS - 1;   -- cycles inside one bit
  signal BitIdx  : integer range 0 to 7;               -- which data bit is on the line
  signal Shreg   : std_logic_vector(7 downto 0);       -- parallel -> serial
begin
  process (Clk, Reset)
  begin
    if Reset = '1' then
      State <= Idle;  Tx <= '1';  Busy <= '0';
      TickCnt <= 0;   BitIdx <= 0;  Shreg <= (others => '0');
    elsif rising_edge(Clk) then
      case State is
        when Idle =>
          Tx   <= '1';
          Busy <= '0';
          if Start = '1' then
            Shreg   <= Data;                     -- load the byte (parallel)
            Tx      <= '0';                      -- start bit
            Busy    <= '1';
            TickCnt <= 0;
            State   <= StartBit;
          end if;

        when StartBit =>
          if TickCnt = BIT_TICKS - 1 then        -- end of the start bit
            TickCnt <= 0;
            Tx      <= Shreg(0);                 -- first data bit = LSB
            Shreg   <= '1' & Shreg(7 downto 1);  -- shift right
            BitIdx  <= 0;
            State   <= DataBits;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when DataBits =>
          if TickCnt = BIT_TICKS - 1 then
            TickCnt <= 0;
            if BitIdx = 7 then
              Tx    <= '1';                      -- stop bit
              State <= StopBit;
            else
              Tx     <= Shreg(0);                -- next bit
              Shreg  <= '1' & Shreg(7 downto 1);
              BitIdx <= BitIdx + 1;
            end if;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when StopBit =>
          if TickCnt = BIT_TICKS - 1 then        -- end of the stop bit
            TickCnt <= 0;
            Busy    <= '0';
            State   <= Idle;
          else
            TickCnt <= TickCnt + 1;
          end if;
      end case;
    end if;
  end process;
end architecture;
```

How it works:

- **LSB first, with a right shift.** `Tx` always takes `Shreg(0)`, then `Shreg` shifts one position to the right: the next bit arrives in position 0. After 8 shifts, all bits have been sent, from D0 to D7.
- **`Tx` is assigned inside the clocked process**, so it comes out of a **flip-flop**. A glitch on the line would be read as a start bit by the receiver: with a registered output this can't happen (the "synchronised outputs" of [4.2](../04-advanced/fsm.md#the-solution-synchronised-outputs)).
- **Number of flip-flops** ([4.3, rule 3](../04-advanced/sync-design-rules.md#rule-3-optimise-the-use-of-flip-flops)): `TickCnt` (0..433) needs 9 bits, `BitIdx` 3, `Shreg` 8, `Tx` and `Busy` 1 each, plus the state (2 bits in binary).

---

## The receiver `uart_rx`

### Interface

| Port | Dir. | Role |
|---|:-:|---|
| `Rx` | in | the serial line coming from the PC |
| `Data(7:0)` | out | the last byte received |
| `Valid` | out | `'1'` during **one cycle** when a new byte is in `Data` |

### The FSM

The receiver applies the method of [5.2](serial.md#reception): wait for the '0', wait **half** a bit, then sample every bit time.

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> StartBit: Rx = 0
    StartBit --> Idle: 217 cycles, Rx = 1 (glitch)
    StartBit --> DataBits: 217 cycles, Rx = 0
    DataBits --> DataBits: 434 cycles, BitIdx < 7 / shift in Rx
    DataBits --> StopBit: 434 cycles, BitIdx = 7 / shift in Rx
    StopBit --> Idle: 434 cycles / if Rx = 1 then Data, Valid = 1
```

### Code

```vhdl
architecture RTL of uart_rx is
  constant BIT_TICKS  : positive := CLK_FREQ / BAUD;     -- 434
  constant HALF_TICKS : positive := BIT_TICKS / 2;       -- 217
  type StateType is (Idle, StartBit, DataBits, StopBit);
  signal State            : StateType;
  signal Rx_meta, Rx_sync : std_logic;                   -- 2-flip-flop synchronizer
  signal TickCnt          : integer range 0 to BIT_TICKS - 1;
  signal BitIdx           : integer range 0 to 7;
  signal Shreg            : std_logic_vector(7 downto 0); -- serial -> parallel
begin
  process (Clk, Reset)
  begin
    if Reset = '1' then
      Rx_meta <= '1';  Rx_sync <= '1';  State <= Idle;
      TickCnt <= 0;    BitIdx  <= 0;
      Shreg   <= (others => '0');  Data <= (others => '0');  Valid <= '0';
    elsif rising_edge(Clk) then
      Rx_meta <= Rx;                 -- Rx comes from another clock domain:
      Rx_sync <= Rx_meta;            -- never use it before these 2 flip-flops
      Valid   <= '0';                -- default value: Valid is a one-cycle pulse

      case State is
        when Idle =>
          if Rx_sync = '0' then                        -- the start bit begins
            TickCnt <= 0;
            State   <= StartBit;
          end if;

        when StartBit =>
          if TickCnt = HALF_TICKS - 1 then             -- middle of the start bit
            TickCnt <= 0;
            if Rx_sync = '0' then                      -- still '0': real start bit
              BitIdx <= 0;
              State  <= DataBits;
            else                                       -- it was a glitch
              State  <= Idle;
            end if;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when DataBits =>
          if TickCnt = BIT_TICKS - 1 then              -- middle of a data bit
            TickCnt <= 0;
            Shreg   <= Rx_sync & Shreg(7 downto 1);    -- LSB first: enter from the left
            if BitIdx = 7 then
              State <= StopBit;
            else
              BitIdx <= BitIdx + 1;
            end if;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when StopBit =>
          if TickCnt = BIT_TICKS - 1 then              -- middle of the stop bit
            TickCnt <= 0;
            if Rx_sync = '1' then                      -- valid stop bit
              Data  <= Shreg;
              Valid <= '1';
            end if;                                    -- else: framing error, byte dropped
            State <= Idle;
          else
            TickCnt <= TickCnt + 1;
          end if;
      end case;
    end if;
  end process;
end architecture;
```

How it works:

- **Shifting in from the left.** Each new bit enters at position 7 and the others move right. The first bit received (D0) is pushed 7 times and ends in position 0: after 8 bits, `Shreg` holds the byte in the right order.
- **`Valid <= '0'` at the top** of the clocked part is a **default assignment** ([2.5](../02-vhdl-basics/processes.md)): `Valid` is '1' only in the cycle where the stop bit is accepted.
- **Back to `Idle` in the middle of the stop bit.** The line is still '1' for half a bit, so the receiver simply waits there for the next start bit.

### Why two flip-flops on Rx? Metastability

`Rx` is produced by **another circuit with another clock** (the converter). It can change **at any moment**, including just at the rising edge of our clock, inside the **setup/hold window** of the flip-flop that samples it. The flip-flop then can enter a **metastable state** (*métastabilité*): its output is neither 0 nor 1 for a short, unpredictable time before it settles.

If this undecided value went directly to the FSM, some parts of the logic might read it as 0 and others as 1 in the same cycle, and the FSM could jump to an **illegal state**.

**The synchronizer** (*synchroniseur*): two flip-flops in series.

```vhdl
Rx_meta <= Rx;        -- may become metastable...
Rx_sync <= Rx_meta;   -- ...but has a whole clock period (20 ns) to settle
```

Only `Rx_sync` is used by the logic. The price: Rx is seen **2 cycles late** (40 ns), nothing compared to a bit time of 8.68 µs.

> [!IMPORTANT]
> **Rule: every asynchronous input goes through a 2-flip-flop synchronizer before being used**: Rx, buttons, switches, sensor signals… This is why `board_demo` ([5.1](board.md#a-first-complete-design-for-the-board)) also synchronizes `KEY(0)`.

---

## The top level `uart_echo`

```vhdl
entity uart_echo is
  generic (CLK_FREQ : positive := 50_000_000;
           BAUD     : positive := 115_200);
  port (CLOCK_50 : in  std_logic;
        KEY      : in  std_logic_vector(3 downto 0);   -- KEY(0) = reset
        UART_RXD : in  std_logic;                      -- from the converter's TX
        UART_TXD : out std_logic;                      -- to the converter's RX
        LEDR     : out std_logic_vector(9 downto 0);
        HEX0     : out std_logic_vector(6 downto 0);
        HEX1     : out std_logic_vector(6 downto 0));
end entity;

architecture RTL of uart_echo is
  signal Reset   : std_logic;
  signal RxData  : std_logic_vector(7 downto 0);
  signal RxValid : std_logic;
  signal TxBusy  : std_logic;
  signal Shown   : std_logic_vector(7 downto 0);
begin
  Reset <= not KEY(0);

  RX : entity work.uart_rx
    generic map (CLK_FREQ => CLK_FREQ, BAUD => BAUD)
    port map (Clk => CLOCK_50, Reset => Reset, Rx => UART_RXD,
              Data => RxData, Valid => RxValid);

  -- Echo: the receiver's Valid pulse directly starts the transmitter
  TX : entity work.uart_tx
    generic map (CLK_FREQ => CLK_FREQ, BAUD => BAUD)
    port map (Clk => CLOCK_50, Reset => Reset, Start => RxValid,
              Data => RxData, Tx => UART_TXD, Busy => TxBusy);

  process (CLOCK_50, Reset)            -- keep the last byte for the display
  begin
    if Reset = '1' then
      Shown <= (others => '0');
    elsif rising_edge(CLOCK_50) then
      if RxValid = '1' then
        Shown <= RxData;
      end if;
    end if;
  end process;

  LEDR <= TxBusy & '0' & Shown;        -- LEDR(9) lights while sending
  D0 : entity work.seg7 port map (Digit => Shown(3 downto 0), Seg => HEX0);
  D1 : entity work.seg7 port map (Digit => Shown(7 downto 4), Seg => HEX1);
end architecture;
```

Type **A** in the terminal: 'A' is sent back and appears on screen, `LEDR(7..0)` shows 0100 0001 and the displays show **41** (the ASCII code of 'A' in hexadecimal).

> [!NOTE]
> At the same baud rate no byte can be lost: the receiver delivers a byte in the middle of its stop bit, and the transmitter needs exactly one frame time to send it back, so it is always free again before the next byte arrives. If the two sides could run at different speeds, you would put a **FIFO** (a small memory, [3.5](../03-types/arrays-memory.md)) between RX and TX.

---

## The testbench: playing the PC

`code/ch5/02-uart/uart_tb.vhd` checks the design in two steps.

**1. Loopback** (*rebouclage*): `uart_tx` → `uart_rx` directly. The bytes 0x4B, 0x00, 0xFF, 0xA5, 0x55 must come back unchanged, and the start bit must last exactly 434 × 20 ns = **8.68 µs**.

**2. The testbench plays the PC.** It sends characters to `uart_echo` with **its own timing** (`wait for 8681 ns` per bit, not the FPGA clock), just like a real PC, and decodes the echo:

```vhdl
-- the PC sends one byte: start, 8 bits LSB first, stop
procedure pc_send (b : std_logic_vector(7 downto 0)) is
begin
  PcTx <= '0';  wait for BIT_PC;            -- start bit
  for i in 0 to 7 loop
    PcTx <= b(i);  wait for BIT_PC;         -- LSB first
  end loop;
  PcTx <= '1';  wait for BIT_PC;            -- stop bit
end procedure;
```

The PC's receiver runs in a **separate process**, because the echo **starts before the PC has finished sending**: the FPGA's transmitter begins in the middle of the incoming stop bit. A testbench that first sends, *then* listens, misses the beginning of the answer (this bug really happened while writing this example!).

```vhdl
pc_rx : process
  variable b : std_logic_vector(7 downto 0);
begin
  wait until FpgaTx = '0';                    -- start bit
  wait for BIT_PC / 2;                        -- middle of the start bit
  for i in 0 to 7 loop
    wait for BIT_PC;                          -- middle of bit i
    b(i) := FpgaTx;                           -- LSB first
  end loop;
  wait for BIT_PC;
  assert FpgaTx = '1' report "bad stop bit" severity error;
  PcGot <= b;
  PcNb  <= PcNb + 1;
end process;
```

Result:

```text
** Note: bit time measured = 8680000 ps
** Note: part 1 (loopback) done
** Note: part 2 (echo with the PC) done
** Note: uart_tb finished
```

---

## On the board

1. **Wiring** ([5.2](serial.md#connecting-the-fpga-to-a-pc)): converter **TX → GPIO_0[0]** (header pin 1), converter **RX ← GPIO_0[1]** (header pin 2), **GND → pin 12**. Use a converter set to **3.3 V**.
2. **Quartus project**: top level `uart_echo`, files `seg7.vhd`, `uart_tx.vhd`, `uart_rx.vhd`, `uart_echo.vhd`, the pins from `code/ch5/de1soc_pins.tcl` and the constraint `code/ch5/de1soc.sdc`. Compile, check that the timing slack is positive, and program the board.
3. **PC**: open the converter's COM port in a terminal at **115200 8N1**, without flow control. Type characters: they come back, and their code appears on HEX1 HEX0.

Compiling `uart_echo` for the board's chip gives:

| Resource | Used |
|---|---|
| Logic | **52 ALM** out of 32 070 (< 1 %) |
| Registers | 78 flip-flops |
| Pins | 31 |
| Fmax (Slow 1100mV 85C model) | **246 MHz**, setup slack **+15.9 ns** at 50 MHz ✅ |

A complete UART fits in a tiny corner of the FPGA. Quartus also prints a warning *"Ignored locations … to the following nodes"*: that is normal, it lists the pins of the assignment file (other displays, switches…) that `uart_echo` doesn't use.

| Symptom | Likely cause |
|---|---|
| Nothing comes back, LEDs stay off | TX and RX swapped, GND not connected, or the design is held in reset (`KEY` is active low) |
| Wrong characters | different baud rate on the two sides, or wrong `CLK_FREQ` generic |
| Some characters correct, others wrong | data sent MSB first instead of LSB first, or a sampling error (sampling at the edge instead of the middle) |

---

## 🏋️ Exercises

**Exercise 1.** How many cycles does `TickCnt` count per bit at 9600 baud? Which line do you change?

<details markdown>
<summary><b>Solution</b></summary>

50 000 000 / 9600 = 5208. Nothing to change in `uart_tx` or `uart_rx`: only the instantiation, `generic map (CLK_FREQ => 50_000_000, BAUD => 9600)`. `TickCnt` automatically gets the range 0 to 5207 (13 bits).

</details>

**Exercise 2.** Add an **even parity** bit to the transmitter (frame: start, 8 data, parity, stop).

<details markdown>
<summary><b>Solution</b></summary>

Add a state `ParityBit` between `DataBits` and `StopBit`, and compute the parity when the byte is loaded:

```vhdl
signal Parity : std_logic;
...
when Idle =>
  if Start = '1' then
    Shreg  <= Data;
    Parity <= Data(0) xor Data(1) xor Data(2) xor Data(3)
              xor Data(4) xor Data(5) xor Data(6) xor Data(7);
    ...
when DataBits =>
  if TickCnt = BIT_TICKS - 1 then
    TickCnt <= 0;
    if BitIdx = 7 then
      Tx    <= Parity;          -- parity bit instead of the stop bit
      State <= ParityBit;
    ...
when ParityBit =>
  if TickCnt = BIT_TICKS - 1 then
    TickCnt <= 0;
    Tx      <= '1';             -- then the stop bit
    State   <= StopBit;
  else
    TickCnt <= TickCnt + 1;
  end if;
```

The XOR of the 8 bits is '1' when the number of 1s is odd, which makes the total even. On the PC side, select "even" parity.

</details>

**Exercise 3.** Make the FPGA send the message `"OK"` followed by a line return (0x0D, 0x0A) each time `KEY(1)` is pressed.

<details markdown>
<summary><b>Solution (outline)</b></summary>

- Synchronize `KEY(1)` and detect its falling edge (as in `board_demo`).
- Store the message in a constant array ([3.5](../03-types/arrays-memory.md)): `type Msg is array (0 to 3) of std_logic_vector(7 downto 0); constant TEXT : Msg := (x"4F", x"4B", x"0D", x"0A");`
- A small FSM with an index `i`: on the edge, `i <= 0` and go to `Send`. In `Send`, when `Busy = '0'`, put `TEXT(i)` on `Data` with `Start = '1'` for one cycle, then wait for `Busy` to rise and fall before moving to `i + 1`. Stop after `i = 3`.

Careful with `Busy`: it only rises one cycle after `Start`, so don't send the next byte in the same cycle as `Start`.

</details>

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Why does the receiver wait HALF_TICKS after the start bit, and then BIT_TICKS?</b></summary>

Half a bit puts it in the **middle of the start bit**; from there, a full bit time each time lands in the **middle of every following bit**, as far as possible from the edges, where the value is stable.

</details>

<details markdown>
<summary><b>2. Why must Tx come out of a flip-flop and not from combinational logic?</b></summary>

A glitch on Tx could go down to '0' for a few nanoseconds: the receiver would see it as a **start bit** and receive a wrong byte. A registered output only changes on clock edges, cleanly.

</details>

<details markdown>
<summary><b>3. What is metastability, and how do you protect against it?</b></summary>

A flip-flop whose input changes during its setup/hold window can stay for a moment in an **undefined state** before settling to 0 or 1. Any asynchronous input therefore goes through **two flip-flops in series** (synchronizer) before being used by the logic.

</details>
