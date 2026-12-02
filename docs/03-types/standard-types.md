# 3.1 Standard types

## The `STANDARD` package

The package **`STANDARD`** is **included by default**. You never need to declare it, because every VHDL file implicitly starts with:

```vhdl
library STD, WORK;
use STD.STANDARD.all;
```

## Scalar types (one value)

| Type | Possible values | Example | Synthesizable? |
|---|---|---|:-:|
| `BIT` | `'0'`, `'1'` | `signal x : BIT := '0';` | ✅ |
| `BOOLEAN` | `TRUE`, `FALSE` | `signal VAR1 : BOOLEAN := FALSE;` | ✅ |
| `INTEGER` | 32 bits, signed: −2 147 483 647 to 2 147 483 647 | `signal SUM : integer range 0 to 256 := 16;` | ✅ (prefer a `range`) |
| `NATURAL` | unsigned: 0 to 2 147 483 647 | `signal n : natural;` | ✅ |
| `POSITIVE` | unsigned: 1 to 2 147 483 647 | `signal p : positive;` | ✅ |
| `CHARACTER` | one character | `signal c : CHARACTER := 'A';` | ❌ (simulation) |
| `REAL` | about −1.0E+38 to 1.0E+38 | `constant Pi : real := 3.14;` | ❌ **not synthesizable** |
| `TIME` (physical) | `fs ps ns us ms sec…` | `wait for 10 ns;` | ❌ (simulation) |

> [!IMPORTANT]
> **Always give an `integer` a `range` in synthesizable code.** A plain `integer` is **32 bits** of hardware. `integer range 0 to 255` needs only **8 bits**. The synthesizer sizes the hardware from the range:
>
> | Declaration | Hardware |
> |---|---|
> | `integer range 0 to 255` | 8 bits, unsigned |
> | `integer range -128 to 127` | 8 bits, two's complement |
> | `integer` | 32 bits, two's complement |

## Array types (vectors)

An **array** (*tableau / vecteur*) is a group of values of the same type, accessed by index.

| Type | Content | Example |
|---|---|---|
| `BIT_VECTOR` | vector of bits | `signal y : BIT_VECTOR(3 downto 0);` <br/> `signal w : BIT_VECTOR(0 to 7);` |
| `STRING` | string of characters | `signal s : STRING(1 to 4) := "ABCD";` |

(`std_logic_vector`, which you'll use most of the time, comes from `std_logic_1164`: see [3.2](std-logic.md).)

## Different ways to write values (*différentes écritures*)

### Integers

All four signals below get the **same value**, one million:

```vhdl
signal i : integer := 1e6;
signal j : integer := 1E6;
signal k : integer := 1000000;
signal l : integer := 1_000_000;    -- "_" is just a visual separator
```

### Bit vectors in binary, octal and hexadecimal

```vhdl
signal m : bit_vector(7 downto 0) := B"0000_1111";   -- binary      (1 char = 1 bit)
signal n : bit_vector(8 downto 0) := O"017";         -- octal       (1 char = 3 bits)
signal o : bit_vector(7 downto 0) := X"0F";          -- hexadecimal (1 char = 4 bits)
```

All three hold the number **15** (`00001111`). Notice that `n` has **9 bits** because each octal digit is 3 bits wide (3 digits × 3 = 9).

| Prefix | Base | Bits per digit | `15` written as |
|:-:|---|:-:|---|
| `B"…"` (or nothing) | binary | 1 | `B"0000_1111"` |
| `O"…"` | octal | 3 | `O"017"` (9 bits) |
| `X"…"` | hexadecimal | 4 | `X"0F"` |

> [!TIP]
> **Hex reminder.** `0`–`9` then `A`=10, `B`=11, `C`=12, `D`=13, `E`=14, `F`=15. Each hex digit is exactly 4 bits: `X"A5"` = `1010 0101`.

▶ Runnable: `code/ch3/03-types-demo/` checks that `1e6 = 1_000_000` and that `B"0000_1111"`, `O"017"` and `X"0F"` are equal.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. How many bits does <code>signal s : integer range 0 to 15;</code> use in hardware?</b></summary>

4 bits ($2^4 = 16$ values, 0 to 15).

</details>

<details markdown>
<summary><b>2. Can you use a <code>real</code> signal in a design you want to put on the board?</b></summary>

No. `real` is not synthesizable. Use it only in testbenches or for constants used to compute other values at compile time.

</details>

<details markdown>
<summary><b>3. How many bits is <code>X"1F3"</code>?</b></summary>

12 bits: 3 hex digits × 4 bits.

</details>
