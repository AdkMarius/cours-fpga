# 2.1 Structure of a VHDL file

*Structure d'une description VHDL*

## The big picture

Every VHDL description has **two parts**:

| Part | French | Role | Analogy |
|---|---|---|---|
| **Entity** | *entité* | The **external interface**: name, inputs, outputs | The **outside of a chip**: its pins |
| **Architecture** | *architecture* | The **inside**: internal structure and/or behaviour | The **circuit inside** the chip |

> [!NOTE]
> One entity can have **several different architectures**: the same pins with different implementations. You will use this in the multiplexer exercise.

Before the entity you declare the **libraries** you need.

## A complete first example

We want to describe this circuit:

![Example circuit](../assets/ch2/example-circuit.svg)

$$Y = \overline{A \cdot B} + B \cdot \overline{C}$$

```vhdl
library ieee;                      -- (1) libraries
use ieee.std_logic_1164.all;

--premier exemple
--fonction combinatoire: Y=f(A, B,C)

entity Example is                  -- (2) entity = the pins
   port(A,B,C : in std_logic;
        Y     : out std_logic);    -- no ';' after the last port!
end Example;

architecture archi1 of Example is  -- (3) architecture = the inside
begin
   Y <= (not (A and B)) or (B and not C);
end archi1;
```

Truth table:

| A | B | C | not(A·B) | B·not C | **Y** |
|:-:|:-:|:-:|:-:|:-:|:-:|
| 0 | 0 | 0 | 1 | 0 | **1** |
| 0 | 0 | 1 | 1 | 0 | **1** |
| 0 | 1 | 0 | 1 | 1 | **1** |
| 0 | 1 | 1 | 1 | 0 | **1** |
| 1 | 0 | 0 | 1 | 0 | **1** |
| 1 | 0 | 1 | 1 | 0 | **1** |
| 1 | 1 | 0 | 0 | 1 | **1** |
| 1 | 1 | 1 | 0 | 0 | **0** |

