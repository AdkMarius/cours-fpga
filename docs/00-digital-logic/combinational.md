# 0.3 Combinational logic

*Logique combinatoire*

> **A combinational circuit's outputs depend only on the circuit and on the values of its inputs at that instant.** The same input combination always gives the same outputs.

(When the outputs also depend on the **history** of the circuit, it is **sequential** logic: see [0.4](sequential.md).)

## Logic gates (*portes logiques*)

![Logic gates](../assets/ch0/gates.svg)

| Gate | Equation | 00 | 01 | 10 | 11 |
|---|---|:-:|:-:|:-:|:-:|
| AND | $x\cdot y$ | 0 | 0 | 0 | 1 |
| OR | $x + y$ | 0 | 1 | 1 | 1 |
| **NAND** (*NON ET*) | $\overline{x\cdot y}$ | 1 | 1 | 1 | 0 |
| **NOR** (*NON OU*) | $\overline{x + y}$ | 1 | 0 | 0 | 0 |
| **XOR** (*OU EXCLUSIF*) | $x\oplus y = x\overline{y} + \overline{x}y$ | 0 | 1 | 1 | 0 |
| XNOR | $\overline{x\oplus y}$ | 1 | 0 | 0 | 1 |

XOR is 1 **when its two inputs are different**.

## Building a function from gates (*logigramme*)

A **logic diagram** (*logigramme*) is the realisation of a function with basic gates. Example: building **XOR** three ways.

**Method 1**: as written, $F = x\overline{y} + \overline{x}y$, with NOT, AND and OR. ❌ Not minimal, and it uses **3 different gate types**, so 3 different chips on a board (each chip holds 4 or 6 gates of one type).

**Method 2**: only NAND gates. With De Morgan, $F = \overline{\overline{x\overline{y}}\cdot\overline{\overline{x}y}}$, which takes **5 NAND gates**.

> [!NOTE]
> **NAND (and NOR) are complete** (*complètes*, universal): they can build **every** logic function on their own. NOT is `x nand x`.

**Method 3**: a clever rewrite. Since $x\overline{y} = x\cdot\overline{xy}$ and $\overline{x}y = y\cdot\overline{xy}$:

$$F = \overline{\overline{x\cdot\overline{xy}}\cdot\overline{y\cdot\overline{xy}}}$$

which takes only **4 NAND gates**:

![XOR with 4 NAND](../assets/ch0/xor-nand.svg)

> [!TIP]
> **The most simplified expression doesn't always give the simplest circuit.** Here we saved a gate by writing $x(\overline{x}+\overline{y}) + y(\overline{x}+\overline{y})$. (On an FPGA all of this ends up in one LUT anyway, see chapter 1.)

---

## Hazards (*aléas*)

So far we assumed that gates switch **instantly**. In reality every gate has a **propagation delay** τ. These delays create short **parasitic pulses** called **hazards** (*aléas*), or **glitches**.

### A simple example

$s = e\cdot\overline{e}$ should **always be 0**.

![Simple hazard circuit](../assets/ch0/hazard-simple.svg)

![Simple hazard waveform](../assets/ch0/hazard-simple-wave.svg)

When e rises, the inverter output $\overline{e}$ is still 1 for one gate delay. For that short moment **both AND inputs are 1**, so s produces a **parasitic pulse**.

In general, a hazard can appear at the output of an AND or OR gate when its two inputs make **quasi-simultaneous opposite transitions**: (01) → (10) or the reverse.

### Fixing it with the consensus term

$F = a\cdot b + \overline{a}\cdot c$, from this Karnaugh map:

| ac \ b | 0 | 1 |
|:-:|:-:|:-:|
| **00** | 0 | 0 |
| **01** | 1 | 1 |
| **11** | 0 | 1 |
| **10** | 0 | 1 |

With b = c = 1, the transition abc = 111 → 011 (only `a` changes) should keep F = 1. But the two terms $x = a\cdot b$ and $y = \overline{a}\cdot c$ switch with a slight delay relative to each other, and **F briefly drops to 0**:

![Consensus circuit](../assets/ch0/hazard-consensus.svg)

![Consensus waveform](../assets/ch0/hazard-consensus-wave.svg)

