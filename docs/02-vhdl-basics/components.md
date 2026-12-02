# 2.4 Components: structural description

*Instanciation des composants*

## Idea

A VHDL description can be **modular**: you build a big design by **instantiating** (placing copies of) smaller designs, called **components**, and wiring them together with **signals**.

It works like LEGO bricks, or like soldering chips on a board:

- each entity is a **chip type**,
- each **instance** is one physical copy of that chip, with its own name,
- **signals** are the copper tracks between the chips.

## Syntax (direct entity instantiation)

```vhdl
INSTANCE_NAME : entity work.ENTITY_NAME [(ARCHITECTURE)] port map (connections);
```

- `work` is the library where your compiled designs go (the ModelSim `work` folder).
- `(ARCHITECTURE)` is optional. It is **needed when the entity has several architectures**, to say which one to use.

## Example: a half adder made of NAND gates

First, the brick: a NAND gate.

```vhdl
-- NAND_GATE.VHD
LIBRARY ieee;
USE ieee.std_logic_1164.all;

entity NAND_GATE is
   port ( A,B : in std_logic;
          Y   : out std_logic );
end NAND_GATE;

architecture ARCHI of NAND_GATE is
begin
   Y <= A nand B;
end ARCHI;
```

Then four instances of it, wired like this:

![Half adder with NAND gates](../assets/ch2/halfadder-nand.svg)

```vhdl
-- HALFADDER.VHD
LIBRARY ieee;
USE ieee.std_logic_1164.all;

entity HALFADDER is
   port ( X,Y : in std_logic;
          C,S : out std_logic );
end HALFADDER;

architecture ARCHI2 of HALFADDER is
   signal S1, S2, S3 : std_logic;            -- the internal wires
begin
   NANDA : entity work.NAND_GATE (ARCHI) port map (A=>X, B=>Y, Y=>S3);
   NANDB : entity work.NAND_GATE port map (B=>S3, A=>X, Y=>S1);
   NANDC : entity work.NAND_GATE port map (Y=>S2, A=>S3, B=>Y);
   NANDD : entity work.NAND_GATE port map (A=>S1, B=>S2, Y=>S);
   C <= S3;
end ARCHI2;
```

Let's follow the signals:

| X | Y | S3 = $\overline{XY}$ | S1 = $\overline{X\cdot S3}$ | S2 = $\overline{S3\cdot Y}$ | **S** = $\overline{S1\cdot S2}$ | **C** = S3 |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 0 | 0 | 1 | 1 | 1 | **0** | 1 |
| 0 | 1 | 1 | 1 | 0 | **1** | 1 |
| 1 | 0 | 1 | 0 | 1 | **1** | 1 |
| 1 | 1 | 0 | 1 | 1 | **0** | 0 |

**S = X xor Y**: four NANDs make a XOR, which is the sum bit of a half adder.

> [!NOTE]
> As written, `C <= S3` gives $C = \overline{X\cdot Y}$, the **inverted** carry. A true half-adder carry is $C = X\cdot Y$, which would need one more NAND used as an inverter: `C <= S3 nand S3`. The point of this example is the **instantiation syntax**, so keep this detail in mind if you reuse the circuit.

## Association by name or by position

*Association par nom ou par position*

```vhdl
-- by NAME: formal => actual   (order doesn't matter)
NANDB : entity work.NAND_GATE port map (B=>S3, A=>X, Y=>S1);

-- by POSITION: same order as in the entity's port list (A, B, Y)
NANDD : entity work.NAND_GATE port map (S1, S2, S);
```

| | By name `A=>X` | By position `(X, …)` |
|---|---|---|
| Order | free | must follow the entity declaration |
| Readability | ✅ self-documenting | ⚠️ easy to swap two wires by mistake |
| Length | longer | shorter |

> [!TIP]
> In `A=>X`, the **left side** is the component's port (**formal**) and the **right side** is your signal (**actual**). Read it as "port A connected to X".

---

## 🏋️ Exercise: build `LOGIC` from two `ANDOR`

`ANDOR` computes $F = (A\cdot B) + C$:

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity ANDOR is
port (A,B,C : in std_logic;
      F     : out std_logic);
end entity;

Architecture dataflow of ANDOR is
Begin
   F <= (A and B) or C;
End architecture;
```

Complete the structural architecture of `LOGIC`:

![LOGIC = 2 ANDOR](../assets/ch2/logic-andor.svg)

```vhdl
entity LOGIC is
 port (J,K,L,M,N : in std_logic;
       P,Q       : out std_logic);
end entity LOGIC;

Architecture STRUCT of LOGIC is
   .....
end architecture;
```

<details markdown>
<summary><b>Solution</b></summary>

```vhdl
Architecture STRUCT of LOGIC is
   signal S: std_logic;                          -- wire between the two blocks
begin
   ANDOR1: entity work.ANDOR port map (J,K,L,S); -- S = (J and K) or L
   ANDOR2: entity work.ANDOR port map (S,M,N,Q); -- Q = (S and M) or N
   P <= S;
end architecture;
```

Why the signal `S`? The output of ANDOR1 goes to **two places**: the output `P` and the input of ANDOR2. We cannot read `P` inside the architecture because it is an `out` port. So we create the internal wire `S`, use it as ANDOR2's input, and copy it to `P`.

Resulting equations:

$$P = JK + L \qquad Q = (JK + L)\,M + N$$

</details>

▶ Runnable: `code/ch2/03-components/` checks the half adder on 4 cases and `LOGIC` on all 32.

> [!WARNING]
> **Compile order.** In ModelSim, compile the **sub-components first** (`nand_gate.vhd`), then the entity that uses them (`halfadder.vhd`), then the testbench. Otherwise you get "entity not found".

---

## ✅ Check yourself

<details markdown>
<summary><b>1. When must you write the architecture name, as in <code>entity work.NAND_GATE (ARCHI)</code>?</b></summary>

When the entity has **several architectures** and you want a specific one. Otherwise the tools pick one by default (normally the last one compiled).

</details>

<details markdown>
<summary><b>2. In <code>port map (S1, S2, S)</code>, which port gets <code>S2</code>?</b></summary>

The second port in the entity's declaration order, which is `B` for `NAND_GATE` (A, B, Y).

</details>
