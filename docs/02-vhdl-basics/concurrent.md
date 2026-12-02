# 2.3 Concurrent statements

*Les instructions concurrentes*

## The most important idea of the chapter

In an architecture (outside of a process), **all statements run in parallel, all the time**. Each one is a piece of hardware that is always "on".

So **the order of the lines does not matter**. These three architectures describe **the same circuit**:

```vhdl
-- archi1: one expression
begin
  Y <= (not (A and B)) or (B and not C);
end;

-- archi2: with internal signals
begin
  Y1 <= not (A and B);
  Y2 <= (B and not C);
  Y  <= Y1 or Y2;
end;

-- archi3: same as archi2, lines in a different order
begin
  Y  <= Y1 or Y2;
  Y1 <= not (A and B);
  Y2 <= (B and not C);
end;
```

In `archi3`, `Y` "uses" `Y1` before `Y1` is written. That is fine, because these are **wires**, not steps of a program.

> [!IMPORTANT]
> This is **the difference between a hardware language and a software (sequential) language**. In C, line 2 runs after line 1. In VHDL, concurrent statements describe hardware that exists all at once.

There are three kinds of concurrent assignment:

| Kind | French | Syntax |
|---|---|---|
| Simple | *affectation simple* | `Y <= expression;` |
| Conditional | *affectation conditionnelle* | `Y <= a when cond else b;` |
| Selected | *affectation sélective* | `with S select Y <= a when v1, b when others;` |

---

## 1) Simple assignment (*affectation simple*)

```vhdl
Y <= (not (A and B)) or (B and not C);
```

The right-hand side is a Boolean expression, and `Y` is the output of the matching gates.

### What the synthesizer does with it

The synthesizer **optimises** the logic. For our example:

$$
\begin{aligned}
Y &= \overline{A B} + B\overline{C} \\
  &= \overline{A} + \overline{B} + B\overline{C} && \text{(De Morgan)} \\
  &= \overline{A} + \overline{B} + \overline{C} && (\overline{B} + B\overline{C} = \overline{B} + \overline{C})
\end{aligned}
$$

- The **RTL view** (used for pre-synthesis simulation) still shows the NAND, AND and OR gates you wrote.
- The **synthesis result** is a single LUT (`LOGIC_CELL_COMB`) computing $\overline{A} + \overline{B} + \overline{C}$: one OR with three inverted inputs. Each input and output also goes through an I/O buffer (`IO_IBUF`, `IO_OBUF`).

> [!TIP]
> Write what is **clearest to read**. The synthesizer takes care of the minimisation.

---

## 2) Conditional assignment (*affectation conditionnelle*)

Changes the value of a signal according to **conditions tested in order**.

```vhdl
SIGNAL <= expression when condition
          [else expression when condition]
          [else expression];
```

The final `else expression` gives the **default value** of the signal.

### Example 1

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity Example4 is
   port(A,B : in std_logic;
        Y   : out std_logic);
end Example4;

architecture archi4 of Example4 is
begin
   Y <= A when (B='0')
        else (not A) when (B='1')
        else '0';
end architecture;
```

| B | Y |
|:-:|:-:|
| 0 | A |
| 1 | not A |

So $Y = A \oplus B$.

### It becomes multiplexers

**Conditional assignments are translated into multiplexers** in the RTL view.

A reminder of what a multiplexer (*multiplexeur*) does:

![2-to-1 multiplexer](../assets/ch2/mux-symbol.svg)

The select input `S0` chooses which data input is copied to the output.

For `Example4`, Quartus builds a **chain of two muxes**, one per `when`:

![Example4 RTL](../assets/ch2/example4-rtl.svg)

Checking it by hand:

- **B = '0'**:
    - 1st mux outputs its input 0, which is `'0'`.
    - 2nd mux has a negated select, so it outputs its input 1, which is **A**.
    - → **Y = A** ✔
- **B = '1'**:
    - 1st mux outputs its input 1, which is **not A**.
    - 2nd mux outputs its input 0, which is the 1st mux output, **not A**.
    - → **Y = not A** ✔

> [!NOTE]
> `when … else` has **priority**: the first true condition wins. That is why it becomes a **chain** of muxes. The first condition is tested last in the chain, closest to the output.

### Example 2: compound conditions

```vhdl
Y <= A when (B='0' and C='0')
     else (not A) when (B='1' and C='1')
     else '0';
```

The conditions `B='0' and C='0'` become AND gates (with inverted inputs) that drive the select lines of the muxes.

---

## 3) Selected assignment (*affectation sélective*)

Gives a signal different values **depending on the value of one selection signal**, like a `switch` in C.

```vhdl
with selection_signal select
   signal <= expression when value_1,
             [expression when value_2,]
             [expression when others];
```

`when others` is not mandatory but **strongly recommended**: it gives the default value.

### 2-to-1 mux, version 1

```vhdl
with SEL select
   Y <= A when '0',
        B when '1',
        '0' when others;
```

> [!IMPORTANT]
> **Why `when others` is needed even though SEL "can only be 0 or 1".** `std_logic` has **9 values**: `'U' 'X' '0' '1' 'Z' 'W' 'L' 'H' '-'` (see [chapter 3](../03-types/std-logic.md)). Every possible value of the selector must be covered, and `others` covers the 7 remaining ones.

### 2-to-1 mux, version 2: "don't care"

```vhdl
with SEL select
   Y <= A when '0',
        B when '1',
        '-' when others;