**Solution**: the change of `a` must always "leave a 1" inside one of the terms. Add the **consensus term** $b\cdot c$:

$$F = a\cdot b + \overline{a}\cdot c + b\cdot c$$

Logically it changes nothing (consensus relation, [0.1](boolean-algebra.md#useful-relations)), but $b\cdot c = 1$ during the whole transition, so F stays at 1.

**Visual rule**: there is a risk of hazard when two groups of the Karnaugh map are **adjacent without overlapping**. Add a **redundant group** that overlaps both.

▶ Runnable: `code/ch0/02-hazards/` simulates both circuits with 2 ns gate delays and **counts the glitches**:

```text
** Note: hazard_tb finished: glitches on s=1, F minimal=1, F consensus=0
```

### Consequences of hazards

- They only affect the **transient** behaviour: the steady state is correct, which is why they often go unnoticed.
- They **limit the maximum frequency** of a circuit (a counter, for example).
- They can cause **serious malfunctions in sequential circuits** (flip-flops, counters), which can react to pulses.

> [!IMPORTANT]
> This is exactly why, in synchronous FPGA design (chapter 4), **outputs are registered** and signals are only sampled **on the clock edge**, after the glitches have died out.

---

## Common combinational circuits

### The multiplexer (*multiplexeur*, data selector)

Several data inputs, **one output**, and **select (address) inputs** that choose which data input goes to the output.

- 2 inputs: $F = D_0$ if $S_0 = 0$, $F = D_1$ if $S_0 = 1$.
- With **n select inputs** you choose among $2^n$ data inputs. For example, $S_2S_1S_0 = 101$ selects $D_5$.

Uses:

- data selector,
- **parallel → serial** converter,
- **function generator**: a mux with n address inputs can build **any function of n + 1 variables**.

**Example**: $F = x\cdot y\cdot\overline{z} + \overline{x}\cdot\overline{y}\cdot z + y\cdot z$ with a 4-to-1 mux, $S_1 = z$ and $S_0 = y$:

| z y (address) | F reduces to | connect $D_i$ to |
|:-:|:-:|:-:|
| 00 | 0 | 0 |
| 01 | x | x |
| 10 | $\overline{x}$ | $\overline{x}$ |
| 11 | 1 | 1 |

![Mux as a function generator](../assets/ch0/mux-function.svg)

This is the same idea as an FPGA **LUT**: a multiplexer whose data inputs come from configuration memory.

### The priority encoder (*encodeur prioritaire*)

m inputs → n outputs giving the **code of the active input**, or of the **highest-priority** one if several are active. 4 → 2 version, where E3 has the highest priority (x = don't care):

| E0 | E1 | E2 | E3 | a1 | a0 |
|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 0 | 0 | 0 | 0 | 0 |
| x | 1 | 0 | 0 | 0 | 1 |
| x | x | 1 | 0 | 1 | 0 |
| x | x | x | 1 | 1 | 1 |

Used for example to encode the keys of a keyboard. In VHDL it is a natural `when … else` chain, because the first condition has priority.

### The decoder / demultiplexer (*décodeur-démultiplexeur*)

The reverse of the multiplexer: **one data input**, n address inputs, $2^n$ outputs. The input is sent to the output whose number is the address. If the input is held at 1, exactly **one output is active**: it **decodes** the address.

With an OR gate on the right outputs, a decoder builds any function in sum-of-products form. For example, outputs 3, 5, 6, 7 of a 3→8 decoder give the **majority function** of 3 bits.

▶ Runnable: `code/ch0/01-combinational/` tests the 4-NAND XOR, the mux function generator, the priority encoder, the 3→8 decoder and the Gray code converter.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Build NOT, then AND, using only NAND gates.</b></summary>

- NOT x = `x nand x`.
- AND = NOT(NAND): `(x nand y) nand (x nand y)`.

</details>

<details markdown>
<summary><b>2. Why does a hazard not appear in the truth table?</b></summary>

The truth table describes the **steady state**. A hazard is a **transient** effect caused by different propagation delays.

</details>

<details markdown>
<summary><b>3. How many address inputs does a mux need to select among 16 inputs?</b></summary>

4 ($2^4 = 16$).

</details>
