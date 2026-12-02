# 0.5 Counters, registers and memories

*Compteurs, registres et mémoires*

## Counters (*compteurs*)

A **binary counter modulo $2^n$** counts the pulses on its input and shows the result in natural binary on its n outputs $Q_{n-1}\dots Q_0$, from 0 to $2^n - 1$. It is a sequential circuit with $2^n$ **states** that it goes through cyclically.

Transition table of a counter by 8 (QC = MSB, QA = LSB):

| State n (QC QB QA) | State n+1 |
|:-:|:-:|
| 000 | 001 |
| 001 | 010 |
| 010 | 011 |
| 011 | 100 |
| 100 | 101 |
| 101 | 110 |
| 110 | 111 |
| 111 | 000 |

Reading it column by column gives the **three rules of binary counting**:

1. The **LSB toggles at every pulse**.
2. A bit $Q_i$ toggles **if and only if all the lower bits are 1**. → **synchronous** counter
3. A bit $Q_i$ toggles **if and only if the bit just below goes from 1 to 0**. → **asynchronous** counter

Rules 2 and 3 are equivalent, but they lead to two different circuits. In both cases each bit is a **T flip-flop**.

### Asynchronous (ripple) counter (*compteur asynchrone*)

Each T flip-flop, triggered on the **falling edge**, is clocked by the **output of the previous one**. Only the first one receives the real clock.

![Ripple counter](../assets/ch0/ripple-counter.svg)

| ➕ | ➖ |
|---|---|
| Very simple; easy to chain (QD of one counter-by-16 → input of the next = counter by 256) | The bits switch **one after the other**: the MSB can switch "long" after the LSB |
| | **Transient states**: going from 7 (0111) to 8 (1000) passes through 6 (0110), 4 (0100) and 0 (0000) |
| | Limited maximum frequency (≈ 16 MHz for the TTL 7493) |

![Ripple 7 to 8](../assets/ch0/ripple-wave.svg)

▶ Runnable: `code/ch0/03-sequential/` simulates a 4-bit ripple counter with 2 ns per stage. The testbench **checks that the transient states 6 and 4 really appear** between 7 and 8.

> [!CAUTION]
> **Never build a ripple counter in an FPGA.** Using a flip-flop output as the clock of another flip-flop creates many clock domains: it is the "`rising_edge` on a non-clock signal" mistake of chapter 4. On an FPGA, write `cnt <= cnt + 1;` in **one** clocked process.

### Synchronous counter (*compteur synchrone*)

**All the flip-flops share the same clock.** A bit toggles (JK with J = K = 1) when **all the lower bits are 1**. This condition is the **carry** (*retenue*): $Q_A\cdot Q_B\cdot Q_C$ for bit D.

![Synchronous counter](../assets/ch0/sync-counter.svg)

