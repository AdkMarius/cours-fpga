# 2.2 Signals, constants and operators

## Signals (*les signaux*)

> **A signal is an internal wire of the architecture.**

Syntax:

```vhdl
signal SIGNAL_NAME : type;

signal I   : std_logic;
signal BUS : std_logic_vector(7 downto 0);
signal Y1, Y2 : std_logic;          -- several at once
```

### Example: naming the intermediate wires

Same function as before, $Y = \overline{A B} + B\overline{C}$, but each gate output gets a name:

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity Example2 is
   port(A,B,C : in std_logic;
        Y     : out std_logic);
end Example2;

architecture archi2 of Example2 is
   signal Y1, Y2: std_logic;        -- the two internal wires
begin
   Y1 <= not (A and B);             -- output of the NAND
   Y2 <= (B and not C);             -- output of the AND
   Y  <= Y1 or Y2;                  -- output of the OR
end architecture;
```

![Signals = wires](../assets/ch2/example-circuit.svg)

`Y1` and `Y2` are exactly the two wires going into the OR gate.

## Initialisation (*l'initialisation*)

A signal can get an **initial value** in its declaration with the `:=` operator:

```vhdl
architecture Behavioral of main is
   signal t : std_logic := '1';    -- initialize internal signal
begin
   process(x)
   begin
      y <= x and t;
   end process;
end Behavioral;
```

> [!WARNING]
> An initial value is **reliable in simulation**. On real hardware, the reliable way to give a signal a known starting value is a **reset** (see [synchronous processes](processes.md#synchronous-processes-processus-synchrones)). In simulation, a signal without an initial value starts as `'U'` (*uninitialized*).

## Constants (*les constantes*)

```vhdl
constant constant_name : type := value;

constant N : integer := 4;
```

Constants make a design **easy to change**. Compare these two shift registers: with `N`, changing one number changes the size of the whole design.

```vhdl
-- Without constant: "3" written in several places
signal Q : std_logic_vector(3 downto 1);
...
for i in 1 to 3 loop ...

-- With constant: change N only
constant N : integer := 4;
signal   Q : std_logic_vector(N-1 downto 1);
...
for i in 1 to N-1 loop ...
```

## Where do signals and constants go? (*l'emplacement*)

**In the architecture, before `begin`:**

```vhdl
architecture RTL of registre_decalage_for is
   constant N : integer := 4;                    -- ┐ declaration zone
   signal   Q : std_logic_vector(N-1 downto 1);  -- ┘
begin
   -- statements here
end architecture;
```

(Variables are different: they go **inside a process**. See [2.6](delta-variables.md).)

## Assigning values

The signal assignment operator is **`<=`**, read "gets".

```vhdl
S <= '0';            -- one bit: single quotes
S <= '1';
A <= 20;             -- an integer signal: decimal value

BUS <= "1001";       -- several bits: double quotes, binary   (= 9)
BUS <= x"9";         -- hexadecimal                            (= 9)
```

| Literal | Type | Example |
|---|---|---|
| `'0'`, `'1'` | 1 bit (`std_logic`) | `S <= '1';` |
| `"1001"` | bit vector, binary | `BUS <= "1001";` |
| `x"9"`, `x"FF"` | bit vector, hexadecimal (4 bits per digit) | `BUS <= x"9";` |
| `20` | integer | `A <= 20;` |

> [!WARNING]
> - `'1'` (single quotes) is a **bit**. `"1"` (double quotes) is a **vector** of length 1. They are different types.
> - The number of bits must match: `x"9"` is 4 bits, so it only fits a 4-bit vector.

## Basic operators (*les opérateurs de base*)

### Logic operators (*opérateurs logiques*)

| French | VHDL | Symbol | Truth (A, B = 00, 01, 10, 11) |
|---|---|---|---|
| NON | `not` | $\overline{A}$ | (1 input) 0→1, 1→0 |
| ET | `and` | $A\cdot B$ | 0 0 0 1 |
| NON ET | `nand` | $\overline{A\cdot B}$ | 1 1 1 0 |
| OU | `or` | $A + B$ | 0 1 1 1 |
| NON OU | `nor` | $\overline{A + B}$ | 1 0 0 0 |
| OU EXCLUSIF | `xor` | $A \oplus B$ | 0 1 1 0 |

(`xnor` also exists: 1 0 0 1.)

> [!WARNING]
> **VHDL has no priority between `and`, `or`, `xor`…** Mixing different operators without parentheses is an **error**:
>
> ```vhdl
> Y <= A and B or C;        -- ERROR
> Y <= (A and B) or C;      -- OK
> ```
>
> `not` binds tighter than the others: `not A and B` means `(not A) and B`.

### Relational operators (*opérateurs relationnels*)

| French | VHDL |
|---|---|
| Égal | `=` |
| Non égal | `/=` |
| Inférieur | `<` |
| Inférieur ou égal | `<=` |
| Supérieur | `>` |
| Supérieur ou égal | `>=` |

> [!NOTE]
> **`<=` has two meanings** and the context tells them apart: as a statement (`Y <= A;`) it is an **assignment**; inside a condition (`if A <= B then`) it means **less than or equal**.

They return a `boolean` (`true`/`false`), which is used in conditions:

```vhdl
Y <= A when (SEL = '0') else B;
if (CNT /= "1111") then ...
```

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Where is a signal declared? And a variable?</b></summary>

A **signal** is declared in the architecture, between `is` and `begin`. A **variable** is declared inside a process, between `process(...)` and its `begin`.

</details>

<details markdown>
<summary><b>2. Is <code>Y &lt;= A or B and C;</code> valid VHDL?</b></summary>

**No.** `and` and `or` have no relative priority in VHDL, so you must write `(A or B) and C` or `A or (B and C)`.

</details>

<details markdown>
<summary><b>3. Write the value 12 into <code>signal D : std_logic_vector(3 downto 0)</code> in binary and in hexadecimal.</b></summary>

`D <= "1100";` or `D <= x"C";`

</details>
