# 5.2 Serial communication and the UART protocol

*La communication série*

## Serial vs parallel

There are two main ways to send data from one circuit to another:

![Serial vs parallel](../assets/ch5/serial-parallel.svg)

| | **Serial** (*série*) | **Parallel** (*parallèle*) |
|---|---|---|
| Wires | **one** data wire | **one wire per bit** (8 for a byte) |
| How | bit after bit | all bits at the same time |
| Bits per clock cycle | 1 | 8 (or more) |

Parallel looks faster, yet **serial communication is the most used today**. Why?

1. **Speed, despite appearances.** A serial link moves fewer bits per clock cycle, but it can run at a **much higher clock frequency**, for two reasons:
    - **No synchronisation problem between wires**: on a parallel bus, the bits travel on different wires with slightly different delays (**skew**), so they don't all arrive at the same moment. The faster the clock, the worse it gets. A single wire has no such problem.
    - **Better noise immunity**: fewer wires take less space, which leaves room to **isolate** the serial link from its environment.
2. **Cost**: fewer wires means fewer pins, smaller connectors and cheaper cables.

### Common serial interfaces

| Interface | Full name | Pins |
|---|---|:-:|
| **SPI** | Serial Peripheral Interface | 6 / 8 / 10 |
| **I2C** | Inter-Integrated Circuit | 4 |
| **FireWire** | (IEEE 1394) | 4, 6 or 8 |
| **USB** | Universal Serial Bus | 4 (VCC, D−, D+, GND) |
| **RS-232** | the old "COM" port of PCs | 9 |

---

## The UART

**UART** = *Universal **Asynchronous** Receiver Transmitter*. It is the hardware module behind the serial (COM) ports of computers. Its job is to **convert between parallel and serial**:

- **Transmission**: the processor wants to send a byte (to a screen, for example). The UART sends it **bit by bit** on its **TX** line.
- **Reception**: bits arrive one by one on the **RX** line (from a keyboard, for example). The UART **assembles them** into an n-bit register that the processor reads in parallel.

```mermaid
flowchart LR
    BUS["Data bus<br/>D7…D0 (parallel)"] <--> UART["UART<br/>parallel ⇄ serial"]
    CTRL["Control<br/>R/W, CLK, INT"] --> UART
    UART -- "TX: transmission" --> DEV["Other device<br/>(screen, PC…)"]
    DEV -- "RX: reception" --> UART
    style UART fill:#d7e8f7,color:#000,stroke:#2457a6
```

In other words, a UART is a **shift register** with control logic around it: parallel-in/serial-out for TX, serial-in/parallel-out for RX ([0.5](../00-digital-logic/counters-registers.md)).

### Connecting the FPGA to a PC

Modern computers no longer have serial ports: they were replaced by **USB**. To talk to another board (FPGA, Raspberry Pi, Arduino…), we use a **USB-serial converter** (*convertisseur USB-série*):

- it turns the data coming out of the PC's USB port into a **series of bits on its TX line**, which go to the board;
- it turns the bits sent by the board on **its RX line** into USB data for the PC.

On the DE1-SoC, the converter is wired to **GPIO pins** of the FPGA:

![UART wiring](../assets/ch5/uart-wiring.svg)

> [!IMPORTANT]
> **TX always goes to RX.** What one side transmits, the other side receives: converter **TX → FPGA RX**, FPGA **TX → converter RX**. Swapping these two wires is the most common reason why "nothing works". **GND must be shared**, otherwise the voltage levels have no common reference. The board is powered by its own supply, so the converter's VCC is not needed.

> [!NOTE]
> The board also has a **UART-to-USB** connector, but it is wired to the **processor (HPS)**, not to the FPGA. It is only usable when the processor runs. In this module the whole serial communication is built **in hardware, in VHDL**, together with the sensors and actuators of the mini-project.

On the PC side, a **serial terminal** program (*hyperterminal*: PuTTY, Tera Term, the Arduino serial monitor…) opens the converter's COM port with the **same settings as the FPGA**: 115200 baud, 8 data bits, no parity, 1 stop bit (**"115200 8N1"**).

---

## The UART frame (*la trame*)

The UART sends data in **frames**. It works in **asynchronous mode**:

- the transmitter and the receiver **don't share a clock** (each has its own oscillator, and no clock wire is sent),
- so the receiver must be told **where a frame begins and ends**,
- both sides must **agree in advance** on the format of the frames.

A frame is made of:

| Field | Value | Role |
|---|---|---|
| **Idle** (*repos*) | line at **'1'** | nothing to send |
| **Start bit** (*bit de départ*) | always **'0'** | the falling edge 1 → 0 says "a frame begins" |
| **Data bits** (*bits de données*) | **7, 8 or 9 bits** | the character, **LSB first** |
| **Parity bit** (*bit de parité*) | optional | error detection (see below) |
| **Stop bit(s)** (*bits d'arrêt*) | **1 or 2 bits at '1'** | ends the frame, and brings the line back to idle |

Example: the byte **0x4B = 0100 1011**, without parity:

![UART frame](../assets/ch5/uart-frame.svg)

> [!IMPORTANT]
> **LSB first.** Most UARTs are **little endian**: the **least significant bit** of the data is sent **first**, just after the start bit. 0x4B = 0100 1011 is therefore sent 1, 1, 0, 1, 0, 0, 1, 0. Written in the order "stop, data MSB…LSB, start", the frame reads `1 01001011 0`: it is sent **from right to left**.

### The baud rate

How can the receiver tell the bits apart, when it doesn't have the transmitter's clock? Both sides **agree on a baud rate** (*débit en bauds*): the number of bits sent **per second**.

$$T_{bit} = \frac{1}{\text{baud rate}} \qquad\qquad \text{115200 baud} \;\Rightarrow\; T_{bit} = \frac{1\ \text{s}}{115200} = 8.68\ \mu\text{s}$$

So at 115200 bps the transmitter puts a new bit on the line **every 8.68 µs**.

In the FPGA, time is counted in **clock cycles**. With the 50 MHz clock (20 ns):

$$\frac{50\,000\,000}{115200} = 434.03 \;\Rightarrow\; \textbf{434 cycles per bit}$$

The rounding error (0.007 %) is negligible: the receiver tolerates a few percent, as we will see.

| Baud rate | Bit time | Cycles at 50 MHz |
|---|---|:-:|
| 9600 | 104.17 µs | 5208 |
| 19200 | 52.08 µs | 2604 |
| 57600 | 17.36 µs | 868 |
| **115200** | **8.68 µs** | **434** |

### Transmission

At the rhythm of **one bit every 1/baud seconds**, write on the TX line:

1. a bit at **'0'** (start bit),
2. the **8 data bits**, LSB first,
3. a bit at **'1'** (stop bit). The TX line then **stays at '1'** (idle) until the next frame.

### Reception

At 115200 bps (1 bit every 8.68 µs):

![UART reception](../assets/ch5/uart-rx-sampling.svg)

1. When there is no communication (idle) the line is at '1'. The receiver **waits for a '0'**: the beginning of the start bit.
2. When it sees the '0', it **waits half a bit time** (4.34 µs). It is now in the **middle of the start bit**.
3. From there, it **reads the line once every bit time** (8.68 µs). Each reading falls in the **middle of a bit**: D0, D1, … D7, then the stop bit.

Why the middle? The transmitter's and receiver's clocks are never exactly equal, so the receiver's sampling points **drift** a little at each bit. Starting in the middle leaves a margin of **half a bit** on either side. Over 10 bits, the drift stays below half a bit as long as the two clocks differ by less than about **5 %**: much more than the 0.007 % rounding of our 434 cycles.

---

## The parity bit (*bit de parité*)

An optional bit, **computed by the transmitter** and **checked by the receiver**, to **detect errors**:

- **even parity** (*parité paire*): the number of 1s in the data **plus the parity bit** is **even**,
- **odd parity** (*parité impaire*): the number of 1s in the data plus the parity bit is **odd**.

Example with 0x4B = 0100 1011, which contains **four** 1s:

| Parity | Parity bit | Total number of 1s |
|---|:-:|:-:|
| even | **0** | 4 (even) |
| odd | **1** | 5 (odd) |

The even parity bit is simply the **XOR of all the data bits** ([0.2](../00-digital-logic/numbers-codes.md), [2.6](../02-vhdl-basics/delta-variables.md)). Like every parity code, it detects **one** wrong bit, but not two.

---

## 🏋️ Exercises

**Exercise 1.** Draw the frame (8 data bits, even parity, 1 stop bit) for the character **'A'** (ASCII 0x41).

<details markdown>
<summary><b>Solution</b></summary>

0x41 = 0100 0001, sent LSB first: 1 0 0 0 0 0 1 0. It contains two 1s, so the even parity bit is 0.

| idle | start | D0 | D1 | D2 | D3 | D4 | D5 | D6 | D7 | parity | stop | idle |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 1 |

The frame is 11 bits long.

</details>

**Exercise 2.** At 115200 baud in 8N1, how many bytes per second can be sent at most?

<details markdown>
<summary><b>Solution</b></summary>

Each byte costs 10 bits (start + 8 data + stop): 115200 / 10 = **11 520 bytes per second**, so a useful throughput of 92 160 data bits/s.

</details>

**Exercise 3.** The FPGA clock is 50 MHz. How many clock cycles last one bit at 9600 baud, and how many cycles does the receiver wait after detecting the start bit before the first reading?

<details markdown>
<summary><b>Solution</b></summary>

50 000 000 / 9600 = 5208.3, so **5208 cycles** per bit. The first reading (middle of the start bit) happens after half a bit: **2604 cycles**. Then one reading every 5208 cycles.

</details>

**Exercise 4.** The receiver reads the line at the expected time of the stop bit and finds '0'. What happened?

<details markdown>
<summary><b>Solution</b></summary>

A **framing error** (*erreur de trame*): the stop bit must be '1'. The two sides probably don't use the same baud rate or format, or the line was disturbed. The received byte must be discarded.

</details>

---

## ✅ Check yourself

<details markdown>
<summary><b>1. What does "asynchronous" mean in UART?</b></summary>

The transmitter and the receiver **don't share a clock**. Each uses its own, and they only agree on the baud rate and the frame format. The start bit resynchronizes the receiver at the beginning of every frame.

</details>

<details markdown>
<summary><b>2. Why is the idle line at '1' and the start bit at '0'?</b></summary>

So that the beginning of a frame is always a **1 → 0 transition**, which the receiver can detect. A broken or disconnected line (often at 0) is also noticed, because it would never return to idle.

</details>

<details markdown>
<summary><b>3. Which wire of the converter goes to the FPGA's RX pin?</b></summary>

The converter's **TX**. TX of one side always goes to RX of the other.

</details>
