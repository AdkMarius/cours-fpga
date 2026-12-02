# 3.3 Arithmetic with `numeric_std`

## The problem

- The **arithmetic operators are not defined** in the package `STD_LOGIC_1164`.
- They are available in the package **`numeric_std`**, but only for the types **`unsigned`, `signed`, `natural` and `integer`**.

→ **You must convert `std_logic_vector`s before doing arithmetic.**

```vhdl
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;     -- ← add this line
```

## `signed` and `unsigned`: same bits, different meaning

`numeric_std` defines:

```vhdl
type UNSIGNED is array ( NATURAL range <> ) of STD_LOGIC;
type SIGNED   is array ( NATURAL range <> ) of STD_LOGIC;
```

and `std_logic_1164` defines:

```vhdl
TYPE std_logic_vector IS ARRAY ( NATURAL RANGE <>) OF std_logic;
```

All three are **arrays of `std_logic`**, so they are "close relatives". The only difference is **how the bits are interpreted as a number**:

| Bits | `std_logic_vector` | `unsigned` | `signed` (two's complement) |
|:-:|:-:|:-:|:-:|
| `0000` | just bits | 0 | 0 |
| `0111` | just bits | 7 | 7 |
| `1000` | just bits | 8 | **−8** |
| `1111` | just bits | 15 | **−1** |

### Two's complement in 30 seconds (*complément à 2*)

In a **signed** N-bit number, the leftmost bit (MSB) has a **negative weight**: $-2^{N-1}$.

For 4 bits the weights are **−8, 4, 2, 1**:

| Bits | Calculation | Value |
|:-:|---|:-:|
| `0101` | 4 + 1 | 5 |
| `1101` | −8 + 4 + 1 | −3 |
| `1111` | −8 + 4 + 2 + 1 | −1 |
| `1000` | −8 | −8 |

Range: **unsigned** N bits = $0 \ldots 2^N - 1$; **signed** N bits = $-2^{N-1} \ldots 2^{N-1} - 1$.

To get −x: **invert all the bits and add 1**. For example 3 = `0011` → `1100` + 1 = `1101` = −3.

> [!TIP]
> The **adder is the same circuit** for signed and unsigned numbers: the bits of the result are identical. Only the **interpretation** (and overflow detection, sign extension, comparisons) changes.

## Type conversions (*conversion de types*)

![Conversion map](../assets/ch3/conversion-map.svg)

There are **two kinds** of conversion:

| Kind | Between | How | Example |
|---|---|---|---|
| **Cast** (type conversion) | `std_logic_vector` ↔ `signed` / `unsigned`, and `signed` ↔ `unsigned` | **just write the target type**, because they are the same bits | `unsigned(A)`, `std_logic_vector(S)` |
| **Conversion function** | `integer` ↔ `signed` / `unsigned` | call a function named `to_<target>` | `to_integer(U)`, `to_unsigned(I, 8)` |

Every conversion at a glance:

| From ↓ / To → | `std_logic_vector` | `unsigned` | `signed` | `integer` |
|---|---|---|---|---|
| **`std_logic_vector`** | — | `unsigned(x)` | `signed(x)` | ❌ go through `unsigned`/`signed` |
| **`unsigned`** | `std_logic_vector(x)` | — | `signed(x)` | `to_integer(x)` |
| **`signed`** | `std_logic_vector(x)` | `unsigned(x)` | — | `to_integer(x)` |
| **`integer`** | ❌ go through `unsigned`/`signed` | `to_unsigned(x, N)` | `to_signed(x, N)` | — |

The rules:

1. Between `std_logic_vector` and `signed`/`unsigned`, **just name the target type**.
2. Between `integer` and `signed`/`unsigned`, use a **function** called `to_<target_type>`.
3. When converting **integer → signed/unsigned**, give the **target size** N in the function: `to_unsigned(A, 8)`. An integer has no size of its own.
4. There is **no direct conversion between `std_logic_vector` and `integer`**: go through `unsigned` or `signed`.

```vhdl
-- integer -> std_logic_vector (2 steps)
SLV <= std_logic_vector(to_unsigned(I, 8));
-- std_logic_vector -> integer (2 steps)
I   <= to_integer(unsigned(SLV));
```

## Operators of `numeric_std`

`numeric_std` defines these on **`integer`, `natural`, `signed` and `unsigned`, not on `std_logic_vector`**:

| Operator | Meaning |
|:-:|---|
| `+` `-` `*` `/` | add, subtract, multiply, divide |
| `**` | power: `A**B` = $A^B$ |
| `rem` | remainder of A/B |
| `mod` | A modulo B |
| `abs` | absolute value $\lvert A\rvert$ |
| `=` `/=` `<` `<=` `>` `>=` | comparisons (numeric) |

Allowed operand combinations for `+ - * / rem mod < <= > >= = /=`:

| Left | Right | Result |
|---|---|---|
| UNSIGNED | UNSIGNED | UNSIGNED |
| UNSIGNED | NATURAL | UNSIGNED |
| NATURAL | UNSIGNED | UNSIGNED |
| SIGNED | SIGNED | SIGNED |
| SIGNED | INTEGER | SIGNED |
| INTEGER | SIGNED | SIGNED |

> [!WARNING]
> You **cannot mix `signed` and `unsigned`** in one operation. Convert one of them first.

> [!NOTE]
> **Result size.** With `numeric_std`, `A + B` has the size of the **larger operand**. Adding two 8-bit numbers gives 8 bits, so **the carry is lost**: 200 + 100 = 300 → `300 mod 256` = **44**. To keep the carry, resize first: `resize(unsigned(A), 9) + unsigned(B)`.

---

## 🏋️ Exercise 1: add two `std_logic_vector`s

Modify this code so that the sum works:

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity ADDER is
   port ( A,B : in  STD_LOGIC_VECTOR(7 downto 0);
          SUM : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

architecture A1 of ADDER is
begin
   SUM <= A+B;
end architecture;
```

<details markdown>
<summary><b>Solution</b></summary>

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;                                  -- (1) add the package

entity ADDER is
   port ( A,B : in  STD_LOGIC_VECTOR(7 downto 0);
          SUM : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

architecture A1 of ADDER is
begin
   SUM <= std_logic_vector(unsigned(A) + unsigned(B));    -- (2) cast, add, cast back
   --ou SUM <= std_logic_vector(signed(A) + signed(B));
end architecture;
```

Read it from the inside out:

1. `unsigned(A)`, `unsigned(B)`: cast, so the bits are now numbers.
2. `+`: defined for `UNSIGNED x UNSIGNED`.
3. `std_logic_vector(...)`: cast back to the port's type.

The `signed` version produces **exactly the same bits**.

</details>

## 🏋️ Exercise 2: add two integers into a `std_logic_vector`

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity ADDER2 is
   port ( A,B : in  integer;
          SUM : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

architecture A2 of ADDER2 is
begin
   SUM <= A + B;
end architecture;
```

<details markdown>
<summary><b>Solution</b></summary>

**Possibility 1**: convert each integer, then add:

```vhdl
SUM <= std_logic_vector(to_unsigned(A, 8) + to_unsigned(B, 8));
--ou SUM <= std_logic_vector(to_signed(A, 8) + to_signed(B, 8));
```

**Possibility 2**: add as integers, then convert once:

```vhdl
SUM <= std_logic_vector(to_unsigned(A + B, 8));
--ou SUM <= std_logic_vector(to_signed(A + B, 8));
```

`A + B` on integers is already defined (`std.standard`), so we only convert the result. Integer → unsigned needs a **function** and a **size** (8), then unsigned → SLV is a **cast**.

</details>

## 🏋️ Exercise 3: add three different types

Give **all the possibilities** to add A, B and C:

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

Entity ADDER3 is
   port( A : in STD_LOGIC_VECTOR(7 downto 0);
         B : in INTEGER;
         C : in SIGNED(7 downto 0);
         SUM : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

Architecture BEHAVIOUR of ADDER3 is
Begin
   SUM <=
End architecture;
```

<details markdown>
<summary><b>Solution</b></summary>

C is `SIGNED`, so it's natural to work in **signed** arithmetic.

```vhdl
-- (1) everything as SIGNED
SUM <= std_logic_vector(signed(A) + to_signed(B,8) + C);

-- (2) everything as INTEGER, then back to SIGNED, then SLV
SUM <= std_logic_vector(to_signed(to_integer(signed(A)) + B + to_integer(C), 8));

-- (3) use the SIGNED x INTEGER operator directly
SUM <= std_logic_vector(signed(A) + B + C);
```

Version (3) works because `signed(A) + B` matches **SIGNED x INTEGER → SIGNED**, and then **SIGNED x SIGNED → SIGNED** for `+ C`.

</details>

## 🏋️ Exercise 4: 8-to-1 multiplexer

Complete the code. Hint: **vector indexes are of type `integer`**.

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity Mux8to1 is
   port( Address : in STD_LOGIC_VECTOR(2 downto 0);
         IP : in STD_LOGIC_VECTOR(7 downto 0);
         OP : out STD_LOGIC);
end entity;

architecture BEHAVIOUR of Mux8to1 is
begin
   OP <= IP( ______________ (Address));
end architecture ;
```

<details markdown>
<summary><b>Solution</b></summary>

```vhdl
OP <= IP(to_integer(unsigned(Address)));
```

`Address` (SLV) → cast to `unsigned` → `to_integer` → a number from 0 to 7 used as the index. One line describes a whole **8-to-1 multiplexer**.

| Address | OP |
|:-:|:-:|
| 000 | IP(0) |
| 001 | IP(1) |
| … | … |
| 111 | IP(7) |

</details>

▶ Runnable: `code/ch3/02-numeric-std/` checks the four exercises, including every solution variant and the 8-bit wrap-around.

---

## Deprecated packages (*packages déconseillés*)

You will find these in old code and on the internet. **Recognise them, but don't use them.**

### `std_logic_unsigned` / `std_logic_signed`

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.all;
-- use IEEE.STD_LOGIC_SIGNED.all;   -- never both at the same time!
```

| Operators | On |
|---|---|
| `+ -` | STD_LOGIC_VECTOR, STD_ULOGIC, INTEGER |
| `*` | STD_LOGIC_VECTOR |
| `< <= > >= = /=` | STD_LOGIC_VECTOR, INTEGER |
| `CONV_INTEGER[STD_LOGIC_VECTOR]` | returns INTEGER |

- They let you add two `std_logic_vector`s **directly**: they convert to unsigned or signed implicitly and convert the result back.
- **Problem 1**: you can't use both at the same time, so you **can't mix signed and unsigned** computations in one VHDL file.
- **Problem 2**: they are **not IEEE standard packages** (despite the `IEEE.` prefix).

### `std_logic_arith`

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_ARITH.all;
```

| Operators / functions | On / returns |
|---|---|
| `+ -` | STD_ULOGIC, UNSIGNED, SIGNED, INTEGER |
| `*` | UNSIGNED, SIGNED |
| `< <= > >= = /=` | UNSIGNED, SIGNED, INTEGER |
| `CONV_INTEGER[…]` | INTEGER |
| `CONV_UNSIGNED[…, INTEGER]` | UNSIGNED |
| `CONV_SIGNED[…, INTEGER]` | SIGNED |
| `CONV_STD_LOGIC_VECTOR[…, INTEGER]` | STD_LOGIC_VECTOR |

- Like `numeric_std`, it **doesn't** add `std_logic_vector`s directly, and it uses **different conversion functions** (`CONV_…`).
- **Not a standard package.**

> [!CAUTION]
> **Never mix `numeric_std` with `std_logic_arith`** in the same file: both define `signed`/`unsigned`, which causes type conflicts. Use **`numeric_std` only**.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. What is the value of <code>to_integer(signed'("1110"))</code>?</b></summary>

−2. Weights −8, 4, 2, 1: −8 + 4 + 2 = −2.

</details>

<details markdown>
<summary><b>2. Convert the integer <code>N</code> to an 8-bit <code>std_logic_vector</code>.</b></summary>

`std_logic_vector(to_unsigned(N, 8))`, or `to_signed` if N can be negative.

</details>

<details markdown>
<summary><b>3. Why does <code>to_unsigned</code> need a size but <code>unsigned()</code> doesn't?</b></summary>

`unsigned()` is a cast: the bits already exist with a known width. An integer has no bit width, so you must say how many bits the result should have.

</details>
