# 3.2 `std_logic` and `std_logic_vector`

## Why not just `bit`?

`bit` only knows `'0'` and `'1'`. Real hardware has more situations: a wire that is **not driven** at all, **two outputs fighting** on the same wire, a signal that **was never initialised**… The package **`std_logic_1164`** provides richer logic types for this:

```vhdl
library ieee;
use ieee.std_logic_1164.all;
```

- `std_logic` and `std_logic_vector` offer more possibilities than `bit` and `bit_vector`.
- Both are defined in the standard package `std_logic_1164`.
- `std_logic` is the **resolved** version of `std_ulogic` (explained below).

## The 9 values of `std_ulogic`

```vhdl
TYPE std_ulogic IS ( 'U',  -- Uninitialized
                     'X',  -- Forcing  Unknown
                     '0',  -- Forcing  0
                     '1',  -- Forcing  1
                     'Z',  -- High Impedance
                     'W',  -- Weak     Unknown
                     'L',  -- Weak     0
                     'H',  -- Weak     1
                     '-'   -- Don't care
                   );
```

| Value | Name | Meaning |
|:-:|---|---|
| `'U'` | Uninitialized | **Default value before simulation starts.** The signal was never assigned |
| `'X'` | Forcing unknown | Value that **can't be determined**: a **conflict between `'1'` and `'0'`** |
| `'0'` | Forcing 0 | A **strong** 0 (normal logic output) |
| `'1'` | Forcing 1 | A **strong** 1 |
| `'Z'` | High impedance | **Open circuit**: nobody drives the wire |
| `'W'` | Weak unknown | Conflict between `'L'` and `'H'` |
| `'L'` | Weak 0 | A 0 coming from a **pull-down** resistor |
| `'H'` | Weak 1 | A 1 coming from a **pull-up** resistor |
| `'-'` | Don't care | Lets the **synthesizer choose 0 or 1** to optimise |