- **Serial carry** (*retenue série*): the carry is computed step by step with 2-input AND gates, $(Q_A\cdot Q_B)\cdot Q_C$… The delay grows with the number of bits, which limits the frequency (the "chain" of [4.3, rule 7](../04-advanced/sync-design-rules.md#rule-7-keep-combinational-paths-short)).
- **Parallel carry** (*retenue parallèle / anticipée*): each stage computes its carry with **one multi-input AND gate**. Same delay for every bit, so higher frequency.
- Transient states **almost disappear**: all bits switch on the same edge.

> [!TIP]
> This is what Quartus builds from `cnt <= cnt + 1;`: a synchronous counter, using the FPGA's fast **carry chain** (chapter 1).

### Counters modulo N ≠ $2^n$ (e.g. counting to 10)

- **Synchronous clear**: decode the last value N − 1 and use it to **clear the counter at the next pulse**. Counter by 10: decode 9 (1001), so the next pulse gives 0. The same trick gives counters by 5, 7, 11… (example: the 74163 counter-by-16 turned into a counter by 10).
- Asynchronous counters by 10 (TTL **7490**) = a counter by 2 followed by a counter by 5 whose cycle is **truncated** (0, 1, 2, 3, 4, 0…). Its first and last stages need special wiring (RS / JK inputs found with the **excitation tables**).
- **Unused states**: a counter by 5 on 3 bits never uses 101, 110, 111. You must check that, if it starts in one of them (at power-up, for example), it **comes back into the normal cycle**. For the 7490 they all return in one pulse.

In VHDL:

```vhdl
if CLR = '1' or cnt = 9 then
   cnt <= (others => '0');      -- synchronous clear after 9
else
   cnt <= cnt + 1;
end if;
```

▶ Runnable: `counter_mod10` in `code/ch0/03-sequential/` checks that the counter stays between 0 and 9.

---

## Registers (*registres*)

A **register** is a set of 1-bit memories (flip-flops). Data can be written and read **in parallel** (all bits at once) or **in series** (one bit after the other), which gives **4 types**: parallel-parallel, parallel-serial, serial-parallel and serial-serial.

### Buffer register (*registre tampon*)

**Parallel in, parallel out**: n D flip-flops sharing the same clock. At each edge the inputs $D_i$ are copied to the outputs $Q_i$; between edges the outputs are **isolated** from the inputs. An asynchronous **CLR** clears it. In VHDL this is `Q <= D;` in a clocked process on a vector (see the `generate` register in [4.1](../04-advanced/generics-generate.md)).

### Shift register (*registre à décalage*)

At each clock pulse, every bit **moves to the next flip-flop**.

![Shift register](../assets/ch2/shift-register.svg)

Example, starting from QA QB QC QD = 1000 with input E = 0:

| Pulse | QA | QB | QC | QD |
|:-:|:-:|:-:|:-:|:-:|
| 0 | 1 | 0 | 0 | 0 |
| 1 | 0 | 1 | 0 | 0 |
| 2 | 0 | 0 | 1 | 0 |
| 3 | 0 | 0 | 0 | 1 |

The **universal register** (type 74194) combines everything: 4 bits, parallel or serial load, shift **left or right**, asynchronous clear. Its mode is chosen with two inputs S1 S0.

**Applications of shift registers**:

- **parallel → serial conversion**, the heart of the **UART** transmitter,
- holding a counter's value before display,
- **pseudo-random sequences** (with feedback, an LFSR),
- counters in non-binary codes,
- **multiplying by $2^p$** = shifting p positions to the left.

---

## Semiconductor memories (*mémoires à semi-conducteur*)

```mermaid
flowchart TD
    M[Memories] --> SC[Semiconductor]
    M --> MAG["Magnetic<br/>(hard disks)"]
    M --> OPT["Optical<br/>(CD / DVD)"]
    SC --> RAM["RAM: read/write<br/>(mémoires vives)<br/>volatile"]
    SC --> ROM["ROM: read only<br/>(mémoires mortes)<br/>non-volatile"]
    RAM --> SRAM["SRAM<br/>(flip-flops)"]
    RAM --> DRAM["DRAM<br/>(capacitors, needs refresh)"]
    style SC fill:#d7e8f7,color:#000,stroke:#2457a6
```

- **RAM** (*Random Access Memory*): read and write in about 10–50 ns, and you access any word directly ("random", unlike a tape). ❌ **Volatile**: everything is lost when the power goes off.
- **ROM** (*Read Only Memory*) and its variants (PROM, EPROM, EEPROM, **Flash**): **keep their content** without power.

**Organisation**: a memory of $2^k$ words of m bits has **k address inputs** and **m data bits**. Example: 4096 words of 1 bit need $\log_2 4096$ = **12 address bits**. To read all of it in sequence, drive the address with a 12-bit counter.

> [!TIP]
> On the FPGA:
>
> - the **configuration** is stored in **SRAM** cells (volatile, reloaded from an external **Flash** at power-up, chapter 1),
> - your own memories are described with an **array type** and mapped to the on-chip **block RAM** (chapter 3).

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Why does a ripple counter show transient states but not a synchronous one?</b></summary>

In a ripple counter each flip-flop is clocked by the previous one, so the bits change **one after the other**. In a synchronous counter they all switch on the **same clock edge**.

</details>

<details markdown>
<summary><b>2. How do you turn a counter by 16 into a counter by 12?</b></summary>

Decode 11 (1011) and use it to clear the counter **synchronously** at the next pulse: 0, 1, …, 11, 0.

</details>

<details markdown>
<summary><b>3. How many address bits does a memory of 1024 words of 8 bits need?</b></summary>

10 ($2^{10} = 1024$). There are 8 data bits.

</details>