```

`'-'` means **"don't care"** (*peu importe*). It is the **X of truth tables**. It gives the synthesizer more freedom to optimise.

### Conditional vs selected: same hardware

```vhdl
-- conditional                          -- selected
Y <= A when (B='0')                     with B select
     else (not A) when (B='1')             Y <= A when '0',
     else '0';                                  (not A) when '1',
                                                '0' when others;
```

Both synthesize to **the same thing**: one LUT computing `DATAC xor DATAE` (a XOR gate).

> [!TIP]
> Describe the **same behaviour** and you get the **same synthesis result**, whichever style you use.

---

## 🏋️ Exercise 1: 2-to-1 multiplexer, three ways

Write `MUX21` (inputs `A, B, SEL`, output `Y`) using: **1)** the truth table, **2)** a conditional assignment, **3)** a selected assignment.

```vhdl
LIBRARY ieee;
USE ieee.std_logic_1164.all;

entity MUX21 is
   port (A,B,SEL : in std_logic;
         Y       : out std_logic);
end entity;
```

<details markdown>
<summary><b>Solution 1: truth table + Karnaugh map</b></summary>

| SEL | A | B | Y |
|:-:|:-:|:-:|:-:|
| 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 |
| 0 | 1 | 0 | 1 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 0 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 0 | 0 |
| 1 | 1 | 1 | 1 |

Karnaugh map (*tableau de Karnaugh*):

| SEL \ AB | 00 | 01 | 11 | 10 |
|:-:|:-:|:-:|:-:|:-:|
| **0** | 0 | 0 | **1** | **1** |
| **1** | 0 | **1** | **1** | 0 |

- Group of row 0, columns 11 and 10 → $\overline{SEL}\cdot A$
- Group of row 1, columns 01 and 11 → $SEL \cdot B$

```vhdl
architecture DESCRIPTION of MUX21 is
begin
   Y <= (not(SEL) and A) or (SEL and B);
end architecture;
```

RTL: two AND gates (one with SEL inverted) and an OR.

</details>

<details markdown>
<summary><b>Solution 2: conditional assignment</b></summary>

"If SEL = 0 then Y ← A, else Y ← B":

```vhdl
architecture DESCRIPTION of MUX21_2 is
begin
   Y <= A when (SEL='0') else B;
end architecture;
```

RTL: **one multiplexer**.

</details>

<details markdown>
<summary><b>Solution 3: selected assignment</b></summary>

```vhdl
architecture DESCRIPTION of MUX21_3 is
begin
   with SEL select
      Y <= A when '0',
           B when others;
end architecture;
```

RTL: **one multiplexer**, the same as solution 2.

</details>

▶ Runnable: `code/ch2/02-concurrent/mux21.vhd` has **one** entity with **three** architectures (`TRUTH_TABLE`, `CONDITIONAL`, `SELECTIVE`), and the testbench checks all three on the 8 input combinations.

---

## 🏋️ Exercise 2: 4-to-1 multiplexer

Write `MUX41` with a conditional assignment and with a selected assignment.

> To access one element of a vector, use parentheses: `I(0)` is element 0 of `I`.

![MUX41](../assets/ch2/mux41-symbol.svg)

```vhdl
entity MUX41 is
   port (
      I   : in  std_logic_vector(3 downto 0);
      SEL : in  std_logic_vector(1 downto 0);
      Y   : out std_logic);
end MUX41;
```

| SEL | Y |
|:-:|:-:|
| 00 | I(0) |
| 01 | I(1) |
| 10 | I(2) |
| 11 | I(3) |

<details markdown>
<summary><b>Solution 1: conditional assignment</b></summary>

```vhdl
architecture archi of MUX41 is
begin
   Y <= I(0) when (SEL="00")
        else I(1) when (SEL="01")
        else I(2) when (SEL="10")
        else I(3);
end architecture;
```

RTL: three comparators (`SEL = 2`, `SEL = 1`, `SEL = 0`) driving a chain of three 2-to-1 muxes.

> [!WARNING]
> **Every case must be handled.** If you write the last line as `else I(3) when (SEL="11");` with no final `else`, nothing is assigned for the other values of SEL. The synthesizer then adds a **latch** so that Y can **keep its previous value**: extra resources and a memory you didn't want. Always end with a plain `else`.

</details>

<details markdown>
<summary><b>Solution 2: selected assignment</b></summary>

```vhdl
architecture archi_2 of MUX41_2 is
begin
   with SEL select
      Y <= I(0) when "00",
           I(1) when "01",
           I(2) when "10",
           I(3) when others;
end architecture;
```

RTL: **one 4-to-1 multiplexer** (`Mux0`, inputs `SEL[1..0]` and `DATA[3..0]`). This is cleaner than the conditional version, because there is no priority between the cases.

Without `when others`, Quartus doesn't create a latch here if the mux is described correctly, but **use `when others` every time**.

</details>

▶ Runnable: `code/ch2/02-concurrent/mux41.vhd` tests all 64 combinations.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Does swapping two concurrent assignments change the circuit?</b></summary>

No. Concurrent statements are parallel pieces of hardware, so their order doesn't matter.

</details>

<details markdown>
<summary><b>2. Which one has priority between its cases: <code>when…else</code> or <code>with…select</code>?</b></summary>

`when … else`. The first true condition wins, which gives a chain of muxes. In `with … select` all the cases are mutually exclusive, which gives one mux.

</details>

<details markdown>
<summary><b>3. What does <code>'-'</code> mean in <code>'-' when others</code>?</b></summary>

"Don't care" (the X of truth tables). The synthesizer may choose whatever value gives the smallest logic.

</details>