> [!NOTE]
> In practice, for synthesis you use **`'0'`, `'1'`, `'Z'`** (tri-state) and **`'-'`** (don't care). In simulation you will also **see** `'U'` (forgot a reset or an initial value) and `'X'` (two drivers in conflict). Both mean **something is wrong**.

## Resolved vs unresolved types

- `std_ulogic` is **unresolved** (the *u* stands for *unresolved*). **All types are unresolved by default.**
- An **unresolved type cannot be used for a signal that has several sources (drivers).**
- **`std_logic` is a subtype of `std_ulogic` with a resolution function:**

```vhdl
SUBTYPE std_logic IS resolved std_ulogic;
```

When two outputs are connected to the same wire, the **resolution function** decides the resulting value.

### The resolution function

```text
         |  U   X   0   1   Z   W   L   H   -
    -----+-------------------------------------
      U  |  U   U   U   U   U   U   U   U   U
      X  |  U   X   X   X   X   X   X   X   X
      0  |  U   X   0   X   0   0   0   0   X
      1  |  U   X   X   1   1   1   1   1   X
      Z  |  U   X   0   1   Z   W   L   H   X
      W  |  U   X   0   1   W   W   W   W   X
      L  |  U   X   0   1   L   W   L   W   X
      H  |  U   X   0   1   H   W   W   H   X
      -  |  U   X   X   X   X   X   X   X   X
```

How to read it: **the strongest value wins**. When two values of the same strength disagree, you get "unknown" of that strength.

```mermaid
flowchart TD
    U["'U' strongest"] --> X["'X'"]
    X --> Z0["'0'"]
    X --> D["'-'"]
    X --> Z1["'1'"]
    Z0 --> W["'W'"]
    Z1 --> W
    W --> L["'L'"]
    W --> H["'H'"]
    L --> Z["'Z' weakest"]
    H --> Z
    style U fill:#fdecea,color:#000,stroke:#c62828
    style Z fill:#fff8e1,color:#000,stroke:#f9a825
```

*Values higher in the diagram have priority.*

Examples: `'0'` with `'Z'` gives `'0'` (a real driver beats a disconnected one). `'0'` with `'1'` gives `'X'` (a conflict). `'H'` with `'0'` gives `'0'` (strong beats weak).

### The tri-state buffer

A **tri-state buffer** (*tristate*) either copies its input or **disconnects** its output (`'Z'`):

![Tri-state buffer](../assets/ch3/tristate-symbol.svg)

It's how several circuits share **one bus**: only one of them is enabled at a time, and the others output `'Z'`.

### Example: two drivers on one bus

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity bus_tristate is
   port( ENB1, ENB2: in std_logic;
         D1, D2: in std_logic;
         BUSS: out std_logic);
end entity;

architecture arch of bus_tristate is
begin
   TRISTATE1: process (ENB1,D1)
   Begin
      if ENB1 = '1' then
         BUSS <= D1;
      else
         BUSS <= 'Z';
      end if;
   End process;

   TRISTATE2: process (ENB2,D2)
   Begin
      if ENB2 = '1' then
         BUSS <= D2;
      else
         BUSS <= 'Z';
      end if;
   End process;
end architecture;
```

![Tri-state bus](../assets/ch3/tristate-bus.svg)

`BUSS` is assigned by **two processes**, so it has **two sources** (`BUSS~0` and `BUSS~1`). This is only legal because `std_logic` is **resolved**.

| ENB1 | ENB2 | D1 | D2 | BUSS~1 | BUSS~0 | **BUSS** |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 0 | 0 | - | - | Z | Z | **Z** |
| 0 | 1 | 0 | 0 | Z | 0 | **0** |
| 0 | 1 | 0 | 1 | Z | 1 | **1** |
| 0 | 1 | 1 | 0 | Z | 0 | **0** |
| 0 | 1 | 1 | 1 | Z | 1 | **1** |
| 1 | 0 | 0 | 0 | 0 | Z | **0** |
| 1 | 0 | 0 | 1 | 0 | Z | **0** |
| 1 | 0 | 1 | 0 | 1 | Z | **1** |
| 1 | 0 | 1 | 1 | 1 | Z | **1** |
| 1 | 1 | 0 | 0 | 0 | 0 | **0** |
| 1 | 1 | 0 | 1 | 0 | 1 | **❌ X** |
| 1 | 1 | 1 | 0 | 1 | 0 | **❌ X** |
| 1 | 1 | 1 | 1 | 1 | 1 | **1** |

> [!WARNING]
> **Bus conflicts.**
>
> - In **simulation**, when two sources drive a bus with contradictory values, you get **`'X'`**.
> - In **synthesis** on a Cyclone V FPGA, internal tri-state structures are usually **replaced by multiplexers**, so the behaviour when both are enabled may **differ** from what you saw in simulation.
>
> ✅ Add **control logic** in your VHDL so that two drivers are never enabled at the same time.

▶ Runnable: `code/ch3/01-tristate/` checks all 13 rows of this table, including the two `'X'` rows.

---

## Initial values (*les valeurs initiales*)

> **By default, the initial value of a signal or variable is the leftmost value of its type.**

| Declaration | Default value | Why |
|---|---|---|
| `signal a : std_logic;` | `'U'` | `'U'` is the first value of `std_ulogic` |
| `signal v : std_logic_vector(0 to 2);` | `"UUU"` | each element is `'U'` |
| `signal b : bit;` | `'0'` | `'0'` is the first value of `bit` |
| `signal i : integer;` | the most negative integer | `integer'left` |
| `type state is (state1, state2, state3, state4);` <br/> `signal s : state;` | `state1` | first in the list |

Explicit initialisation:

```vhdl
variable v1 : std_logic_vector (0 to 2) := "101";
signal   s2 : state := state2;
```

> [!WARNING]
> If you want a signal or variable to start with a given value **on the board**, the best way is a **reset** signal, because the synthesis tool may **ignore the initialisation**.
> You can keep the initialisation for **simulation**, but don't rely on it when you test on the board.

---

## Comparing `std_logic` and `std_logic_vector`

For `std_logic`, the order follows the declaration of the type:

```text
'U' < 'X' < '0' < '1' < 'Z' < 'W' < 'L' < 'H' < '-'
```

For `std_logic_vector`, the comparison is done **element by element, left to right**, like sorting words in a dictionary (lexicographic order):

```text
'0' < "00" < "000" < "001" < "100" < "111" < "1111"
```

> [!WARNING]
> **Avoid comparing two `std_logic_vector`s of different sizes.** The comparison is **not numeric**:
>
> | Expression | Result | Why |
> |---|---|---|
> | `std_logic_vector'("1000") < "111"` | **TRUE** ❗ | first chars equal ('1'), then '0' < '1' |
> | `unsigned'("1000") > "111"` | **TRUE** | numeric: 8 > 7 ✔ |
>
> To compare **numbers**, convert to `unsigned`/`signed` (see [3.3](numeric-std.md)).

## Operators for `std_logic` and `std_logic_vector`

**Logic operators** (all defined in `std_logic_1164`):

`and` · `nand` · `or` · `nor` · `xor` · `xnor` · `not`

For `std_logic_vector`, the operations are done **bit by bit** (both vectors must have the same length):

```text
  "1100"
and "1010"
= "1000"
```

**Arithmetic operators: not available!**

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity ADDER is
   port ( A,B : in  STD_LOGIC_VECTOR(7 downto 0);
          SUM : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

architecture A1 of ADDER is
begin
   SUM <= A+B;      -- ❌
end architecture;
```

Quartus refuses it:

```text
Error (10327): VHDL error at ADDER.vhd(9): can't determine definition of operator ""+"" -- found 0 possible definitions
```

Why? A `std_logic_vector` is **just a bunch of bits**: VHDL doesn't know whether `"11111111"` means 255 or −1. The fix is in the [next page](numeric-std.md).

---

## ✅ Check yourself

<details markdown>
<summary><b>1. You see <code>'U'</code> on a signal in ModelSim. What does it probably mean?</b></summary>

The signal was **never assigned**: missing reset, missing initial value, or a testbench that doesn't drive that input.

</details>

<details markdown>
<summary><b>2. You see <code>'X'</code>. What does it probably mean?</b></summary>

**Two drivers disagree**: one drives `'0'` and another drives `'1'`. Look for a signal assigned in two processes, or a bus where two tri-states are enabled at the same time.

</details>

<details markdown>
<summary><b>3. Why can a <code>std_logic</code> signal be assigned from two processes but a <code>std_ulogic</code> can't?</b></summary>

`std_logic` is **resolved**: it has a resolution function that combines the drivers. `std_ulogic` has none, so multiple drivers are a compile error.

</details>