Y is 0 only when A = B = C = 1. We will see in [2.3](concurrent.md#what-the-synthesizer-does-with-it) that the synthesizer finds this simplification by itself.

---

## 1) Libraries (*déclaration des bibliothèques*)

- Every VHDL description needs libraries.
- They were standardised by the **IEEE** (*Institute of Electrical and Electronics Engineers*), in particular **IEEE 1164**.
- They contain the **definitions of the signal types** (like `std_logic`) and the **functions** for arithmetic and logic operations.

```vhdl
library ieee;                   -- make the library "ieee" visible
use ieee.std_logic_1164.all;    -- import everything (all) from the package std_logic_1164
```

> [!TIP]
> Put these two lines at the top of **every** file, and again before **every** entity if one file contains several entities.

## 2) The entity (*structure d'une entité*)

General form:

```vhdl
entity name_of_entity is
   port (
         IN1  : in  std_logic;
         IN2  : in  std_logic;
         OUT1 : out std_logic);     -- last one: no semicolon
end entity name_of_entity;
```

> [!WARNING]
> **No semicolon after the last port declaration.** The `;` *separates* ports, it doesn't *end* them. `OUT1 : out std_logic;);` is a syntax error.

### The `port` statement (*l'instruction port*)

Syntax: `signal_name : direction type;`

```vhdl
CLOCK : in  std_logic;
BUS   : out std_logic_vector(7 downto 0);
```

**Direction** (*le sens du signal*):

![Port modes](../assets/ch2/port-modes.svg)

| Mode | Meaning |
|---|---|
| `in` | Input |
| `out` | Output. It **cannot be read** inside the architecture |
| `inout` | Bidirectional (input and output) |
| `buffer` | Output that **can be read** inside. ⚠️ Not recommended for synthesis: use an internal signal instead |

**Types** (more in [chapter 3](../03-types/index.md)):

| Type | Size |
|---|---|
| `std_logic` | **1 bit** |
| `std_logic_vector(7 downto 0)` | **vector of bits**, here 8 bits |

### `downto` vs `to`

```vhdl
BUS : out std_logic_vector(7 downto 0);   -- BUS(7) is on the LEFT = MSB
BUS : out std_logic_vector(0 to 7);       -- BUS(0) is on the LEFT
```

We usually use **`downto`**, so that the **most significant bit** (MSB, *poids fort*) is on the left, as when you write a binary number. With `(7 downto 0)`:

| index | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|---|---|---|---|---|---|---|---|---|
| weight | 128 | 64 | 32 | 16 | 8 | 4 | 2 | 1 |
| | **MSB** | | | | | | | **LSB** |

`BUS(7)` is the MSB, `BUS(0)` is the LSB (*poids faible*).

## 3) The architecture

```vhdl
architecture archi_name of entity_name is
   -- declaration zone: signals, constants (BEFORE begin)
begin
   -- description: concurrent statements, processes, components
end archi_name;
```

### Header and end (*l'entête et la fin*)

- There is **no constraint on the name** you give to an entity or architecture (`archi1`, `RTL`, `behavioral`…).
- The end can repeat the name or not. All of these are valid:

```vhdl
end archi1;
end architecture;
end architecture archi1;
end;
```

Same for entities: `end Example;`, `end entity;`, `end entity Example;`.

## Comments (*les commentaires*)

```vhdl
-- a comment starts with two dashes and ends at the end of the line
Y <= A and B;   -- can also follow code
```

> [!NOTE]
> In **VHDL-1993** (used in this course and supported by most tools) there are **no multi-line comments** like C's `/* ... */`. They exist in **VHDL-2008**. To comment out a block, put `--` on every line (ModelSim/Notepad++ can do it for a selection).

## Indentation (*l'indentation*)

Not mandatory for the compiler, but **strongly recommended** for readability: indent what is inside `entity`, `port`, `architecture`, `process`, `if`…

```vhdl
architecture archi2 of Example2 is
   signal Y1, Y2: std_logic;
begin
   Y1 <= not (A and B);
   Y2 <= (B and not C);
   Y  <= Y1 or Y2;
end architecture;
```

## VHDL is case-insensitive

`ENTITY`, `entity` and `Entity` are the same, and so are `Y` and `y`.

> [!WARNING]
> Classic trap: a loop variable `k` **hides** a signal `K`. Don't reuse a name with different capitals.

---

## The four description styles (*le corps d'une architecture*)

| # | Style | The architecture contains… | Result |
|---|---|---|---|
| 1 | **Dataflow** (*flot de données*) | concurrent assignments `<=` | combinational logic; all assignments happen **in parallel** |
| 2 | **Structural** (*structurel*) | **component instantiations** (smaller entities wired together) | a hierarchy of blocks |
| 3 | **Behavioural** (*comportemental*) | **processes** | combinational or **sequential** (flip-flops) logic |
| 4 | **Mixed** | a mix of the three | the most common in real designs |

Each style has its own page: [2.3 concurrent](concurrent.md), [2.4 components](components.md), [2.5 processes](processes.md).

▶ Runnable: `code/ch2/01-structure/` contains three equivalent versions of `Example` and checks they are identical on all 8 inputs.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. What is the difference between an entity and an architecture?</b></summary>

The **entity** is the interface (the pins: name, direction, type of each port). The **architecture** describes what happens inside (structure and/or behaviour). One entity can have several architectures.

</details>

<details markdown>
<summary><b>2. Find the error.</b> <code>port(A : in std_logic; Y : out std_logic;);</code></summary>

There is a `;` after the last port: `Y : out std_logic;)`. It must be `Y : out std_logic);`.

</details>

<details markdown>
<summary><b>3. With <code>signal D : std_logic_vector(3 downto 0) := "1000";</code>, what is <code>D(3)</code>?</b></summary>

`'1'`. With `downto`, the leftmost character is the highest index, so `D(3) = '1'` and `D(0) = '0'`. D is the number 8.

</details>

<details markdown>
<summary><b>4. Why avoid <code>buffer</code>?</b></summary>

It is badly supported by synthesis tools. Instead, compute the value in an **internal signal**, read that signal wherever you need it, and copy it to the `out` port: `P <= S;`.

</details>
